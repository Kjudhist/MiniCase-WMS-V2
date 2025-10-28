package com.wms.transaction.web;

import com.wms.transaction.dto.response.DashboardSummaryResponse;
import com.wms.transaction.dto.response.DashboardTrendResponse;
import com.wms.transaction.service.interfacing.DashboardService;
import com.wms.transaction.utility.ResponseWrapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.context.MessageSource;
import org.springframework.http.ResponseEntity;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.*;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class DashboardControllerTest {

    @Mock
    private DashboardService dashboardService;

    @Mock
    private MessageSource messageSource;

    @InjectMocks
    private DashboardController dashboardController;

    private UUID customerId;
    private Locale locale;

    @BeforeEach
    void setUp() {
        customerId = UUID.randomUUID();
        locale = Locale.ENGLISH;
    }

    @Test
    void summary_Success() {
        // Arrange
        DashboardSummaryResponse summaryResponse = DashboardSummaryResponse.builder()
                .totalValue(new BigDecimal("10000000.00"))
                .breakdown(Arrays.asList(
                        DashboardSummaryResponse.ProductBreakdown.builder()
                                .productId(UUID.randomUUID())
                                .units(new BigDecimal("1000.000000000"))
                                .nav(new BigDecimal("5000.00"))
                                .value(new BigDecimal("5000000.00"))
                                .build(),
                        DashboardSummaryResponse.ProductBreakdown.builder()
                                .productId(UUID.randomUUID())
                                .units(new BigDecimal("2000.000000000"))
                                .nav(new BigDecimal("2500.00"))
                                .value(new BigDecimal("5000000.00"))
                                .build()
                ))
                .build();
        
        when(dashboardService.getSummary(customerId)).thenReturn(summaryResponse);
        when(messageSource.getMessage(eq("DASHBOARD_WEALTH_SUMMARY_OK"), any(), eq(locale)))
                .thenReturn("Dashboard summary retrieved successfully");

        // Act
        ResponseEntity<ResponseWrapper<DashboardSummaryResponse>> response = 
                dashboardController.summary(customerId, locale);

        // Assert
        assertNotNull(response);
        assertEquals(200, response.getStatusCodeValue());
        assertNotNull(response.getBody());
        assertEquals(summaryResponse, response.getBody().getData());
        assertEquals(2, response.getBody().getData().getBreakdown().size());
        verify(dashboardService, times(1)).getSummary(customerId);
    }

    @Test
    void summary_EmptyPortfolio() {
        // Arrange
        DashboardSummaryResponse summaryResponse = DashboardSummaryResponse.builder()
                .totalValue(BigDecimal.ZERO)
                .breakdown(Collections.emptyList())
                .build();
        
        when(dashboardService.getSummary(customerId)).thenReturn(summaryResponse);
        when(messageSource.getMessage(eq("DASHBOARD_WEALTH_SUMMARY_OK"), any(), eq(locale)))
                .thenReturn("Dashboard summary retrieved successfully");

        // Act
        ResponseEntity<ResponseWrapper<DashboardSummaryResponse>> response = 
                dashboardController.summary(customerId, locale);

        // Assert
        assertNotNull(response);
        assertEquals(200, response.getStatusCodeValue());
        assertNotNull(response.getBody());
        assertEquals(BigDecimal.ZERO, response.getBody().getData().getTotalValue());
        assertTrue(response.getBody().getData().getBreakdown().isEmpty());
        verify(dashboardService, times(1)).getSummary(customerId);
    }

    @Test
    void trend_WithDefaultDays() {
        // Arrange
        int days = 30;
        List<DashboardTrendResponse.Point> points = new ArrayList<>();
        LocalDate today = LocalDate.now();
        for (int i = 0; i < days; i++) {
            points.add(DashboardTrendResponse.Point.builder()
                    .date(today.minusDays(days - 1 - i))
                    .value(new BigDecimal("1000000.00"))
                    .build());
        }
        
        DashboardTrendResponse trendResponse = DashboardTrendResponse.builder()
                .points(points)
                .build();
        
        when(dashboardService.getTrend(customerId, days)).thenReturn(trendResponse);
        when(messageSource.getMessage(eq("DASHBOARD_WEALTH_TREND_OK"), any(), eq(locale)))
                .thenReturn("Dashboard trend retrieved successfully");

        // Act
        ResponseEntity<ResponseWrapper<DashboardTrendResponse>> response = 
                dashboardController.trend(customerId, days, locale);

        // Assert
        assertNotNull(response);
        assertEquals(200, response.getStatusCodeValue());
        assertNotNull(response.getBody());
        assertEquals(days, response.getBody().getData().getPoints().size());
        verify(dashboardService, times(1)).getTrend(customerId, days);
    }

    @Test
    void trend_WithCustomDays() {
        // Arrange
        int days = 7;
        List<DashboardTrendResponse.Point> points = new ArrayList<>();
        LocalDate today = LocalDate.now();
        for (int i = 0; i < days; i++) {
            points.add(DashboardTrendResponse.Point.builder()
                    .date(today.minusDays(days - 1 - i))
                    .value(new BigDecimal("2000000.00"))
                    .build());
        }
        
        DashboardTrendResponse trendResponse = DashboardTrendResponse.builder()
                .points(points)
                .build();
        
        when(dashboardService.getTrend(customerId, days)).thenReturn(trendResponse);
        when(messageSource.getMessage(eq("DASHBOARD_WEALTH_TREND_OK"), any(), eq(locale)))
                .thenReturn("Dashboard trend retrieved successfully");

        // Act
        ResponseEntity<ResponseWrapper<DashboardTrendResponse>> response = 
                dashboardController.trend(customerId, days, locale);

        // Assert
        assertNotNull(response);
        assertEquals(200, response.getStatusCodeValue());
        assertNotNull(response.getBody());
        assertEquals(days, response.getBody().getData().getPoints().size());
        verify(dashboardService, times(1)).getTrend(customerId, days);
    }

    @Test
    void trend_EmptyPortfolio() {
        // Arrange
        int days = 30;
        List<DashboardTrendResponse.Point> points = new ArrayList<>();
        LocalDate today = LocalDate.now();
        for (int i = 0; i < days; i++) {
            points.add(DashboardTrendResponse.Point.builder()
                    .date(today.minusDays(days - 1 - i))
                    .value(BigDecimal.ZERO)
                    .build());
        }
        
        DashboardTrendResponse trendResponse = DashboardTrendResponse.builder()
                .points(points)
                .build();
        
        when(dashboardService.getTrend(customerId, days)).thenReturn(trendResponse);
        when(messageSource.getMessage(eq("DASHBOARD_WEALTH_TREND_OK"), any(), eq(locale)))
                .thenReturn("Dashboard trend retrieved successfully");

        // Act
        ResponseEntity<ResponseWrapper<DashboardTrendResponse>> response = 
                dashboardController.trend(customerId, days, locale);

        // Assert
        assertNotNull(response);
        assertEquals(200, response.getStatusCodeValue());
        assertNotNull(response.getBody());
        assertEquals(days, response.getBody().getData().getPoints().size());
        response.getBody().getData().getPoints().forEach(point -> 
            assertEquals(BigDecimal.ZERO, point.getValue())
        );
        verify(dashboardService, times(1)).getTrend(customerId, days);
    }

    @Test
    void trend_With90Days() {
        // Arrange
        int days = 90;
        List<DashboardTrendResponse.Point> points = new ArrayList<>();
        LocalDate today = LocalDate.now();
        for (int i = 0; i < days; i++) {
            points.add(DashboardTrendResponse.Point.builder()
                    .date(today.minusDays(days - 1 - i))
                    .value(new BigDecimal("5000000.00"))
                    .build());
        }
        
        DashboardTrendResponse trendResponse = DashboardTrendResponse.builder()
                .points(points)
                .build();
        
        when(dashboardService.getTrend(customerId, days)).thenReturn(trendResponse);
        when(messageSource.getMessage(eq("DASHBOARD_WEALTH_TREND_OK"), any(), eq(locale)))
                .thenReturn("Dashboard trend retrieved successfully");

        // Act
        ResponseEntity<ResponseWrapper<DashboardTrendResponse>> response = 
                dashboardController.trend(customerId, days, locale);

        // Assert
        assertNotNull(response);
        assertEquals(200, response.getStatusCodeValue());
        assertNotNull(response.getBody());
        assertEquals(days, response.getBody().getData().getPoints().size());
        verify(dashboardService, times(1)).getTrend(customerId, days);
    }
}
