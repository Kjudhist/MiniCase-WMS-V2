package com.wms.gateway.components.utility;

import com.nimbusds.jose.crypto.RSADecrypter;
import com.nimbusds.jwt.EncryptedJWT;
import com.nimbusds.jwt.JWTClaimsSet;
import com.wms.gateway.components.handler.GatewayErrorHandler;
import com.wms.gateway.configuration.GatewayUserInfoConfiguration;
import com.wms.gateway.dto.response.RestApiError;
import com.wms.gateway.service.implementation.MUserLoginImplementation;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ServerWebExchange;
import reactor.core.publisher.Mono;

import java.security.interfaces.RSAPrivateKey;
import java.util.UUID;

import static com.wms.gateway.configuration.GatewayJWTConfiguration.loadPrivateKey;

@Component
@Slf4j
@RequiredArgsConstructor
public class GatewayJWTUtility {

    private final GatewayErrorHandler gatewayErrorHandler;

    private final MUserLoginImplementation mUserLoginImplementation;


    public String getJWTSubject(
            JWTClaimsSet jwtClaimsSet
    ) {
        return jwtClaimsSet.getSubject();
    }


    public boolean isTokenValid(JWTClaimsSet jwtClaimsSet, UserDetails userDetails){
        final String userName = getJWTSubject(jwtClaimsSet);
        log.info("username ---{}", userName);
        log.info("details ---{}", userDetails.getUsername());
//        boolean isTokenExpired = getIfTokenIsExpired(jwtToken);
        return userName.equals(userDetails.getUsername());
//        return !isTokenExpired && isTokenUserSameAsDatabase;

    }

    public Mono<UserDetails> getUserDetails(String userId, ServerWebExchange exchange) {
        return Mono.defer(() -> {
            if (userId == null || userId.isBlank()) {
                log.error("[JWT] Subject claim (userId) is missing or blank");
                return gatewayErrorHandler.createError(exchange, RestApiError.X_AUTH_ACCESS_KEY);
            }

            try {
                UUID uuid = UUID.fromString(userId);
                return Mono.justOrEmpty(mUserLoginImplementation.findByUserID(uuid)
                                .map(GatewayUserInfoConfiguration::new))
                        .switchIfEmpty(gatewayErrorHandler.createError(exchange, RestApiError.ACCOUNT_NOT_FOUND));
            } catch (IllegalArgumentException e) {
                log.error("[JWT] Invalid UUID format in subject: {}", userId);
                return gatewayErrorHandler.createError(exchange, RestApiError.X_AUTH_ACCESS_KEY);
            }
        });
    }

    public JWTClaimsSet validateClaimsSet(String token) {
        try {
            EncryptedJWT encryptedJWT = EncryptedJWT.parse(token);
            RSAPrivateKey privateKey = loadPrivateKey("certificate/private-key.pem");
            RSADecrypter rsaDecrypter = new RSADecrypter(privateKey);
            encryptedJWT.decrypt(rsaDecrypter);

            JWTClaimsSet jwtClaimsSet = encryptedJWT.getJWTClaimsSet();
            log.info("[JWT CLAIMS] {}", jwtClaimsSet.toJSONObject());
            log.info("[JWT SUBJECT] {}", jwtClaimsSet.getSubject());

            return jwtClaimsSet;
        } catch (Exception e) {
            log.error("[GATEWAY_JWT_UTILITY:_validateClaimsSet] ERROR while validating access token", e);
            return null;
        }
    }
}
