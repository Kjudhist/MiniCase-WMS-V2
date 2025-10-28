package com.wms.gateway.components.handler;

import com.wms.gateway.components.runtime.exception.CoreThrowHandler;
import com.wms.gateway.dto.response.RestApiError;
import lombok.NonNull;
import lombok.RequiredArgsConstructor;
import org.springframework.context.MessageSource;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ServerWebExchange;
import reactor.core.publisher.Mono;

@Service
@RequiredArgsConstructor
public class GatewayErrorHandler {
    private final MessageSource messageSource;

    public <T> Mono<T> createError(
            @NonNull ServerWebExchange serverWebExchange, RestApiError restApiError) {
        return CoreThrowHandler.create(serverWebExchange, restApiError, messageSource)
                .flatMap(Mono::error);
    }
}
