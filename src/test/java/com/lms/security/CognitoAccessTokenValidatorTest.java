package com.lms.security;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.time.Instant;
import org.junit.jupiter.api.Test;
import org.springframework.security.oauth2.jwt.Jwt;

class CognitoAccessTokenValidatorTest {
    private final CognitoAccessTokenValidator validator = new CognitoAccessTokenValidator("public-client-id");

    @Test void acceptsOnlyAccessTokenForConfiguredClient() {
        assertTrue(validator.validate(jwt("access", "public-client-id")).hasErrors() == false);
        assertFalse(validator.validate(jwt("id", "public-client-id")).hasErrors() == false);
        assertFalse(validator.validate(jwt("access", "another-client")).hasErrors() == false);
    }

    private Jwt jwt(String tokenUse, String clientId) {
        Instant now = Instant.now();
        return Jwt.withTokenValue("test-token").header("alg", "RS256").subject("subject")
                .issuedAt(now).expiresAt(now.plusSeconds(300)).claim("token_use", tokenUse)
                .claim("client_id", clientId).build();
    }
}
