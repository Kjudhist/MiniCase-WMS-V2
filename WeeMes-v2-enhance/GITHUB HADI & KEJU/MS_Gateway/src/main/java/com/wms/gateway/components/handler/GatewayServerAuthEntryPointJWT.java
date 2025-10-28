package com.wms.gateway.components.handler;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.wms.gateway.components.runtime.exception.GatewayServerEntryException;
import com.wms.gateway.dto.response.RestApiError;
import com.wms.gateway.dto.response.RestApiResponse;
import lombok.NonNull;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.MessageSource;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.server.reactive.ServerHttpResponse;
import org.springframework.security.core.AuthenticationException;
import org.springframework.security.web.server.ServerAuthenticationEntryPoint;
import org.springframework.web.server.ServerWebExchange;
import reactor.core.publisher.Mono;

@Slf4j
@RequiredArgsConstructor
public class GatewayServerAuthEntryPointJWT implements ServerAuthenticationEntryPoint {

    private final ObjectMapper objectMapper;
    private final MessageSource messageSource;

    @Override
    public Mono<Void> commence(
            @NonNull ServerWebExchange serverWebExchange,
            @NonNull AuthenticationException authenticationException
    ) {

        ServerHttpResponse serverHttpResponse = serverWebExchange.getResponse();

        serverHttpResponse.getHeaders().setContentType(MediaType.APPLICATION_JSON);
        serverHttpResponse.setStatusCode(HttpStatus.UNAUTHORIZED);

        return RestApiError.X_AUTH_ACCESS_KEY.getRestApiError(serverWebExchange, messageSource)
                .flatMap(restApiErrorDTO -> {
                    RestApiResponse<Object> restApiResponse = RestApiResponse.builder()
                            .restAPIResponseCode(restApiErrorDTO.getRestApiErrorDTOCode())
                            .restAPIResponseMessage(restApiErrorDTO.getRestApiErrorDTOMessage())
                            .build();


                    try {

                        byte[] restApiResponseBytes = objectMapper.writeValueAsBytes(restApiResponse);

                        return serverHttpResponse.writeWith(
                                Mono.just(
                                        serverHttpResponse.bufferFactory().wrap(restApiResponseBytes)
                                )
                        );

                    } catch (Exception e) {
                        return Mono.error(new GatewayServerEntryException(e.getMessage()));
                    }
                });

    }
}
