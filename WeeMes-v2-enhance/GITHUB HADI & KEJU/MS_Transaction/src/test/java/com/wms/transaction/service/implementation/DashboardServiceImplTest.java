package com.wms.transaction.service.implementation;

import com.wms.transaction.dto.response.DashboardSummaryResponse;
import com.wms.transaction.dto.response.DashboardTrendResponse;
import com.wms.transaction.entity.MstProducts;
import com.wms.transaction.entity.NavBalance;
import com.wms.transaction.entity.Portfolios;
import com.wms.transaction.repository.MstProductsRepository;
import com.wms.transaction.repository.NavBalanceRepository;
import com.wms.transaction.repository.PortfoliosRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.*;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class DashboardServiceImplTest {

    @Mock
    private PortfoliosRepository portfoliosRepository;

    @Mock
    private NavBalanceRepository navBalanceRepository;

    @Mock
    private MstProductsRepository productsRepository;

    @InjectMocks
    private DashboardServiceImpl dashboardService;

    private UUID customerId;
    private UUID productId1;
    private UUID productId2;
    private Portfolios portfolio1;
    private Portfolios portfolio2;
    private MstProducts product1;
    private NavBalance navBalance1;

    @BeforeEach
    void setUp() {
        customerId = UUID.randomUUID();
        productId1 = UUID.randomUUID();
        productId2 = UUID.randomUUID();

        portfolio1 = Portfolios.builder()
                .portfolioId(UUID.randomUUID())
                .idCustomer(customerId)
                .idProduct(productId1)
                .currentUnit(new BigDecimal("1000.000000000"))
                .build();

        portfolio2 = Portfolios.builder()
                .portfolioId(UUID.randomUUID())
                .idCustomer(customerId)
                .idProduct(productId2)
                .currentUnit(new BigDecimal("500.000000000"))
                .build();

        product1 = MstProducts.builder()
                .productId(productId1)
                .productName("Product A")
                .navPrice(new BigDecimal("1000.00"))
                .build();

        navBalance1 = NavBalance.builder()
                .idProduct(productId1)
                .navPrice(new BigDecimal("1050.00"))
                .navDate(LocalDate.now())
                .build();
    }

    @Test
    void getSummary_Success() {
        // Arrange
        List<Portfolios> portfolios = Arrays.asList(portfolio1, portfolio2);
        when(portfoliosRepository.findByIdCustomer(customerId)).thenReturn(portfolios);
        when(navBalanceRepository.findTopByIdProductOrderByNavDateDesc(productId1))
                .thenReturn(Optional.of(navBalance1));
        when(navBalanceRepository.findTopByIdProductOrderByNavDateDesc(productId2))
                .thenReturn(Optional.empty());
        when(productsRepository.findById(productId2)).thenReturn(Optional.of(
                MstProducts.builder()
                        .productId(productId2)
                        .productName("Product B")
                        .navPrice(new BigDecimal("2000.00"))
                        .build()
        ));

        // Act
        DashboardSummaryResponse response = dashboardService.getSummary(customerId);

        // Assert
        assertNotNull(response);
        assertNotNull(response.getTotalValue());
        assertEquals(2, response.getBreakdown().size());
        assertTrue(response.getTotalValue().compareTo(BigDecimal.ZERO) > 0);
        verify(portfoliosRepository, times(1)).findByIdCustomer(customerId);
    }

    @Test
    void getSummary_EmptyPortfolio() {
        // Arrange
        when(portfoliosRepository.findByIdCustomer(customerId)).thenReturn(Collections.emptyList());

        // Act
        DashboardSummaryResponse response = dashboardService.getSummary(customerId);

        // Assert
        assertNotNull(response);
        assertEquals(BigDecimal.ZERO, response.getTotalValue());
        assertTrue(response.getBreakdown().isEmpty());
        verify(portfoliosRepository, times(1)).findByIdCustomer(customerId);
    }

    @Test
    void getSummary_CalculatesCorrectTotal() {
        // Arrange
        List<Portfolios> portfolios = Collections.singletonList(portfolio1);
        when(portfoliosRepository.findByIdCustomer(customerId)).thenReturn(portfolios);
        when(navBalanceRepository.findTopByIdProductOrderByNavDateDesc(productId1))
                .thenReturn(Optional.of(navBalance1));

        // Act
        DashboardSummaryResponse response = dashboardService.getSummary(customerId);

        // Assert
        assertNotNull(response);
        // 1000 units * 1050.00 NAV = 1,050,000.00
        BigDecimal expectedTotal = new BigDecimal("1050000.00");
        assertEquals(0, expectedTotal.compareTo(response.getTotalValue()));
    }

    @Test
    void getTrend_Success() {
        // Arrange
        int days = 7;
        List<Portfolios> portfolios = Collections.singletonList(portfolio1);
        when(portfoliosRepository.findByIdCustomer(customerId)).thenReturn(portfolios);
        when(navBalanceRepository.findTopByIdProductAndNavDateLessThanEqualOrderByNavDateDesc(
                any(UUID.class), any(LocalDate.class)))
                .thenReturn(Optional.of(navBalance1));

        // Act
        DashboardTrendResponse response = dashboardService.getTrend(customerId, days);

        // Assert
        assertNotNull(response);
        assertNotNull(response.getPoints());
        assertEquals(days, response.getPoints().size());
        verify(portfoliosRepository, times(1)).findByIdCustomer(customerId);
    }

    @Test
    void getTrend_EmptyPortfolio() {
        // Arrange
        int days = 7;
        when(portfoliosRepository.findByIdCustomer(customerId)).thenReturn(Collections.emptyList());

        // Act
        DashboardTrendResponse response = dashboardService.getTrend(customerId, days);

        // Assert
        assertNotNull(response);
        assertNotNull(response.getPoints());
        assertEquals(days, response.getPoints().size());
        response.getPoints().forEach(point -> 
            assertEquals(BigDecimal.ZERO, point.getValue())
        );
    }

    @Test
    void getTrend_DefaultDays() {
        // Arrange
        when(portfoliosRepository.findByIdCustomer(customerId)).thenReturn(Collections.emptyList());

        // Act
        DashboardTrendResponse response = dashboardService.getTrend(customerId, 0);

        // Assert
        assertNotNull(response);
        assertEquals(30, response.getPoints().size()); // Default is 30 days
    }

    @Test
    void getTrend_MaxDaysLimit() {
        // Arrange
        when(portfoliosRepository.findByIdCustomer(customerId)).thenReturn(Collections.emptyList());

        // Act
        DashboardTrendResponse response = dashboardService.getTrend(customerId, 200);

        // Assert
        assertNotNull(response);
        assertEquals(180, response.getPoints().size()); // Max is 180 days
    }

    @Test
    void getTrend_CorrectDateRange() {
        // Arrange
        int days = 5;
        LocalDate today = LocalDate.now();
        when(portfoliosRepository.findByIdCustomer(customerId)).thenReturn(Collections.emptyList());

        // Act
        DashboardTrendResponse response = dashboardService.getTrend(customerId, days);

        // Assert
        assertNotNull(response);
        assertEquals(days, response.getPoints().size());
        assertEquals(today.minusDays(days - 1), response.getPoints().get(0).getDate());
        assertEquals(today, response.getPoints().get(days - 1).getDate());
    }

    @Test
    void getTrend_WithMultiplePortfolios() {
        // Arrange
        int days = 3;
        List<Portfolios> portfolios = Arrays.asList(portfolio1, portfolio2);
        when(portfoliosRepository.findByIdCustomer(customerId)).thenReturn(portfolios);
        
        NavBalance navBalance2 = NavBalance.builder()
                .idProduct(productId2)
                .navPrice(new BigDecimal("2000.00"))
                .navDate(LocalDate.now())
                .build();
        
        when(navBalanceRepository.findTopByIdProductAndNavDateLessThanEqualOrderByNavDateDesc(
                eq(productId1), any(LocalDate.class)))
                .thenReturn(Optional.of(navBalance1));
        when(navBalanceRepository.findTopByIdProductAndNavDateLessThanEqualOrderByNavDateDesc(
                eq(productId2), any(LocalDate.class)))
                .thenReturn(Optional.of(navBalance2));

        // Act
        DashboardTrendResponse response = dashboardService.getTrend(customerId, days);

        // Assert
        assertNotNull(response);
        assertEquals(days, response.getPoints().size());
        // Each point should aggregate values from both portfolios
        response.getPoints().forEach(point -> 
            assertTrue(point.getValue().compareTo(BigDecimal.ZERO) > 0)
        );
    }
}
