package com.lms.config.database;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Map;
import java.util.concurrent.atomic.AtomicBoolean;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.springframework.boot.SpringApplication;
import org.springframework.mock.env.MockEnvironment;

class DatabaseSettingsResolverTest {
    @TempDir Path temporaryDirectory;

    @Test
    void keepsSupabaseAsDefaultAndDoesNotLoadAnAwsSecret() {
        AtomicBoolean secretRead = new AtomicBoolean();

        Map<String, Object> settings = DatabaseSettingsResolver.resolve(
                new MockEnvironment(),
                (secretArn, region) -> {
                    secretRead.set(true);
                    return "{}";
                });

        assertThat(settings).isEmpty();
        assertThat(secretRead).isFalse();
    }

    @Test
    void selectsAuroraFromLocalEnvironmentWithoutCallingAws() throws Exception {
        Path certificate = Files.createFile(temporaryDirectory.resolve("rds-ca.pem"));
        MockEnvironment environment = auroraEnvironment(certificate)
                .withProperty("lms.database.aurora.credentials-source", "environment")
                .withProperty("AURORA_DB_HOST", "cluster.example.amazonaws.com")
                .withProperty("AURORA_DB_PORT", "5432")
                .withProperty("AURORA_DB_NAME", "lms")
                .withProperty("AURORA_DB_USERNAME", "runtime-user-fixture")
                .withProperty("AURORA_DB_PASSWORD", "runtime-password-fixture-only")
                .withProperty("AURORA_MIGRATION_USERNAME", "migration-user-fixture")
                .withProperty("AURORA_MIGRATION_PASSWORD", "migration-password-fixture-only");
        AtomicBoolean secretRead = new AtomicBoolean();

        Map<String, Object> settings = DatabaseSettingsResolver.resolve(
                environment,
                (secretArn, region) -> {
                    secretRead.set(true);
                    return "{}";
                });

        assertThat(settings)
                .containsEntry("spring.datasource.url", "jdbc:postgresql://cluster.example.amazonaws.com:5432/lms")
                .containsEntry("spring.datasource.username", "runtime-user-fixture")
                .containsEntry("spring.datasource.password", "runtime-password-fixture-only")
                .containsEntry("spring.datasource.hikari.data-source-properties.sslmode", "verify-full")
                .containsEntry("spring.datasource.hikari.data-source-properties.sslrootcert", certificate.toString())
                .containsEntry("spring.flyway.user", "migration-user-fixture")
                .containsEntry("spring.flyway.password", "migration-password-fixture-only");
        assertThat(settings.get("spring.flyway.url").toString()).contains("sslmode=verify-full", "sslrootcert=");
        assertThat(secretRead).isFalse();
    }

    @Test
    void readsAndMapsTheAuroraSecretWithoutExposingIt() throws Exception {
        Path certificate = Files.createFile(temporaryDirectory.resolve("rds-ca.pem"));
        MockEnvironment environment = auroraEnvironment(certificate)
                .withProperty("lms.database.aurora.credentials-source", "secretsmanager")
                .withProperty("lms.database.aurora.secret-arn", "secret-arn-fixture")
                .withProperty("lms.database.aurora.region", "us-east-1");
        String secret = """
                {"host":"cluster.example.amazonaws.com","port":5432,"dbname":"lms",
                 "username":"runtime-user-fixture","password":"password-fixture-only",
                 "migration_username":"migration-user-fixture","migration_password":"migration-password-fixture-only"}
                """;

        Map<String, Object> settings = DatabaseSettingsResolver.resolve(environment, (arn, region) -> {
            assertThat(arn).isEqualTo(environment.getProperty("lms.database.aurora.secret-arn"));
            assertThat(region).isEqualTo("us-east-1");
            return secret;
        });

        assertThat(settings)
                .containsEntry("spring.datasource.username", "runtime-user-fixture")
                .containsEntry("spring.datasource.password", "password-fixture-only")
                .containsEntry("spring.flyway.user", "migration-user-fixture")
                .containsEntry("spring.flyway.password", "migration-password-fixture-only");
        assertThat(settings.get("spring.datasource.url").toString()).doesNotContain("password-fixture-only");
    }

    @Test
    void usesAuroraModuleConnectionOutputsWhenResolvingApplicationSecret() throws Exception {
        Path certificate = Files.createFile(temporaryDirectory.resolve("rds-ca.pem"));
        MockEnvironment environment = auroraEnvironment(certificate)
                .withProperty("lms.database.aurora.credentials-source", "secretsmanager")
                .withProperty("lms.database.aurora.secret-arn", "secret-arn-fixture")
                .withProperty("lms.database.aurora.region", "us-east-2")
                .withProperty("AURORA_DB_HOST", "writer.cluster.example.amazonaws.com")
                .withProperty("AURORA_DB_PORT", "5432")
                .withProperty("AURORA_DB_NAME", "lms");
        String secret = """
                {"username":"runtime-user-fixture","password":"password-fixture-only",
                 "migration_username":"migration-user-fixture","migration_password":"migration-password-fixture-only"}
                """;

        Map<String, Object> settings = DatabaseSettingsResolver.resolve(environment, (arn, region) -> secret);

        assertThat(settings)
                .containsEntry("spring.datasource.url", "jdbc:postgresql://writer.cluster.example.amazonaws.com:5432/lms")
                .containsEntry("spring.datasource.username", "runtime-user-fixture")
                .containsEntry("spring.flyway.user", "migration-user-fixture");
    }

    @Test
    void environmentPostProcessorOverridesSupabaseSettingsOnlyWhenAuroraIsSelected() throws Exception {
        Path certificate = Files.createFile(temporaryDirectory.resolve("rds-ca.pem"));
        MockEnvironment environment = auroraEnvironment(certificate)
                .withProperty("lms.database.aurora.credentials-source", "environment")
                .withProperty("AURORA_DB_HOST", "aurora.example.amazonaws.com")
                .withProperty("AURORA_DB_PORT", "5432")
                .withProperty("AURORA_DB_NAME", "lms")
                .withProperty("AURORA_DB_USERNAME", "runtime-user-fixture")
                .withProperty("AURORA_DB_PASSWORD", "password-fixture-only")
                .withProperty("AURORA_MIGRATION_USERNAME", "migration-user-fixture")
                .withProperty("AURORA_MIGRATION_PASSWORD", "migration-password-fixture-only")
                .withProperty("spring.datasource.url", "jdbc:postgresql://supabase.example.invalid:5432/lms");

        new DatabaseSettingsEnvironmentPostProcessor().postProcessEnvironment(environment, new SpringApplication());

        assertThat(environment.getProperty("spring.datasource.url"))
                .isEqualTo("jdbc:postgresql://aurora.example.amazonaws.com:5432/lms");
        assertThat(environment.getProperty("spring.datasource.password")).isEqualTo("password-fixture-only");
        assertThat(environment.getProperty("spring.flyway.url")).contains("sslmode=verify-full");
    }

    @Test
    void rejectsMissingSecretsInvalidPortsAndUnreadableCertificate() throws Exception {
        Path certificate = Files.createFile(temporaryDirectory.resolve("rds-ca.pem"));
        MockEnvironment missingSecret = auroraEnvironment(certificate)
                .withProperty("lms.database.aurora.credentials-source", "secretsmanager");

        assertThatThrownBy(() -> DatabaseSettingsResolver.resolve(missingSecret, (arn, region) -> "{}"))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("secret-arn");

        MockEnvironment invalidPort = auroraEnvironment(certificate)
                .withProperty("lms.database.aurora.credentials-source", "environment")
                .withProperty("AURORA_DB_HOST", "cluster.example.amazonaws.com")
                .withProperty("AURORA_DB_PORT", "70000")
                .withProperty("AURORA_DB_NAME", "lms")
                .withProperty("AURORA_DB_USERNAME", "runtime-user-fixture")
                .withProperty("AURORA_DB_PASSWORD", "password-fixture-only")
                .withProperty("AURORA_MIGRATION_USERNAME", "migration-user-fixture")
                .withProperty("AURORA_MIGRATION_PASSWORD", "migration-password-fixture-only");
        assertThatThrownBy(() -> DatabaseSettingsResolver.resolve(invalidPort, (arn, region) -> "{}"))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("puerto");

        MockEnvironment missingCertificate = auroraEnvironment(temporaryDirectory.resolve("missing.pem"))
                .withProperty("lms.database.aurora.credentials-source", "environment")
                .withProperty("AURORA_DB_HOST", "cluster.example.amazonaws.com")
                .withProperty("AURORA_DB_PORT", "5432")
                .withProperty("AURORA_DB_NAME", "lms")
                .withProperty("AURORA_DB_USERNAME", "runtime-user-fixture")
                .withProperty("AURORA_DB_PASSWORD", "password-fixture-only")
                .withProperty("AURORA_MIGRATION_USERNAME", "migration-user-fixture")
                .withProperty("AURORA_MIGRATION_PASSWORD", "migration-password-fixture-only");
        assertThatThrownBy(() -> DatabaseSettingsResolver.resolve(missingCertificate, (arn, region) -> "{}"))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("AURORA_SSL_ROOT_CERT");
    }

    @Test
    void rejectsUnsupportedProviderAndSecretReadFailure() throws Exception {
        Path certificate = Files.createFile(temporaryDirectory.resolve("rds-ca.pem"));
        MockEnvironment unsupportedProvider = auroraEnvironment(certificate)
                .withProperty("lms.database.provider", "mysql");
        assertThatThrownBy(() -> DatabaseSettingsResolver.resolve(unsupportedProvider, (arn, region) -> "{}"))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("DATABASE_PROVIDER");

        MockEnvironment secretBacked = auroraEnvironment(certificate)
                .withProperty("lms.database.aurora.credentials-source", "secretsmanager")
                .withProperty("lms.database.aurora.secret-arn", "secret-arn-fixture")
                .withProperty("lms.database.aurora.region", "us-east-1");
        assertThatThrownBy(() -> DatabaseSettingsResolver.resolve(secretBacked, (arn, region) -> {
            throw new IllegalStateException("secret-read-fixture-only");
        }))
                .isInstanceOf(IllegalStateException.class)
                .hasMessage("No fue posible leer el secreto de conexión Aurora configurado.")
                .hasMessageNotContaining("secret-read-fixture-only");
    }

    private MockEnvironment auroraEnvironment(Path certificate) {
        return new MockEnvironment()
                .withProperty("lms.database.provider", "aurora")
                .withProperty("lms.database.aurora.ssl-root-cert", certificate.toAbsolutePath().toString());
    }
}
