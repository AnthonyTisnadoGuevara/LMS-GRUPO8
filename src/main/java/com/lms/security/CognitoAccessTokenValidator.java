package com.lms.security;

import org.springframework.security.oauth2.core.OAuth2Error;
import org.springframework.security.oauth2.core.OAuth2TokenValidator;
import org.springframework.security.oauth2.core.OAuth2TokenValidatorResult;
import org.springframework.security.oauth2.jwt.Jwt;

public final class CognitoAccessTokenValidator implements OAuth2TokenValidator<Jwt> {
    private final String appClientId;

    public CognitoAccessTokenValidator(String appClientId) {
        if (appClientId == null || appClientId.isBlank()) throw new IllegalArgumentException("El app client Cognito es obligatorio.");
        this.appClientId = appClientId;
    }

    @Override
    public OAuth2TokenValidatorResult validate(Jwt jwt) {
        if (!"access".equals(jwt.getClaimAsString("token_use"))) {
            return OAuth2TokenValidatorResult.failure(new OAuth2Error("invalid_token", "Se requiere un access token de Cognito.", null));
        }
        if (!appClientId.equals(jwt.getClaimAsString("client_id"))) {
            return OAuth2TokenValidatorResult.failure(new OAuth2Error("invalid_token", "El token no pertenece al app client configurado.", null));
        }
        return OAuth2TokenValidatorResult.success();
    }
}
