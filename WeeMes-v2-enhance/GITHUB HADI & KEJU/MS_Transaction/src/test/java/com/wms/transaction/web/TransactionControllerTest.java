package com.wms.transaction.web;

import com.wms.transaction.dto.request.NavRequest;
import com.wms.transaction.dto.request.TransactionRequest;
import com.wms.transaction.dto.response.NavResponse;
import com.wms.transaction.dto.response.TransactionResponse;
import com.wms.transaction.dto.response.TransactionHistoryResponse;
import com.wms.transaction.service.interfacing.NavUpdateService;
import com.wms.transaction.service.interfacing.TransactionService;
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
import java.time.LocalDateTime;
import java.util.*;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class TransactionControllerTest {

    @Mock
    private NavUpdateService navUpdateService;

    @Mock
    private TransactionService transactionService;

    @Mock
    private MessageSource messageSource;

    @InjectMocks
    private TransactionController transactionController;

    private UUID customerId;
    private UUID productId;
    private UUID goalId;
    private Locale locale;

    @BeforeEach
    void setUp() {
        customerId = UUID.randomUUID();
        productId = UUID.randomUUID();
        goalId = UUID.randomUUID();
        locale = Locale.ENGLISH;
    }

    @Test
    void updateNav_WithDate() {
        // Arrange
        LocalDate testDate = LocalDate.of(2025, 10, 26);
        NavRequest request = NavRequest.builder()
                .date(testDate)
                .build();
        
        NavResponse navResponse = NavResponse.builder()
                .message("NAV updated successfully")
                .timestamp(LocalDateTime.now())
                .updatedProducts(Collections.emptyList())
                .build();
        
        when(navUpdateService.updateNavForDate(testDate)).thenReturn(navResponse);
        when(messageSource.getMessage(eq("NAV_UPDATE_SUCCESS"), any(), eq(locale)))
                .thenReturn("NAV update successful");

        // Act
        ResponseEntity<ResponseWrapper<NavResponse>> response = 
                transactionController.updateNav(request, locale);

        // Assert
        assertNotNull(response);
        assertEquals(200, response.getStatusCodeValue());
        assertNotNull(response.getBody());
        assertEquals(navResponse, response.getBody().getData());
        verify(navUpdateService, times(1)).updateNavForDate(testDate);
    }

    @Test
    void updateNav_WithoutDate() {
        // Arrange
        NavRequest request = NavRequest.builder().build();
        LocalDate today = LocalDate.now();
        
        NavResponse navResponse = NavResponse.builder()
                .message("NAV updated successfully")
                .timestamp(LocalDateTime.now())
                .updatedProducts(Collections.emptyList())
                .build();
        
        when(navUpdateService.updateNavForDate(today)).thenReturn(navResponse);
        when(messageSource.getMessage(eq("NAV_UPDATE_SUCCESS"), any(), eq(locale)))
                .thenReturn("NAV update successful");

        // Act
        ResponseEntity<ResponseWrapper<NavResponse>> response = 
                transactionController.updateNav(request, locale);

        // Assert
        assertNotNull(response);
        assertEquals(200, response.getStatusCodeValue());
        verify(navUpdateService, times(1)).updateNavForDate(today);
    }

    @Test
    void updateNav_NullRequest() {
        // Arrange
        LocalDate today = LocalDate.now();
        NavResponse navResponse = NavResponse.builder()
                .message("NAV updated successfully")
                .timestamp(LocalDateTime.now())
                .updatedProducts(Collections.emptyList())
                .build();
        
        when(navUpdateService.updateNavForDate(today)).thenReturn(navResponse);
        when(messageSource.getMessage(eq("NAV_UPDATE_SUCCESS"), any(), eq(locale)))
                .thenReturn("NAV update successful");

        // Act
        ResponseEntity<ResponseWrapper<NavResponse>> response = 
                transactionController.updateNav(null, locale);

        // Assert
        assertNotNull(response);
        assertEquals(200, response.getStatusCodeValue());
        verify(navUpdateService, times(1)).updateNavForDate(today);
    }

    @Test
    void checkStatus_Success() {
        // Arrange
        when(messageSource.getMessage(eq("NAV_STATUS_OK"), any(), eq(locale)))
                .thenReturn("NAV Service is running");

        // Act
        ResponseEntity<ResponseWrapper<String>> response = 
                transactionController.checkStatus(locale);

        // Assert
        assertNotNull(response);
        assertEquals(200, response.getStatusCodeValue());
        assertNotNull(response.getBody());
        assertEquals("NAV Service Running normally", response.getBody().getData());
    }

    @Test
    void buy_Success() {
        // Arrange
        TransactionRequest request = TransactionRequest.builder()
                .customerId(customerId)
                .productId(productId)
                .goalId(goalId)
                .amount(new BigDecimal("5000000.00"))
                .build();
        
        TransactionResponse transactionResponse = TransactionResponse.builder()
                .message("Transaction created successfully")
                .status("PENDING")
                .navPrice(new BigDecimal("1000.00"))
                .estimatedUnits(new BigDecimal("5000.000000000"))
                .navDate(LocalDate.now())
                .build();
        
        when(transactionService.createBuyTransaction(request)).thenReturn(transactionResponse);
        when(messageSource.getMessage(eq("TRANSACTION_BUY_SUCCESS"), any(), eq(locale)))
                .thenReturn("Buy transaction successful");

        // Act
        ResponseEntity<ResponseWrapper<TransactionResponse>> response = 
                transactionController.buy(request, locale);

        // Assert
        assertNotNull(response);
        assertEquals(200, response.getStatusCodeValue());
        assertNotNull(response.getBody());
        assertEquals(transactionResponse, response.getBody().getData());
        verify(transactionService, times(1)).createBuyTransaction(request);
    }

    @Test
    void buy_WithNullGoalId() {
        // Arrange
        TransactionRequest request = TransactionRequest.builder()
                .customerId(customerId)
                .productId(productId)
                .goalId(null)
                .amount(new BigDecimal("5000000.00"))
                .build();
        
        TransactionResponse transactionResponse = TransactionResponse.builder()
                .message("Transaction created successfully")
                .status("PENDING")
                .navPrice(new BigDecimal("1000.00"))
                .estimatedUnits(new BigDecimal("5000.000000000"))
                .navDate(LocalDate.now())
                .build();
        
        when(transactionService.createBuyTransaction(request)).thenReturn(transactionResponse);
        when(messageSource.getMessage(eq("TRANSACTION_BUY_SUCCESS"), any(), eq(locale)))
                .thenReturn("Buy transaction successful");

        // Act
        ResponseEntity<ResponseWrapper<TransactionResponse>> response = 
                transactionController.buy(request, locale);

        // Assert
        assertNotNull(response);
        assertEquals(200, response.getStatusCodeValue());
        verify(transactionService, times(1)).createBuyTransaction(request);
    }

    @Test
    void history_Success() {
        // Arrange
        List<TransactionHistoryResponse> historyList = Arrays.asList(
                TransactionHistoryResponse.builder()
                        .transactionId(UUID.randomUUID())
                        .idCustomer(customerId)
                        .productName("Product A")
                        .type("BUY")
                        .amount(new BigDecimal("1000000"))
                        .status("SETTLED")
                        .build(),
                TransactionHistoryResponse.builder()
                        .transactionId(UUID.randomUUID())
                        .idCustomer(customerId)
                        .productName("Product B")
                        .type("BUY")
                        .amount(new BigDecimal("2000000"))
                        .status("PENDING")
                        .build()
        );
        
        when(transactionService.getTransactionHistoryView(customerId)).thenReturn(historyList);
        when(messageSource.getMessage(
                eq("TRANSACTION_HISTORY_SUCCESS"), 
                any(Object[].class), 
                eq(locale)))
                .thenReturn("Transaction history retrieved successfully");

        // Act
        ResponseEntity<ResponseWrapper<List<TransactionHistoryResponse>>> response = 
                transactionController.history(customerId, locale);

        // Assert
        assertNotNull(response);
        assertEquals(200, response.getStatusCodeValue());
        assertNotNull(response.getBody());
        assertEquals(2, response.getBody().getData().size());
        verify(transactionService, times(1)).getTransactionHistoryView(customerId);
    }

    @Test
    void history_EmptyList() {
        // Arrange
        when(transactionService.getTransactionHistoryView(customerId))
                .thenReturn(Collections.emptyList());
        when(messageSource.getMessage(
                eq("TRANSACTION_HISTORY_SUCCESS"), 
                any(Object[].class), 
                eq(locale)))
                .thenReturn("Transaction history retrieved successfully");

        // Act
        ResponseEntity<ResponseWrapper<List<TransactionHistoryResponse>>> response = 
                transactionController.history(customerId, locale);

        // Assert
        assertNotNull(response);
        assertEquals(200, response.getStatusCodeValue());
        assertNotNull(response.getBody());
        assertTrue(response.getBody().getData().isEmpty());
        verify(transactionService, times(1)).getTransactionHistoryView(customerId);
    }
}
