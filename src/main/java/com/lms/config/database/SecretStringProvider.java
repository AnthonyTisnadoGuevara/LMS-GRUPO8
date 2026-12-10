package com.lms.config.database;

@FunctionalInterface
interface SecretStringProvider {
    String getSecretString(String secretArn, String region);
}
