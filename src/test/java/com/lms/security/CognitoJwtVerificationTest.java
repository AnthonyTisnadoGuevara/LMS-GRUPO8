package com.lms.security;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import com.nimbusds.jose.jwk.JWKSet;
import com.nimbusds.jose.jwk.RSAKey;
import com.nimbusds.jose.jwk.gen.RSAKeyGenerator;
import com.nimbusds.jose.proc.SecurityContext;
import com.nimbusds.jose.jwk.source.ImmutableJWKSet;
import com.nimbusds.jose.jwk.source.JWKSource;
import java.time.Instant;
import org.junit.jupiter.api.Test;
import org.springframework.security.oauth2.core.DelegatingOAuth2TokenValidator;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtException;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.security.oauth2.jwt.JwtValidators;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import org.springframework.security.oauth2.jwt.NimbusJwtEncoder;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.security.oauth2.jose.jws.SignatureAlgorithm;

class CognitoJwtVerificationTest {
    private static final String ISSUER = "https://cognito-idp.test-region.amazonaws.com/test_pool";
    private static final String CLIENT = "test-client";

    @Test void verifiesSignatureIssuerTimeAndCognitoAccessClaimsWithoutNetwork() throws Exception {
        RSAKey signingKey = new RSAKeyGenerator(2048).keyID("signing").generate();
        RSAKey otherKey = new RSAKeyGenerator(2048).keyID("other").generate();
        NimbusJwtDecoder decoder = decoder(signingKey);

        String valid = encode(signingKey, Instant.now().plusSeconds(60), ISSUER, "access", CLIENT);
        assertEquals("subject", decoder.decode(valid).getSubject());
        assertThrows(JwtException.class, () -> decoder.decode(encode(otherKey, Instant.now().plusSeconds(60), ISSUER, "access", CLIENT)));
        assertThrows(JwtException.class, () -> decoder.decode(encode(signingKey, Instant.now().minusSeconds(60), ISSUER, "access", CLIENT)));
        assertThrows(JwtException.class, () -> decoder.decode(encode(signingKey, Instant.now().plusSeconds(60), "https://wrong-issuer", "access", CLIENT)));
        assertThrows(JwtException.class, () -> decoder.decode(encode(signingKey, Instant.now().plusSeconds(60), ISSUER, "id", CLIENT)));
        assertThrows(JwtException.class, () -> decoder.decode(encode(signingKey, Instant.now().plusSeconds(60), ISSUER, "access", "other-client")));
    }

    private NimbusJwtDecoder decoder(RSAKey key) throws Exception {
        NimbusJwtDecoder decoder = NimbusJwtDecoder.withPublicKey(key.toRSAPublicKey()).build();
        decoder.setJwtValidator(new DelegatingOAuth2TokenValidator<>(
                JwtValidators.createDefaultWithIssuer(ISSUER), new CognitoAccessTokenValidator(CLIENT)));
        return decoder;
    }

    private String encode(RSAKey key, Instant expiresAt, String issuer, String tokenUse, String clientId) throws Exception {
        JWKSource<SecurityContext> source = new ImmutableJWKSet<>(new JWKSet(key));
        JwtEncoder encoder = new NimbusJwtEncoder(source);
        Instant now = expiresAt.isBefore(Instant.now()) ? expiresAt.minusSeconds(120) : Instant.now();
        JwtClaimsSet claims = JwtClaimsSet.builder().issuer(issuer).subject("subject").issuedAt(now)
                .expiresAt(expiresAt).claim("token_use", tokenUse).claim("client_id", clientId).build();
        return encoder.encode(JwtEncoderParameters.from(JwsHeader.with(SignatureAlgorithm.RS256).build(), claims)).getTokenValue();
    }
}
