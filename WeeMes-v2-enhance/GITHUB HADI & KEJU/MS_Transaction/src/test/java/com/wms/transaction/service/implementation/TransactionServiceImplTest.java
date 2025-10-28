package com.wms.transaction.service.implementation;

import com.wms.transaction.dto.request.TransactionRequest;
import com.wms.transaction.dto.response.TransactionResponse;
import com.wms.transaction.dto.response.TransactionHistoryResponse;
import com.wms.transaction.entity.MstProducts;
import com.wms.transaction.entity.Transaction;
import com.wms.transaction.kafka.AuditEventProducer;
import com.wms.transaction.repository.MstProductsRepository;
import com.wms.transaction.repository.TransactionRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.context.MessageSource;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.util.*;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class TransactionServiceImplTest {

    @Mock
    private TransactionRepository transactionRepository;

    @Mock
    private MstProductsRepository productsRepository;

    @Mock
    private AuditEventProducer auditEventProducer;

    @Mock
    private MessageSource messageSource;

    @InjectMocks
    private TransactionServiceImpl transactionService;

    private UUID customerId;
    private UUID productId;
    private UUID goalId;
    private MstProducts testProduct;
    private TransactionRequest testRequest;

    @BeforeEach
    void setUp() {
        customerId = UUID.randomUUID();
        productId = UUID.randomUUID();
        goalId = UUID.randomUUID();

        testProduct = MstProducts.builder()
                .productId(productId)
                .productName("Test Product")
                .productType("Reksa Dana Saham")
                .navPrice(new BigDecimal("1000.00"))
                .build();

        testRequest = TransactionRequest.builder()
                .customerId(customerId)
                .productId(productId)
                .goalId(goalId)
                .amount(new BigDecimal("5000000.00"))
                .build();
    }

    @Test
    void createBuyTransaction_Success() {
        // Arrange
        when(productsRepository.findById(productId)).thenReturn(Optional.of(testProduct));
        when(messageSource.getMessage(eq("TX_CREATED_SUCCESS"), any(), any()))
                .thenReturn("Transaction created successfully");
        
        Transaction savedTransaction = Transaction.builder()
                .transactionId(UUID.randomUUID())
                .idCustomer(customerId)
                .idProduct(productId)
                .idGoal(goalId)
                .type("BUY")
                .amount(testRequest.getAmount())
                .status("PENDING")
                .navDate(LocalDate.now())
                .createdAt(OffsetDateTime.now())
                .build();
        
        when(transactionRepository.save(any(Transaction.class))).thenReturn(savedTransaction);

        // Act
        TransactionResponse response = transactionService.createBuyTransaction(testRequest);

        // Assert
        assertNotNull(response);
        assertEquals("PENDING", response.getStatus());
        assertNotNull(response.getNavPrice());
        assertNotNull(response.getEstimatedUnits());
        verify(transactionRepository, times(1)).save(any(Transaction.class));
        verify(auditEventProducer, times(1)).sendAuditEvent(
                eq("TRANSACTION_CREATE"),
                anyString(),
                any(),
                eq("SUCCESS"),
                anyString()
        );
    }

    @Test
    void createBuyTransaction_ProductNotFound() {
        // Arrange
        when(productsRepository.findById(productId)).thenReturn(Optional.empty());
        when(messageSource.getMessage(eq("INVALID_PRODUCT_ID"), any(), any()))
                .thenReturn("Invalid product ID");

        // Act
        TransactionResponse response = transactionService.createBuyTransaction(testRequest);

        // Assert
        assertNotNull(response);
        assertEquals("FAILED", response.getStatus());
        verify(transactionRepository, never()).save(any(Transaction.class));
    }

    @Test
    void getTransactionHistory_Success() {
        // Arrange
        List<Transaction> mockTransactions = Arrays.asList(
                Transaction.builder()
                        .transactionId(UUID.randomUUID())
                        .idCustomer(customerId)
                        .idProduct(productId)
                        .type("BUY")
                        .amount(new BigDecimal("1000000"))
                        .status("SETTLED")
                        .build(),
                Transaction.builder()
                        .transactionId(UUID.randomUUID())
                        .idCustomer(customerId)
                        .idProduct(productId)
                        .type("BUY")
                        .amount(new BigDecimal("2000000"))
                        .status("PENDING")
                        .build()
        );
        
        when(transactionRepository.findByIdCustomer(customerId)).thenReturn(mockTransactions);

        // Act
        List<Transaction> result = transactionService.getTransactionHistory(customerId);

        // Assert
        assertNotNull(result);
        assertEquals(2, result.size());
        verify(transactionRepository, times(1)).findByIdCustomer(customerId);
    }

    @Test
    void getTransactionHistory_EmptyList() {
        // Arrange
        when(transactionRepository.findByIdCustomer(customerId)).thenReturn(Collections.emptyList());

        // Act
        List<Transaction> result = transactionService.getTransactionHistory(customerId);

        // Assert
        assertNotNull(result);
        assertTrue(result.isEmpty());
        verify(transactionRepository, times(1)).findByIdCustomer(customerId);
    }

    @Test
    void getTransactionHistoryView_Success() {
        // Arrange
        UUID transactionId1 = UUID.randomUUID();
        UUID transactionId2 = UUID.randomUUID();
        
        List<Transaction> mockTransactions = Arrays.asList(
                Transaction.builder()
                        .transactionId(transactionId1)
                        .idCustomer(customerId)
                        .idProduct(productId)
                        .idGoal(goalId)
                        .type("BUY")
                        .amount(new BigDecimal("1000000"))
                        .status("SETTLED")
                        .navDate(LocalDate.now())
                        .settledUnits(new BigDecimal("1000.000000000"))
                        .createdAt(OffsetDateTime.now())
                        .build(),
                Transaction.builder()
                        .transactionId(transactionId2)
                        .idCustomer(customerId)
                        .idProduct(productId)
                        .idGoal(goalId)
                        .type("BUY")
                        .amount(new BigDecimal("2000000"))
                        .status("PENDING")
                        .navDate(LocalDate.now())
                        .createdAt(OffsetDateTime.now())
                        .build()
        );
        
        when(transactionRepository.findByIdCustomer(customerId)).thenReturn(mockTransactions);
        when(productsRepository.findAllById(anyList())).thenReturn(Collections.singletonList(testProduct));

        // Act
        List<TransactionHistoryResponse> result = transactionService.getTransactionHistoryView(customerId);

        // Assert
        assertNotNull(result);
        assertEquals(2, result.size());
        assertEquals("Test Product", result.get(0).getProductName());
        assertEquals("Test Product", result.get(1).getProductName());
        verify(transactionRepository, times(1)).findByIdCustomer(customerId);
        verify(productsRepository, times(1)).findAllById(anyList());
    }

    @Test
    void getTransactionHistoryView_EmptyList() {
        // Arrange
        when(transactionRepository.findByIdCustomer(customerId)).thenReturn(Collections.emptyList());

        // Act
        List<TransactionHistoryResponse> result = transactionService.getTransactionHistoryView(customerId);

        // Assert
        assertNotNull(result);
        assertTrue(result.isEmpty());
        verify(transactionRepository, times(1)).findByIdCustomer(customerId);
        verify(productsRepository, never()).findAllById(anyList());
    }
}
