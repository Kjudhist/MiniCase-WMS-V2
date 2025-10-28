package com.wms.transaction.service.implementation;

import com.wms.transaction.dto.response.NavResponse;
import com.wms.transaction.entity.MstProducts;
import com.wms.transaction.entity.NavBalance;
import com.wms.transaction.kafka.AuditEventProducer;
import com.wms.transaction.repository.MstProductsRepository;
import com.wms.transaction.repository.NavBalanceRepository;
import com.wms.transaction.service.interfacing.TransactionSettlementService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.util.*;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class NavUpdateServiceImplTest {

    @Mock
    private MstProductsRepository productsRepo;

    @Mock
    private NavBalanceRepository navBalanceRepo;

    @Mock
    private AuditEventProducer auditEventProducer;

    @Mock
    private TransactionSettlementService settlementService;

    @InjectMocks
    private NavUpdateServiceImpl navUpdateService;

    private UUID productId1;
    private UUID productId2;
    private MstProducts product1;
    private MstProducts product2;
    private LocalDate testDate;

    @BeforeEach
    void setUp() {
        productId1 = UUID.randomUUID();
        productId2 = UUID.randomUUID();
        testDate = LocalDate.of(2025, 10, 26);

        product1 = MstProducts.builder()
                .productId(productId1)
                .productName("Product A")
                .productType("Reksa Dana Saham")
                .navPrice(new BigDecimal("1000.00"))
                .updatedAt(OffsetDateTime.now())
                .build();

        product2 = MstProducts.builder()
                .productId(productId2)
                .productName("Product B")
                .productType("Reksa Dana Campuran")
                .navPrice(new BigDecimal("1500.00"))
                .updatedAt(OffsetDateTime.now())
                .build();
    }

    @Test
    void isNavUpdated_ReturnsTrue() {
        // Arrange
        when(navBalanceRepo.existsByNavDate(testDate)).thenReturn(true);

        // Act
        boolean result = navUpdateService.isNavUpdated(testDate);

        // Assert
        assertTrue(result);
        verify(navBalanceRepo, times(1)).existsByNavDate(testDate);
    }

    @Test
    void isNavUpdated_ReturnsFalse() {
        // Arrange
        when(navBalanceRepo.existsByNavDate(testDate)).thenReturn(false);

        // Act
        boolean result = navUpdateService.isNavUpdated(testDate);

        // Assert
        assertFalse(result);
        verify(navBalanceRepo, times(1)).existsByNavDate(testDate);
    }

    @Test
    void updateNavForDate_Success() {
        // Arrange
        List<MstProducts> products = Arrays.asList(product1, product2);
        when(productsRepo.findAll()).thenReturn(products);
        when(navBalanceRepo.existsByIdProductAndNavDate(any(UUID.class), eq(testDate))).thenReturn(false);
        when(navBalanceRepo.save(any(NavBalance.class))).thenAnswer(invocation -> invocation.getArgument(0));
        when(productsRepo.save(any(MstProducts.class))).thenAnswer(invocation -> invocation.getArgument(0));
        when(settlementService.settleTransactions(testDate)).thenReturn("Settled 5 transactions");

        // Act
        NavResponse response = navUpdateService.updateNavForDate(testDate);

        // Assert
        assertNotNull(response);
        assertNotNull(response.getMessage());
        assertTrue(response.getMessage().contains("NAV updated successfully"));
        assertEquals(2, response.getUpdatedProducts().size());
        verify(productsRepo, times(1)).findAll();
        verify(navBalanceRepo, times(2)).save(any(NavBalance.class));
        verify(productsRepo, times(2)).save(any(MstProducts.class));
        verify(auditEventProducer, times(2)).sendAuditEvent(
                eq("NAV_UPDATE"),
                any(),
                any(),
                eq("SUCCESS"),
                anyString()
        );
        verify(settlementService, times(1)).settleTransactions(testDate);
    }

    @Test
    void updateNavForDate_NoProducts() {
        // Arrange
        when(productsRepo.findAll()).thenReturn(Collections.emptyList());

        // Act
        NavResponse response = navUpdateService.updateNavForDate(testDate);

        // Assert
        assertNotNull(response);
        assertEquals("No products found.", response.getMessage());
        assertTrue(response.getUpdatedProducts().isEmpty());
        verify(productsRepo, times(1)).findAll();
        verify(navBalanceRepo, never()).save(any(NavBalance.class));
        verify(auditEventProducer, times(1)).sendAuditEvent(
                eq("NAV_UPDATE"),
                any(),
                any(),
                eq("FAILURE"),
                anyString()
        );
    }

    @Test
    void updateNavForDate_SkipExistingNav() {
        // Arrange
        List<MstProducts> products = Collections.singletonList(product1);
        when(productsRepo.findAll()).thenReturn(products);
        when(navBalanceRepo.existsByIdProductAndNavDate(productId1, testDate)).thenReturn(true);
        when(settlementService.settleTransactions(testDate)).thenReturn("No transactions to settle");

        // Act
        NavResponse response = navUpdateService.updateNavForDate(testDate);

        // Assert
        assertNotNull(response);
        assertEquals(0, response.getUpdatedProducts().size());
        verify(productsRepo, times(1)).findAll();
        verify(navBalanceRepo, never()).save(any(NavBalance.class));
        verify(productsRepo, never()).save(any(MstProducts.class));
        verify(settlementService, times(1)).settleTransactions(testDate);
    }

    @Test
    void updateNavForDate_DuplicateNavEntry() {
        // Arrange
        List<MstProducts> products = Collections.singletonList(product1);
        when(productsRepo.findAll()).thenReturn(products);
        when(navBalanceRepo.existsByIdProductAndNavDate(productId1, testDate)).thenReturn(false);
        when(navBalanceRepo.save(any(NavBalance.class)))
                .thenThrow(new RuntimeException("Duplicate entry"));
        when(settlementService.settleTransactions(testDate)).thenReturn("No transactions");

        // Act
        NavResponse response = navUpdateService.updateNavForDate(testDate);

        // Assert
        assertNotNull(response);
        assertEquals(0, response.getUpdatedProducts().size());
        verify(navBalanceRepo, times(1)).save(any(NavBalance.class));
        verify(productsRepo, never()).save(any(MstProducts.class));
    }

    @Test
    void updateNavForDate_NavPriceUpdated() {
        // Arrange
        List<MstProducts> products = Collections.singletonList(product1);
        BigDecimal oldPrice = product1.getNavPrice();
        
        when(productsRepo.findAll()).thenReturn(products);
        when(navBalanceRepo.existsByIdProductAndNavDate(productId1, testDate)).thenReturn(false);
        when(navBalanceRepo.save(any(NavBalance.class))).thenAnswer(invocation -> invocation.getArgument(0));
        when(productsRepo.save(any(MstProducts.class))).thenAnswer(invocation -> invocation.getArgument(0));
        when(settlementService.settleTransactions(testDate)).thenReturn("Settled transactions");

        // Act
        NavResponse response = navUpdateService.updateNavForDate(testDate);

        // Assert
        assertNotNull(response);
        assertEquals(1, response.getUpdatedProducts().size());
        assertNotEquals(oldPrice, product1.getNavPrice());
        verify(productsRepo, times(1)).save(argThat(p -> 
            p.getProductId().equals(productId1) && p.getNavPrice() != null
        ));
    }
}
