package com.wms.transaction.web;

import com.wms.transaction.entity.MstProducts;
import com.wms.transaction.service.interfacing.ProductQueryService;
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
import java.util.*;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ProductControllerTest {

    @Mock
    private ProductQueryService productQueryService;

    @Mock
    private MessageSource messageSource;

    @InjectMocks
    private ProductController productController;

    private Locale locale;
    private List<MstProducts> mockProducts;

    @BeforeEach
    void setUp() {
        locale = Locale.ENGLISH;
        
        mockProducts = Arrays.asList(
                MstProducts.builder()
                        .productId(UUID.randomUUID())
                        .productName("Conservative Fund A")
                        .productType("Reksa Dana Pasar Uang")
                        .navPrice(new BigDecimal("1000.00"))
                        .build(),
                MstProducts.builder()
                        .productId(UUID.randomUUID())
                        .productName("Conservative Fund B")
                        .productType("Reksa Dana Pasar Uang")
                        .navPrice(new BigDecimal("1100.00"))
                        .build()
        );
    }

    @Test
    void showProduct_Conservative() {
        // Arrange
        String riskProfile = "CONSERVATIVE";
        when(productQueryService.listByRisk(riskProfile)).thenReturn(mockProducts);
        when(messageSource.getMessage(
                eq("PRODUCT_LIST_SUCCESS"), 
                any(Object[].class), 
                eq(locale)))
                .thenReturn("Products retrieved successfully");

        // Act
        ResponseEntity<ResponseWrapper<List<MstProducts>>> response = 
                productController.showProduct(riskProfile, locale);

        // Assert
        assertNotNull(response);
        assertEquals(200, response.getStatusCodeValue());
        assertNotNull(response.getBody());
        assertEquals(2, response.getBody().getData().size());
        verify(productQueryService, times(1)).listByRisk(riskProfile);
    }

    @Test
    void showProduct_Moderate() {
        // Arrange
        String riskProfile = "MODERATE";
        List<MstProducts> moderateProducts = Collections.singletonList(
                MstProducts.builder()
                        .productId(UUID.randomUUID())
                        .productName("Moderate Fund")
                        .productType("Reksa Dana Campuran")
                        .navPrice(new BigDecimal("1500.00"))
                        .build()
        );
        
        when(productQueryService.listByRisk(riskProfile)).thenReturn(moderateProducts);
        when(messageSource.getMessage(
                eq("PRODUCT_LIST_SUCCESS"), 
                any(Object[].class), 
                eq(locale)))
                .thenReturn("Products retrieved successfully");

        // Act
        ResponseEntity<ResponseWrapper<List<MstProducts>>> response = 
                productController.showProduct(riskProfile, locale);

        // Assert
        assertNotNull(response);
        assertEquals(200, response.getStatusCodeValue());
        assertNotNull(response.getBody());
        assertEquals(1, response.getBody().getData().size());
        assertEquals("Moderate Fund", response.getBody().getData().get(0).getProductName());
        verify(productQueryService, times(1)).listByRisk(riskProfile);
    }

    @Test
    void showProduct_Aggressive() {
        // Arrange
        String riskProfile = "AGGRESSIVE";
        List<MstProducts> aggressiveProducts = Arrays.asList(
                MstProducts.builder()
                        .productId(UUID.randomUUID())
                        .productName("Aggressive Fund A")
                        .productType("Reksa Dana Saham")
                        .navPrice(new BigDecimal("2000.00"))
                        .build(),
                MstProducts.builder()
                        .productId(UUID.randomUUID())
                        .productName("Aggressive Fund B")
                        .productType("Reksa Dana Saham")
                        .navPrice(new BigDecimal("2500.00"))
                        .build()
        );
        
        when(productQueryService.listByRisk(riskProfile)).thenReturn(aggressiveProducts);
        when(messageSource.getMessage(
                eq("PRODUCT_LIST_SUCCESS"), 
                any(Object[].class), 
                eq(locale)))
                .thenReturn("Products retrieved successfully");

        // Act
        ResponseEntity<ResponseWrapper<List<MstProducts>>> response = 
                productController.showProduct(riskProfile, locale);

        // Assert
        assertNotNull(response);
        assertEquals(200, response.getStatusCodeValue());
        assertNotNull(response.getBody());
        assertEquals(2, response.getBody().getData().size());
        verify(productQueryService, times(1)).listByRisk(riskProfile);
    }

    @Test
    void showProduct_EmptyResult() {
        // Arrange
        String riskProfile = "INVALID";
        when(productQueryService.listByRisk(riskProfile)).thenReturn(Collections.emptyList());
        when(messageSource.getMessage(
                eq("PRODUCT_LIST_SUCCESS"), 
                any(Object[].class), 
                eq(locale)))
                .thenReturn("Products retrieved successfully");

        // Act
        ResponseEntity<ResponseWrapper<List<MstProducts>>> response = 
                productController.showProduct(riskProfile, locale);

        // Assert
        assertNotNull(response);
        assertEquals(200, response.getStatusCodeValue());
        assertNotNull(response.getBody());
        assertTrue(response.getBody().getData().isEmpty());
        verify(productQueryService, times(1)).listByRisk(riskProfile);
    }

    @Test
    void showProduct_CaseInsensitive() {
        // Arrange
        String riskProfile = "conservative";
        when(productQueryService.listByRisk(riskProfile)).thenReturn(mockProducts);
        when(messageSource.getMessage(
                eq("PRODUCT_LIST_SUCCESS"), 
                any(Object[].class), 
                eq(locale)))
                .thenReturn("Products retrieved successfully");

        // Act
        ResponseEntity<ResponseWrapper<List<MstProducts>>> response = 
                productController.showProduct(riskProfile, locale);

        // Assert
        assertNotNull(response);
        assertEquals(200, response.getStatusCodeValue());
        assertNotNull(response.getBody());
        assertEquals(2, response.getBody().getData().size());
        verify(productQueryService, times(1)).listByRisk(riskProfile);
    }

    @Test
    void showProduct_Low() {
        // Arrange
        String riskProfile = "LOW";
        when(productQueryService.listByRisk(riskProfile)).thenReturn(mockProducts);
        when(messageSource.getMessage(
                eq("PRODUCT_LIST_SUCCESS"), 
                any(Object[].class), 
                eq(locale)))
                .thenReturn("Products retrieved successfully");

        // Act
        ResponseEntity<ResponseWrapper<List<MstProducts>>> response = 
                productController.showProduct(riskProfile, locale);

        // Assert
        assertNotNull(response);
        assertEquals(200, response.getStatusCodeValue());
        assertNotNull(response.getBody());
        assertEquals(2, response.getBody().getData().size());
        verify(productQueryService, times(1)).listByRisk(riskProfile);
    }

    @Test
    void showProduct_Medium() {
        // Arrange
        String riskProfile = "MEDIUM";
        List<MstProducts> mediumProducts = Collections.singletonList(
                MstProducts.builder()
                        .productId(UUID.randomUUID())
                        .productName("Medium Fund")
                        .productType("Reksa Dana Campuran")
                        .navPrice(new BigDecimal("1500.00"))
                        .build()
        );
        
        when(productQueryService.listByRisk(riskProfile)).thenReturn(mediumProducts);
        when(messageSource.getMessage(
                eq("PRODUCT_LIST_SUCCESS"), 
                any(Object[].class), 
                eq(locale)))
                .thenReturn("Products retrieved successfully");

        // Act
        ResponseEntity<ResponseWrapper<List<MstProducts>>> response = 
                productController.showProduct(riskProfile, locale);

        // Assert
        assertNotNull(response);
        assertEquals(200, response.getStatusCodeValue());
        assertNotNull(response.getBody());
        assertEquals(1, response.getBody().getData().size());
        verify(productQueryService, times(1)).listByRisk(riskProfile);
    }

    @Test
    void showProduct_High() {
        // Arrange
        String riskProfile = "HIGH";
        List<MstProducts> highProducts = Collections.singletonList(
                MstProducts.builder()
                        .productId(UUID.randomUUID())
                        .productName("High Risk Fund")
                        .productType("Reksa Dana Saham")
                        .navPrice(new BigDecimal("3000.00"))
                        .build()
        );
        
        when(productQueryService.listByRisk(riskProfile)).thenReturn(highProducts);
        when(messageSource.getMessage(
                eq("PRODUCT_LIST_SUCCESS"), 
                any(Object[].class), 
                eq(locale)))
                .thenReturn("Products retrieved successfully");

        // Act
        ResponseEntity<ResponseWrapper<List<MstProducts>>> response = 
                productController.showProduct(riskProfile, locale);

        // Assert
        assertNotNull(response);
        assertEquals(200, response.getStatusCodeValue());
        assertNotNull(response.getBody());
        assertEquals(1, response.getBody().getData().size());
        assertEquals("High Risk Fund", response.getBody().getData().get(0).getProductName());
        verify(productQueryService, times(1)).listByRisk(riskProfile);
    }
}
