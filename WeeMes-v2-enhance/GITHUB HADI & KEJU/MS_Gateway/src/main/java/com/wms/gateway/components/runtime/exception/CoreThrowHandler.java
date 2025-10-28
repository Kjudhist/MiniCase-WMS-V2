package com.wms.gateway.components.runtime.exception;

import com.wms.gateway.dto.response.RestApiError;
import com.wms.gateway.dto.response.RestApiResponseError;
import lombok.Getter;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.MessageSource;
import org.springframework.web.server.ServerWebExchange;
import reactor.core.publisher.Mono;

import java.io.Serial;

@Getter
@Slf4j
public class CoreThrowHandler extends RuntimeException{

    @Serial
    private static final Long serialVersionUID = 1L;
    private final String coreThrowHandlerMessage;
    private final Integer coreThrowHandlerCode;
    private final RestApiResponseError coreThrowHandlerError;

    public CoreThrowHandler(
            String coreThrowHandlerMessage,
            Integer coreThrowHandlerCode,
            RestApiResponseError coreThrowHandlerError
    ) {
        super(coreThrowHandlerMessage);
        this.coreThrowHandlerMessage = coreThrowHandlerMessage;
        this.coreThrowHandlerCode = coreThrowHandlerCode;
        this.coreThrowHandlerError = coreThrowHandlerError;
    }

    public static Mono<CoreThrowHandler> create(
            ServerWebExchange serverWebExchange,
            RestApiError restApiError,
            MessageSource messageSource
    ) {
        RestApiResponseError restApiResponseError = new RestApiResponseError();

        return restApiError.getRestApiError(serverWebExchange, messageSource)
                .map(error -> new CoreThrowHandler(
                        error.getRestApiErrorDTOMessage(),
                        error.getRestApiErrorDTOCode(),
                        restApiResponseError
                ));
    }

}