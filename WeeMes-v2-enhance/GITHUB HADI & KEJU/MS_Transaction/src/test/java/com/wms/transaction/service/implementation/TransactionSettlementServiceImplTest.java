package com.wms.transaction.service.implementation;

import com.wms.transaction.entity.MstProducts;
import com.wms.transaction.entity.NavBalance;
import com.wms.transaction.entity.Transaction;
import com.wms.transaction.kafka.AuditEventProducer;
import com.wms.transaction.repository.MstProductsRepository;
import com.wms.transaction.repository.NavBalanceRepository;
import com.wms.transaction.repository.TransactionRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.mockito.junit.jupiter.MockitoSettings;
import org.mockito.quality.Strictness;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.OffsetDateTime;
import java.util.*;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@MockitoSettings(strictness = Strictness.LENIENT)
class TransactionSettlementServiceImplTest {

    @Mock
    private TransactionRepository transactionRepository;

    @Mock
    private NavBalanceRepository navBalanceRepository;

    @Mock
    private MstProductsRepository productsRepository;

    @Mock
    private AuditEventProducer auditEventProducer;

    @InjectMocks
    private TransactionSettlementServiceImpl settlementService;

    private UUID customerId;
    private UUID productId;
    private UUID goalId;
    private LocalDate testDate;
    private Transaction pendingTransaction;
    private NavBalance navBalance;
    private MstProducts product;

    @BeforeEach
    void setUp() {
        customerId = UUID.randomUUID();
        productId = UUID.randomUUID();
        goalId = UUID.randomUUID();
        testDate = LocalDate.of(2025, 10, 26);

        pendingTransaction = Transaction.builder()
                .transactionId(UUID.randomUUID())
                .idCustomer(customerId)
                .idProduct(productId)
                .idGoal(goalId)
                .type("BUY")
                .amount(new BigDecimal("5000000.00"))
                .status("PENDING")
                .navDate(testDate)
                .createdAt(OffsetDateTime.now())
                .build();

        navBalance = NavBalance.builder()
                .navId(UUID.randomUUID())
                .idProduct(productId)
                .navPrice(new BigDecimal("1000.00"))
                .navDate(testDate)
                .createdAt(OffsetDateTime.now())
                .build();

        product = MstProducts.builder()
                .productId(productId)
                .productName("Test Product")
                .productType("Reksa Dana Saham")
                .navPrice(new BigDecimal("1000.00"))
                .build();
    }

    @Test
    void settleTransactions_Success() {
        // Arrange
        LocalTime currentTime = LocalTime.now();
        List<Transaction> pendingTransactions = Collections.singletonList(pendingTransaction);
        when(transactionRepository.findByStatusAndNavDate("PENDING", testDate))
                .thenReturn(pendingTransactions);
        when(navBalanceRepository.findTopByIdProductAndNavDateLessThanEqualOrderByNavDateDesc(productId, testDate))
                .thenReturn(Optional.of(navBalance));
        when(transactionRepository.save(any(Transaction.class)))
                .thenAnswer(invocation -> invocation.getArgument(0));

        // Act
        String result = settlementService.settleTransactions(testDate);

        // Assert
        assertNotNull(result);
        if (currentTime.isBefore(LocalTime.of(17, 0))) {
            assertEquals("Market still open — settlement postponed.", result);
        } else {
            assertTrue(result.contains("Settled 1 transactions"));
            verify(transactionRepository, times(1)).save(argThat(tx ->
                    tx.getStatus().equals("SETTLED") && tx.getSettledUnits() != null
            ));
            verify(auditEventProducer, times(1)).sendAuditEvent(
                    eq("TRANSACTION_SETTLED"),
                    anyString(),
                    any(),
                    eq("SUCCESS"),
                    anyString()
            );
        }
    }

    @Test
    void settleTransactions_NoPendingTransactions() {
        // Arrange
        LocalTime currentTime = LocalTime.now();
        when(transactionRepository.findByStatusAndNavDate("PENDING", testDate))
                .thenReturn(Collections.emptyList());

        // Act
        String result = settlementService.settleTransactions(testDate);

        // Assert
        assertNotNull(result);
        if (currentTime.isBefore(LocalTime.of(17, 0))) {
            assertEquals("Market still open — settlement postponed.", result);
        } else {
            assertEquals("No pending transactions.", result);
            verify(transactionRepository, times(1)).findByStatusAndNavDate("PENDING", testDate);
        }
        verify(transactionRepository, never()).save(any(Transaction.class));
        verify(auditEventProducer, never()).sendAuditEvent(anyString(), any(), any(), anyString(), anyString());
    }

    @Test
    void settleTransactions_NoNavAvailable() {
        // Arrange
        LocalTime currentTime = LocalTime.now();
        List<Transaction> pendingTransactions = Collections.singletonList(pendingTransaction);
        when(transactionRepository.findByStatusAndNavDate("PENDING", testDate))
                .thenReturn(pendingTransactions);
        when(navBalanceRepository.findTopByIdProductAndNavDateLessThanEqualOrderByNavDateDesc(productId, testDate))
                .thenReturn(Optional.empty());
        when(productsRepository.findById(productId)).thenReturn(Optional.empty());

        // Act
        String result = settlementService.settleTransactions(testDate);

        // Assert
        assertNotNull(result);
        if (currentTime.isBefore(LocalTime.of(17, 0))) {
            assertEquals("Market still open — settlement postponed.", result);
        } else {
            assertTrue(result.contains("Settled 0 transactions"));
            verify(transactionRepository, never()).save(any(Transaction.class));
            verify(auditEventProducer, times(1)).sendAuditEvent(
                    eq("TRANSACTION_SETTLED"),
                    anyString(),
                    any(),
                    eq("FAILED"),
                    contains("No NAV available")
            );
        }
    }

    @Test
    void settleTransactions_FallbackToProductNav() {
        // Arrange
        LocalTime currentTime = LocalTime.now();
        List<Transaction> pendingTransactions = Collections.singletonList(pendingTransaction);
        when(transactionRepository.findByStatusAndNavDate("PENDING", testDate))
                .thenReturn(pendingTransactions);
        when(navBalanceRepository.findTopByIdProductAndNavDateLessThanEqualOrderByNavDateDesc(productId, testDate))
                .thenReturn(Optional.empty());
        when(productsRepository.findById(productId)).thenReturn(Optional.of(product));
        when(transactionRepository.save(any(Transaction.class)))
                .thenAnswer(invocation -> invocation.getArgument(0));

        // Act
        String result = settlementService.settleTransactions(testDate);

        // Assert
        assertNotNull(result);
        if (currentTime.isBefore(LocalTime.of(17, 0))) {
            assertEquals("Market still open — settlement postponed.", result);
        } else {
            assertTrue(result.contains("Settled 1 transactions"));
            verify(productsRepository, times(1)).findById(productId);
            verify(transactionRepository, times(1)).save(any(Transaction.class));
        }
    }

    @Test
    void settleTransactions_MultipleTransactions() {
        // Arrange
        LocalTime currentTime = LocalTime.now();
        Transaction transaction2 = Transaction.builder()
                .transactionId(UUID.randomUUID())
                .idCustomer(customerId)
                .idProduct(productId)
                .idGoal(goalId)
                .type("BUY")
                .amount(new BigDecimal("3000000.00"))
                .status("PENDING")
                .navDate(testDate)
                .createdAt(OffsetDateTime.now())
                .build();

        List<Transaction> pendingTransactions = Arrays.asList(pendingTransaction, transaction2);
        when(transactionRepository.findByStatusAndNavDate("PENDING", testDate))
                .thenReturn(pendingTransactions);
        when(navBalanceRepository.findTopByIdProductAndNavDateLessThanEqualOrderByNavDateDesc(productId, testDate))
                .thenReturn(Optional.of(navBalance));
        when(transactionRepository.save(any(Transaction.class)))
                .thenAnswer(invocation -> invocation.getArgument(0));

        // Act
        String result = settlementService.settleTransactions(testDate);

        // Assert
        assertNotNull(result);
        if (currentTime.isBefore(LocalTime.of(17, 0))) {
            assertEquals("Market still open — settlement postponed.", result);
        } else {
            assertTrue(result.contains("Settled 2 transactions"));
            verify(transactionRepository, times(2)).save(any(Transaction.class));
            verify(auditEventProducer, times(2)).sendAuditEvent(
                    eq("TRANSACTION_SETTLED"),
                    anyString(),
                    any(),
                    eq("SUCCESS"),
                    anyString()
            );
        }
    }

    @Test
    void settleTransactions_CalculatesUnitsCorrectly() {
        // Arrange
        LocalTime currentTime = LocalTime.now();
        List<Transaction> pendingTransactions = Collections.singletonList(pendingTransaction);
        when(transactionRepository.findByStatusAndNavDate("PENDING", testDate))
                .thenReturn(pendingTransactions);
        when(navBalanceRepository.findTopByIdProductAndNavDateLessThanEqualOrderByNavDateDesc(productId, testDate))
                .thenReturn(Optional.of(navBalance));
        when(transactionRepository.save(any(Transaction.class)))
                .thenAnswer(invocation -> invocation.getArgument(0));

        // Act
        settlementService.settleTransactions(testDate);

        // Assert
        if (currentTime.isAfter(LocalTime.of(17, 0)) || currentTime.equals(LocalTime.of(17, 0))) {
            verify(transactionRepository, times(1)).save(argThat(tx -> {
                // 5,000,000 / 1,000 = 5,000 units
                BigDecimal expectedUnits = new BigDecimal("5000.000000");
                return tx.getSettledUnits() != null &&
                        tx.getSettledUnits().compareTo(expectedUnits) == 0;
            }));
        }
    }

    @Test
    void settleTransactions_ExceptionHandling() {
        // Arrange
        LocalTime currentTime = LocalTime.now();
        List<Transaction> pendingTransactions = Collections.singletonList(pendingTransaction);
        when(transactionRepository.findByStatusAndNavDate("PENDING", testDate))
                .thenReturn(pendingTransactions);
        when(navBalanceRepository.findTopByIdProductAndNavDateLessThanEqualOrderByNavDateDesc(productId, testDate))
                .thenThrow(new RuntimeException("Database error"));

        // Act
        String result = settlementService.settleTransactions(testDate);

        // Assert
        assertNotNull(result);
        if (currentTime.isBefore(LocalTime.of(17, 0))) {
            assertEquals("Market still open — settlement postponed.", result);
        } else {
            assertTrue(result.contains("Settled 0 transactions"));
            verify(transactionRepository, never()).save(any(Transaction.class));
            verify(auditEventProducer, times(1)).sendAuditEvent(
                    eq("TRANSACTION_SETTLED"),
                    anyString(),
                    any(),
                    eq("FAILED"),
                    contains("Settlement failed")
            );
        }
    }

    @Test
    void settleTransactions_PartialSuccess() {
        // Arrange
        LocalTime currentTime = LocalTime.now();
        Transaction transaction2 = Transaction.builder()
                .transactionId(UUID.randomUUID())
                .idCustomer(customerId)
                .idProduct(UUID.randomUUID()) // Different product with no NAV
                .idGoal(goalId)
                .type("BUY")
                .amount(new BigDecimal("3000000.00"))
                .status("PENDING")
                .navDate(testDate)
                .createdAt(OffsetDateTime.now())
                .build();

        List<Transaction> pendingTransactions = Arrays.asList(pendingTransaction, transaction2);
        when(transactionRepository.findByStatusAndNavDate("PENDING", testDate))
                .thenReturn(pendingTransactions);
        when(navBalanceRepository.findTopByIdProductAndNavDateLessThanEqualOrderByNavDateDesc(eq(productId), eq(testDate)))
                .thenReturn(Optional.of(navBalance));
        when(navBalanceRepository.findTopByIdProductAndNavDateLessThanEqualOrderByNavDateDesc(
                argThat(id -> !id.equals(productId)), eq(testDate)))
                .thenReturn(Optional.empty());
        when(productsRepository.findById(argThat(id -> !id.equals(productId))))
                .thenReturn(Optional.empty());
        when(transactionRepository.save(any(Transaction.class)))
                .thenAnswer(invocation -> invocation.getArgument(0));

        // Act
        String result = settlementService.settleTransactions(testDate);

        // Assert
        assertNotNull(result);
        if (currentTime.isBefore(LocalTime.of(17, 0))) {
            assertEquals("Market still open — settlement postponed.", result);
        } else {
            assertTrue(result.contains("Settled 1 transactions"));
            verify(transactionRepository, times(1)).save(any(Transaction.class));
            verify(auditEventProducer, times(1)).sendAuditEvent(
                    eq("TRANSACTION_SETTLED"),
                    anyString(),
                    any(),
                    eq("SUCCESS"),
                    anyString()
            );
            verify(auditEventProducer, times(1)).sendAuditEvent(
                    eq("TRANSACTION_SETTLED"),
                    anyString(),
                    any(),
                    eq("FAILED"),
                    anyString()
            );
        }
    }
}