package com.lms.config.database;

import java.util.Map;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.env.EnvironmentPostProcessor;
import org.springframework.core.Ordered;
import org.springframework.core.env.ConfigurableEnvironment;
import org.springframework.core.env.MapPropertySource;
import software.amazon.awssdk.regions.Region;
import software.amazon.awssdk.services.secretsmanager.SecretsManagerClient;
import software.amazon.awssdk.services.secretsmanager.model.GetSecretValueRequest;

public final class DatabaseSettingsEnvironmentPostProcessor implements EnvironmentPostProcessor, Ordered {
    @Override
    public int getOrder() {
        return Ordered.LOWEST_PRECEDENCE;
    }

    @Override
    public void postProcessEnvironment(ConfigurableEnvironment environment, SpringApplication application) {
        Map<String, Object> settings = DatabaseSettingsResolver.resolve(environment, this::getSecretString);
        if (!settings.isEmpty()) {
            environment.getPropertySources().addFirst(new MapPropertySource("databaseProviderSettings", settings));
        }
    }

    private String getSecretString(String secretArn, String region) {
        try (SecretsManagerClient client = SecretsManagerClient.builder().region(Region.of(region)).build()) {
            return client.getSecretValue(GetSecretValueRequest.builder().secretId(secretArn).build()).secretString();
        }
    }
}
