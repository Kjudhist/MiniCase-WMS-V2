package com.wms.gateway.configuration;

import com.wms.gateway.components.helper.RestApiPath;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.cloud.gateway.route.RouteLocator;
import org.springframework.cloud.gateway.route.builder.RouteLocatorBuilder;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import reactor.core.publisher.Mono;

@Configuration
@Slf4j
public class GatewayRouteConfiguration {

    @Value("${service.rest-api-customer-service.url}")
    private String REST_API_CUSTOMER_SERVICE;

    @Value("${service.rest-api-crp-service.url}")
    private String REST_API_CRP_SERVICE;

    @Value("${service.rest-api-goal-service.url}")
    private String REST_API_GOAL_SERVICE;

    @Value("${service.rest-api-transaction-service.url}")
    private String REST_API_TRANSACTION_SERVICE;

    @Bean
    public RouteLocator customRouteLocator(RouteLocatorBuilder routeLocatorBuilder) {
        log.info("REST-API --- {}", REST_API_CUSTOMER_SERVICE);
        log.info("REST-API --- {}", REST_API_CRP_SERVICE);
        log.info("REST-API --- {}", REST_API_GOAL_SERVICE);
        log.info("REST-API --- {}", REST_API_TRANSACTION_SERVICE);
        return routeLocatorBuilder.routes()
                .route(RestApiPath.ROUTE_CUSTOMER_SERVICE, r -> r.path(RestApiPath.AUTH)
                        .filters(f-> f.modifyResponseBody(String.class, String.class,
                                (exchange, originalBody) -> {
                                    if (originalBody == null) return Mono.empty();
                                    return Mono.just(originalBody); // Return unmodified or transformed body
                                }))
                        .uri(REST_API_CUSTOMER_SERVICE))
                .route(RestApiPath.ROUTE_CUSTOMER_SERVICE, r -> r.path(RestApiPath.KYC, RestApiPath.KYC_STATUS, RestApiPath.USER_RISK_PROFILE)
                        .filters(f-> f.modifyResponseBody(String.class, String.class,
                                (exchange, originalBody) -> {
                                    if (originalBody == null) return Mono.empty();
                                    return Mono.just(originalBody);
                                }))
                        .uri(REST_API_CUSTOMER_SERVICE))
                /******************************************************************************************/
                .route(RestApiPath.ROUTE_CRP_SERVICE, r -> r.path(RestApiPath.CRP)
                        .filters(f-> f.modifyResponseBody(String.class, String.class,
                                (exchange, originalBody) -> {
                                    if (originalBody == null) return Mono.empty();
                                    return Mono.just(originalBody); // Return unmodified or transformed body
                                }))
                        .uri(REST_API_CRP_SERVICE))
                /******************************************************************************************/
                .route(RestApiPath.ROUTE_GOAL_SERVICE, r -> r.path(RestApiPath.GOAL)
                        .filters(f-> f.modifyResponseBody(String.class, String.class,
                                (exchange, originalBody) -> {
                                    if (originalBody == null) return Mono.empty();
                                    return Mono.just(originalBody); // Return unmodified or transformed body
                                }))
                        .uri(REST_API_GOAL_SERVICE))
                /******************************************************************************************/
                .route(RestApiPath.ROUTE_TRANSACTION_SERVICE, r -> r.path(RestApiPath.TRANSACTION, RestApiPath.PRODUCTS, RestApiPath.DASHBOARD)
                        .filters(f-> f.modifyResponseBody(String.class, String.class,
                                (exchange, originalBody) -> {
                                    if (originalBody == null) return Mono.empty();
                                    return Mono.just(originalBody); // Return unmodified or transformed body
                                }))
                        .uri(REST_API_TRANSACTION_SERVICE))
                .build();

    }
}

