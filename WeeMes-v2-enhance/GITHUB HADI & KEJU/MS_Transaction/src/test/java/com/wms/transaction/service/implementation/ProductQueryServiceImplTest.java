package com.wms.transaction.service.implementation;

import com.wms.transaction.entity.MstProducts;
import com.wms.transaction.repository.MstProductsRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;
import java.util.UUID;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ProductQueryServiceImplTest {

    @Mock
    private MstProductsRepository productsRepository;

    @InjectMocks
    private ProductQueryServiceImpl productQueryService;

    private MstProducts conservativeProduct;
    private MstProducts moderateProduct;
    private MstProducts aggressiveProduct;

    @BeforeEach
    void setUp() {
        conservativeProduct = MstProducts.builder()
                .productId(UUID.randomUUID())
                .productName("Conservative Fund")
                .productType("Reksa Dana Pasar Uang")
                .navPrice(new BigDecimal("1000.00"))
                .build();

        moderateProduct = MstProducts.builder()
                .productId(UUID.randomUUID())
                .productName("Moderate Fund")
                .productType("Reksa Dana Campuran")
                .navPrice(new BigDecimal("1500.00"))
                .build();

        aggressiveProduct = MstProducts.builder()
                .productId(UUID.randomUUID())
                .productName("Aggressive Fund")
                .productType("Reksa Dana Saham")
                .navPrice(new BigDecimal("2000.00"))
                .build();
    }

    @Test
    void listByRisk_Conservative() {
        // Arrange
        List<MstProducts> expectedProducts = Collections.singletonList(conservativeProduct);
        when(productsRepository.findByProductTypeIgnoreCase("Reksa Dana Pasar Uang"))
                .thenReturn(expectedProducts);

        // Act
        List<MstProducts> result = productQueryService.listByRisk("CONSERVATIVE");

        // Assert
        assertNotNull(result);
        assertEquals(1, result.size());
        assertEquals("Conservative Fund", result.get(0).getProductName());
        verify(productsRepository, times(1)).findByProductTypeIgnoreCase("Reksa Dana Pasar Uang");
    }

    @Test
    void listByRisk_Low() {
        // Arrange
        List<MstProducts> expectedProducts = Collections.singletonList(conservativeProduct);
        when(productsRepository.findByProductTypeIgnoreCase("Reksa Dana Pasar Uang"))
                .thenReturn(expectedProducts);

        // Act
        List<MstProducts> result = productQueryService.listByRisk("LOW");

        // Assert
        assertNotNull(result);
        assertEquals(1, result.size());
        verify(productsRepository, times(1)).findByProductTypeIgnoreCase("Reksa Dana Pasar Uang");
    }

    @Test
    void listByRisk_Moderate() {
        // Arrange
        List<MstProducts> expectedProducts = Collections.singletonList(moderateProduct);
        when(productsRepository.findByProductTypeIgnoreCase("Reksa Dana Campuran"))
                .thenReturn(expectedProducts);

        // Act
        List<MstProducts> result = productQueryService.listByRisk("MODERATE");

        // Assert
        assertNotNull(result);
        assertEquals(1, result.size());
        assertEquals("Moderate Fund", result.get(0).getProductName());
        verify(productsRepository, times(1)).findByProductTypeIgnoreCase("Reksa Dana Campuran");
    }

    @Test
    void listByRisk_Medium() {
        // Arrange
        List<MstProducts> expectedProducts = Collections.singletonList(moderateProduct);
        when(productsRepository.findByProductTypeIgnoreCase("Reksa Dana Campuran"))
                .thenReturn(expectedProducts);

        // Act
        List<MstProducts> result = productQueryService.listByRisk("MEDIUM");

        // Assert
        assertNotNull(result);
        assertEquals(1, result.size());
        verify(productsRepository, times(1)).findByProductTypeIgnoreCase("Reksa Dana Campuran");
    }

    @Test
    void listByRisk_Aggressive() {
        // Arrange
        List<MstProducts> expectedProducts = Collections.singletonList(aggressiveProduct);
        when(productsRepository.findByProductTypeIgnoreCase("Reksa Dana Saham"))
                .thenReturn(expectedProducts);

        // Act
        List<MstProducts> result = productQueryService.listByRisk("AGGRESSIVE");

        // Assert
        assertNotNull(result);
        assertEquals(1, result.size());
        assertEquals("Aggressive Fund", result.get(0).getProductName());
        verify(productsRepository, times(1)).findByProductTypeIgnoreCase("Reksa Dana Saham");
    }

    @Test
    void listByRisk_High() {
        // Arrange
        List<MstProducts> expectedProducts = Collections.singletonList(aggressiveProduct);
        when(productsRepository.findByProductTypeIgnoreCase("Reksa Dana Saham"))
                .thenReturn(expectedProducts);

        // Act
        List<MstProducts> result = productQueryService.listByRisk("HIGH");

        // Assert
        assertNotNull(result);
        assertEquals(1, result.size());
        verify(productsRepository, times(1)).findByProductTypeIgnoreCase("Reksa Dana Saham");
    }

    @Test
    void listByRisk_CaseInsensitive() {
        // Arrange
        List<MstProducts> expectedProducts = Collections.singletonList(conservativeProduct);
        when(productsRepository.findByProductTypeIgnoreCase("Reksa Dana Pasar Uang"))
                .thenReturn(expectedProducts);

        // Act
        List<MstProducts> result = productQueryService.listByRisk("conservative");

        // Assert
        assertNotNull(result);
        assertEquals(1, result.size());
        verify(productsRepository, times(1)).findByProductTypeIgnoreCase("Reksa Dana Pasar Uang");
    }

    @Test
    void listByRisk_WithWhitespace() {
        // Arrange
        List<MstProducts> expectedProducts = Collections.singletonList(moderateProduct);
        when(productsRepository.findByProductTypeIgnoreCase("Reksa Dana Campuran"))
                .thenReturn(expectedProducts);

        // Act
        List<MstProducts> result = productQueryService.listByRisk("  MODERATE  ");

        // Assert
        assertNotNull(result);
        assertEquals(1, result.size());
        verify(productsRepository, times(1)).findByProductTypeIgnoreCase("Reksa Dana Campuran");
    }

    @Test
    void listByRisk_InvalidRiskProfile() {
        // Act
        List<MstProducts> result = productQueryService.listByRisk("INVALID");

        // Assert
        assertNotNull(result);
        assertTrue(result.isEmpty());
        verify(productsRepository, never()).findByProductTypeIgnoreCase(anyString());
    }

    @Test
    void listByRisk_NullRiskProfile() {
        // Act
        List<MstProducts> result = productQueryService.listByRisk(null);

        // Assert
        assertNotNull(result);
        assertTrue(result.isEmpty());
        verify(productsRepository, never()).findByProductTypeIgnoreCase(anyString());
    }

    @Test
    void listByRisk_EmptyString() {
        // Act
        List<MstProducts> result = productQueryService.listByRisk("");

        // Assert
        assertNotNull(result);
        assertTrue(result.isEmpty());
        verify(productsRepository, never()).findByProductTypeIgnoreCase(anyString());
    }

    @Test
    void listByRisk_MultipleProducts() {
        // Arrange
        List<MstProducts> expectedProducts = Arrays.asList(
                aggressiveProduct,
                MstProducts.builder()
                        .productId(UUID.randomUUID())
                        .productName("Another Aggressive Fund")
                        .productType("Reksa Dana Saham")
                        .navPrice(new BigDecimal("2500.00"))
                        .build()
        );
        when(productsRepository.findByProductTypeIgnoreCase("Reksa Dana Saham"))
                .thenReturn(expectedProducts);

        // Act
        List<MstProducts> result = productQueryService.listByRisk("AGGRESSIVE");

        // Assert
        assertNotNull(result);
        assertEquals(2, result.size());
        verify(productsRepository, times(1)).findByProductTypeIgnoreCase("Reksa Dana Saham");
    }
}
