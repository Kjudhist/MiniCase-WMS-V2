package com.wms.transaction.web;

import com.wms.transaction.dto.response.DashboardSummaryResponse;
import com.wms.transaction.dto.response.DashboardTrendResponse;
import com.wms.transaction.service.interfacing.DashboardService;
import com.wms.transaction.utility.ApiResponseUtil;
import com.wms.transaction.utility.ResponseWrapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.MessageSource;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Locale;
import java.util.UUID;

@RestController
@RequestMapping("v1/dashboard")
@RequiredArgsConstructor
@Slf4j
public class DashboardController {

    private final DashboardService dashboardService;
    private final MessageSource messageSource;

    @GetMapping("/summary")
    public ResponseEntity<ResponseWrapper<DashboardSummaryResponse>> summary(
            @RequestParam("customerId") UUID customerId,
            Locale locale) {
        DashboardSummaryResponse data = dashboardService.getSummary(customerId);
        return ResponseEntity.ok(
                ApiResponseUtil.success(
                        data,
                        "DASHBOARD_WEALTH_SUMMARY_OK",
                        messageSource.getMessage("DASHBOARD_WEALTH_SUMMARY_OK", null, locale)
                )
        );
    }

    @GetMapping("/trend")
    public ResponseEntity<ResponseWrapper<DashboardTrendResponse>> trend(
            @RequestParam("customerId") UUID customerId,
            @RequestParam(name = "days", defaultValue = "30") int days,
            Locale locale) {
        DashboardTrendResponse data = dashboardService.getTrend(customerId, days);
        return ResponseEntity.ok(
                ApiResponseUtil.success(
                        data,
                        "DASHBOARD_WEALTH_TREND_OK",
                        messageSource.getMessage("DASHBOARD_WEALTH_TREND_OK", null, locale)
                )
        );
    }
}
