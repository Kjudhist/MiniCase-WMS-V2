package com.wms.gateway.components.helper;

import lombok.AccessLevel;
import lombok.NoArgsConstructor;

@NoArgsConstructor(access = AccessLevel.PRIVATE)
public class RestApiPath {

    public static final String AUTH = "/v1/auth/**";
    public static final String USER_RISK_PROFILE = "/v1/user/risk-profile";
    public static final String CRP = "/v1/crp/**";
    public static final String KYC = "/v1/kyc/**";
    public static final String KYC_STATUS = "/v1/kyc-status";
    public static final String GOAL = "/v1/goals/**";
    public static final String PRODUCTS = "/v1/products/**";
    public static final String TRANSACTION = "/v1/transaction/**";
    public static final String DASHBOARD = "/v1/dashboard/**";
    public static final String AUDIT = "/v1/audit/**";
    /* - ANOTHER SERVICE HERE! - */

    /* GATEWAY ROUTE URL CONFIGURATION */
    public static final String ROUTE_CUSTOMER_SERVICE = "rest-api-customer-service";
    public static final String ROUTE_CRP_SERVICE = "rest-api-crp-service";
    public static final String ROUTE_GOAL_SERVICE = "rest-api-goal-service";
    public static final String ROUTE_TRANSACTION_SERVICE = "rest-api-transaction-service";
    /* - ANOTHER ROUTE HERE! - */

}