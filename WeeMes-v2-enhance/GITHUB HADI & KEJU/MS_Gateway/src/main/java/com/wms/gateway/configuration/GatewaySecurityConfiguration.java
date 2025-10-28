package com.wms.gateway.configuration;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.wms.gateway.components.handler.GatewayServerAuthEntryPointJWT;
import com.wms.gateway.components.utility.GatewayJWTUtility;
import com.wms.gateway.components.utility.GatewayUtilityVariable;
import com.wms.gateway.components.webfilter.GatewayOauthWebFilter;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.MessageSource;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.annotation.Order;
import org.springframework.http.HttpMethod;
import org.springframework.security.authentication.ReactiveAuthenticationManager;
import org.springframework.security.authentication.UserDetailsRepositoryReactiveAuthenticationManager;
import org.springframework.security.config.annotation.method.configuration.EnableReactiveMethodSecurity;
import org.springframework.security.config.annotation.web.reactive.EnableWebFluxSecurity;
import org.springframework.security.config.web.server.SecurityWebFiltersOrder;
import org.springframework.security.config.web.server.ServerHttpSecurity;
import org.springframework.security.core.userdetails.ReactiveUserDetailsService;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.server.SecurityWebFilterChain;
import org.springframework.security.web.server.context.WebSessionServerSecurityContextRepository;
import org.springframework.security.web.server.util.matcher.ServerWebExchangeMatchers;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.reactive.CorsWebFilter;
import org.springframework.web.cors.reactive.UrlBasedCorsConfigurationSource;
import org.springframework.web.server.ServerWebExchange;
import reactor.core.publisher.Mono;

import java.util.ArrayList;
import java.util.List;
import java.util.Set;

@Configuration
@EnableWebFluxSecurity
@EnableReactiveMethodSecurity
@Slf4j
@RequiredArgsConstructor
public class GatewaySecurityConfiguration {
    private final ObjectMapper objectMapper;
    private final GatewayJWTUtility gatewayJWTUtility;
    private final Set<String> permittedPath;
    private final MessageSource messageSource;

    @Bean
    CorsWebFilter corsWebFilter() {
        CorsConfiguration corsConfiguration = new CorsConfiguration();
        corsConfiguration.setAllowedOrigins(GatewayUtilityVariable.ALLOWED_ORIGIN);
        corsConfiguration.setMaxAge(8000L);
        corsConfiguration.addAllowedHeader("*");
        corsConfiguration.addAllowedMethod("*");
        corsConfiguration.setAllowCredentials(true);

        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/**", corsConfiguration);

        return new CorsWebFilter(source);
    }


    @Bean
    public RestClient.Builder restClientBuilder() {
        return RestClient.builder(new RestTemplate());
    }


    @Bean
    @Order(0)
    SecurityWebFilterChain securityWebFilterChain(ServerHttpSecurity http) {
        return http
                .securityMatcher(
                        ServerWebExchangeMatchers.pathMatchers(
                                "/v1/auth/login",
                                "/v1/auth/register",
                                "/v1/user/risk-profile"
                        )
                ).csrf(ServerHttpSecurity.CsrfSpec::disable)
                .authorizeExchange(ex -> ex.anyExchange().permitAll())
                .httpBasic(ServerHttpSecurity.HttpBasicSpec::disable)
                .build();
    }

    @Bean
    @Order(1)
    SecurityWebFilterChain protectedChain(
            ServerHttpSecurity http,
            ReactiveAuthenticationManager reactiveAuthenticationManager
    ) {
        var authEntryPointJwt = new GatewayServerAuthEntryPointJWT(objectMapper, messageSource);
        return http
                .csrf(ServerHttpSecurity.CsrfSpec::disable)
                .authenticationManager(reactiveAuthenticationManager)
                .securityContextRepository(new WebSessionServerSecurityContextRepository())
                .authorizeExchange(ex -> ex
                                .pathMatchers(HttpMethod.OPTIONS, "/**").permitAll()
                                .pathMatchers(
                                        "/v1/kyc-status",
                                        "/v1/kyc",
                                        "/v1/auth/change-password",
                                        "/v1/crp/questions",
                                        "/v1/crp/answers/validate",
                                        "/v1/crp/answers/save",
//                                DETAIL GOAL ENDPOINT
                                        "/v1/goals/createdGoalsRetirement",
                                        "/v1/goals/createdGoalsOther",
                                        "/v1/goals/simulateCreatedGoalsOther",
                                        "/v1/goals/simulateCreatedGoalsRetirement",
                                        "/v1/goals/listGoals",
                                        "/v1/goals/detailGoals/**",
                                        "/v1/goals/trackingGoals/**",
                                        "/v1/goals/editGoalsOther/**",
                                        "/v1/goals/editGoalsRetirement/**",
//                                DETAIL TRANSACTION ENDPOINT
                                        "/v1/transaction/**",
//                                DETAIL DASHBOARD ENDPOINT
                                        "/v1/dashboard/**"
                                ).authenticated()
                                .anyExchange().authenticated()
                )
                .addFilterAfter(new GatewayOauthWebFilter(objectMapper, gatewayJWTUtility),
                        SecurityWebFiltersOrder.HTTP_BASIC)
                .exceptionHandling(ex -> ex.authenticationEntryPoint(authEntryPointJwt))
                .httpBasic(ServerHttpSecurity.HttpBasicSpec::disable)
                .build();
    }

    @Bean
    public ReactiveAuthenticationManager reactiveAuthenticationManager(
            ReactiveUserDetailsService userDetailsService
    ) {
        var authenticationManager = new UserDetailsRepositoryReactiveAuthenticationManager(userDetailsService);
        authenticationManager.setPasswordEncoder(passwordEncoder());

        return authenticationManager;
    }

    @Bean
    PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    public ReactiveUserDetailsService userDetailsService(GatewayJWTUtility gatewayJWTUtility) {
        return username -> Mono.deferContextual(context -> {
            ServerWebExchange exchange = context.get(ServerWebExchange.class);

            log.info("Username: {}", username);

            return gatewayJWTUtility.getUserDetails(username, exchange)
                    .flatMap(u -> {
                        List<String> roles = new ArrayList<>();
                        roles.add("ACCESS_API");
                        return Mono.just(User
                                .withUsername(u.getUsername())
                                .password(u.getPassword())
                                .authorities(roles.toArray(new String[0]))
                                .build());
                    })
                    .switchIfEmpty(Mono.empty());
        });
    }
}
