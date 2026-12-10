package com.lms.config.database;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.nio.file.Files;
import java.nio.file.Path;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.LinkedHashMap;
import java.util.Map;
import org.springframework.core.env.Environment;

final class DatabaseSettingsResolver {
    private static final ObjectMapper OBJECT_MAPPER = new ObjectMapper();
    private static final String PREFIX = "lms.database.aurora.";

    private DatabaseSettingsResolver() {}

    static Map<String, Object> resolve(Environment environment, SecretStringProvider secretProvider) {
        String provider = value(environment, "lms.database.provider", "supabase").toLowerCase();
        if (provider.equals("supabase")) {
            return Map.of();
        }
        if (!provider.equals("aurora")) {
            throw new IllegalStateException("DATABASE_PROVIDER debe ser 'supabase' o 'aurora'.");
        }

        String credentialSource = value(environment, PREFIX + "credentials-source", "secretsmanager").toLowerCase();
        Map<String, String> credentials = new LinkedHashMap<>(switch (credentialSource) {
            case "secretsmanager" -> loadFromSecretsManager(environment, secretProvider);
            case "environment" -> loadFromEnvironment(environment);
            default -> throw new IllegalStateException(
                    "AURORA_CREDENTIALS_SOURCE debe ser 'secretsmanager' o 'environment'.");
        });

        overrideIfPresent(credentials, "host", environment, "AURORA_DB_HOST");
        overrideIfPresent(credentials, "port", environment, "AURORA_DB_PORT");
        overrideIfPresent(credentials, "dbname", environment, "AURORA_DB_NAME");

        String host = required(credentials, "host");
        String port = required(credentials, "port");
        String database = required(credentials, "dbname");
        String username = required(credentials, "username");
        String password = required(credentials, "password");
        String migrationUsername = required(credentials, "migration_username");
        String migrationPassword = required(credentials, "migration_password");
        String rootCertificate = required(environment, PREFIX + "ssl-root-cert");

        if (!host.matches("[A-Za-z0-9.-]+")) {
            throw new IllegalStateException("El host de Aurora tiene un formato no válido.");
        }
        if (!database.matches("[A-Za-z0-9_][A-Za-z0-9_.-]*")) {
            throw new IllegalStateException("El nombre de base de datos de Aurora tiene un formato no válido.");
        }
        int portNumber;
        try {
            portNumber = Integer.parseInt(port);
        } catch (NumberFormatException exception) {
            throw new IllegalStateException("El puerto de Aurora debe ser un número entre 1 y 65535.");
        }
        if (portNumber < 1 || portNumber > 65535) {
            throw new IllegalStateException("El puerto de Aurora debe ser un número entre 1 y 65535.");
        }

        Path certificatePath;
        try {
            certificatePath = Path.of(rootCertificate);
        } catch (RuntimeException exception) {
            throw new IllegalStateException("AURORA_SSL_ROOT_CERT debe apuntar a un certificado CA legible.");
        }
        if (!certificatePath.isAbsolute() || !Files.isRegularFile(certificatePath) || !Files.isReadable(certificatePath)) {
            throw new IllegalStateException("AURORA_SSL_ROOT_CERT debe apuntar a un certificado CA legible.");
        }

        String jdbcUrl = "jdbc:postgresql://" + host + ":" + portNumber + "/" + database;
        Map<String, Object> properties = new LinkedHashMap<>();
        properties.put("spring.datasource.url", jdbcUrl);
        properties.put("spring.datasource.username", username);
        properties.put("spring.datasource.password", password);
        properties.put("spring.datasource.hikari.data-source-properties.sslmode", "verify-full");
        properties.put("spring.datasource.hikari.data-source-properties.sslrootcert", certificatePath.toString());
        String encodedCertificatePath = URLEncoder.encode(certificatePath.toString(), StandardCharsets.UTF_8)
                .replace("+", "%20");
        properties.put("spring.flyway.url", jdbcUrl + "?sslmode=verify-full&sslrootcert=" + encodedCertificatePath);
        properties.put("spring.flyway.user", migrationUsername);
        properties.put("spring.flyway.password", migrationPassword);
        return Map.copyOf(properties);
    }

    private static Map<String, String> loadFromSecretsManager(Environment environment, SecretStringProvider secretProvider) {
        String arn = required(environment, PREFIX + "secret-arn");
        String region = required(environment, PREFIX + "region");
        String secret;
        try {
            secret = secretProvider.getSecretString(arn, region);
        } catch (RuntimeException exception) {
            throw new IllegalStateException("No fue posible leer el secreto de conexión Aurora configurado.");
        }
        if (secret == null || secret.isBlank()) {
            throw new IllegalStateException("El secreto de conexión Aurora está vacío.");
        }
        try {
            JsonNode root = OBJECT_MAPPER.readTree(secret);
            Map<String, String> result = new LinkedHashMap<>();
            for (String key : new String[] {"host", "port", "dbname", "username", "password", "migration_username", "migration_password"}) {
                JsonNode field = root.get(key);
                if (field != null && field.isValueNode()) {
                    result.put(key, field.asText());
                }
            }
            return result;
        } catch (JsonProcessingException exception) {
            throw new IllegalStateException("El secreto de conexión Aurora no contiene un JSON válido.");
        }
    }

    private static Map<String, String> loadFromEnvironment(Environment environment) {
        Map<String, String> result = new LinkedHashMap<>();
        result.put("host", value(environment, "AURORA_DB_HOST", ""));
        result.put("port", value(environment, "AURORA_DB_PORT", ""));
        result.put("dbname", value(environment, "AURORA_DB_NAME", ""));
        result.put("username", value(environment, "AURORA_DB_USERNAME", ""));
        result.put("password", rawValue(environment, "AURORA_DB_PASSWORD"));
        result.put("migration_username", value(environment, "AURORA_MIGRATION_USERNAME", ""));
        result.put("migration_password", rawValue(environment, "AURORA_MIGRATION_PASSWORD"));
        return result;
    }

    private static String required(Map<String, String> source, String key) {
        String result = source.get(key);
        if (result == null || result.isBlank()) {
            throw new IllegalStateException("Falta el campo requerido '" + key + "' en la configuración Aurora.");
        }
        return result;
    }

    private static String required(Environment environment, String key) {
        String result = environment.getProperty(key);
        if (result == null || result.isBlank()) {
            throw new IllegalStateException("Falta la configuración requerida '" + key + "'.");
        }
        return result;
    }

    private static String value(Environment environment, String key, String defaultValue) {
        String result = environment.getProperty(key);
        return result == null ? defaultValue : result.trim();
    }

    private static String rawValue(Environment environment, String key) {
        String result = environment.getProperty(key);
        return result == null ? "" : result;
    }

    private static void overrideIfPresent(Map<String, String> values, String key, Environment environment, String property) {
        String configured = environment.getProperty(property);
        if (configured != null && !configured.isBlank()) {
            values.put(key, configured.trim());
        }
    }
}
