package com.wms.transaction.service.implementation;

import com.wms.transaction.dto.request.TransactionRequest;
import com.wms.transaction.dto.response.TransactionResponse;
import com.wms.transaction.dto.response.TransactionHistoryResponse;
import com.wms.transaction.entity.MstProducts;
import com.wms.transaction.entity.Transaction;
import com.wms.transaction.kafka.AuditEventProducer;
import com.wms.transaction.repository.MstProductsRepository;
import com.wms.transaction.repository.TransactionRepository;
import com.wms.transaction.service.interfacing.TransactionService;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.MessageSource;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.*;
import java.util.*;
import java.util.stream.Collectors;

/**
 * Implements user buy transaction flow with JSON response.
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class TransactionServiceImpl implements TransactionService {

    private final TransactionRepository transactionRepository;
    private final MstProductsRepository productsRepository;
    private final AuditEventProducer auditEventProducer;
    private final MessageSource messageSource;
    private static final ZoneId ZONE = ZoneId.of("Asia/Jakarta");

    /**
     * Creates a buy transaction that will be settled later at NAV update time.
     * Returns structured JSON (TransactionResponse).
     */
    @Override
    @Transactional
    public TransactionResponse createBuyTransaction(TransactionRequest request) {
        log.info("Creating BUY transaction for customer={} product={} amount={}",
                request.getCustomerId(), request.getProductId(), request.getAmount());

        // Determine current time for 16:00 settlement cutoff
        LocalTime now = LocalTime.now(ZONE);

        // Get product NAV
        Optional<MstProducts> optProduct = productsRepository.findById(request.getProductId());
        if (optProduct.isEmpty()) {
            log.warn("Product not found: {}", request.getProductId());
            return TransactionResponse.builder()
                    .message(messageSource.getMessage("INVALID_PRODUCT_ID", null, LocaleContextHolder.getLocale()))
                    .status("FAILED")
                    .build();
        }

        MstProducts product = optProduct.get();
        BigDecimal navPrice = product.getNavPrice();
        LocalDate nDate = LocalDate.now(ZONE);
        BigDecimal estimatedUnits = request.getAmount().divide(navPrice, 9, RoundingMode.HALF_UP);
        //check if transaction above 4 pm
        if (now.isAfter(LocalTime.of(16, 0))){
            nDate = LocalDate.now(ZONE).plusDays(1);
        }

        // Create transaction
        Transaction tx = Transaction.builder()
                .idCustomer(request.getCustomerId())
                .idProduct(request.getProductId())
                .idGoal(request.getGoalId())
                .type("BUY")
                .amount(request.getAmount())
                .status("PENDING")
                .navDate(nDate)
                .createdAt(OffsetDateTime.now(ZONE))
                .build();

        transactionRepository.save(tx);
        log.info("Transaction created successfully with ID {}", tx.getTransactionId());

        // Audit log
        auditEventProducer.sendAuditEvent(
                "TRANSACTION_CREATE",
                request.getCustomerId() != null ? request.getCustomerId().toString() : null,
                null,
                "SUCCESS",
                String.format("BUY %s Amount=%s NAV=%s",
                        tx.getTransactionId(),
                        request.getAmount().setScale(2, RoundingMode.HALF_UP).toPlainString(),
                        navPrice.setScale(4, RoundingMode.HALF_UP).toPlainString())
        );

        // JSON response
        return TransactionResponse.builder()
                .message(messageSource.getMessage("TX_CREATED_SUCCESS", null, LocaleContextHolder.getLocale()))
                .status("PENDING")
                .navPrice(navPrice)
                .estimatedUnits(estimatedUnits)
                .navDate(nDate)
                .build();
    }

    @Override
    public List<Transaction> getTransactionHistory(UUID customerId) {
        log.info("Fetching transaction history for customer={} ", customerId);
        return transactionRepository.findByIdCustomer(customerId);
    }

    @Override
    public List<TransactionHistoryResponse> getTransactionHistoryView(UUID customerId) {
        log.info("Fetching transaction history view for customer={} ", customerId);
        List<Transaction> txs = transactionRepository.findByIdCustomer(customerId);
        if (txs.isEmpty()) return List.of();

        // Batch load product names to avoid N+1
        List<UUID> productIds = txs.stream().map(Transaction::getIdProduct).distinct().collect(Collectors.toList());
        Map<UUID, String> productNameById = productsRepository.findAllById(productIds).stream()
                .collect(Collectors.toMap(MstProducts::getProductId, MstProducts::getProductName));

        return txs.stream()
                .map(tx -> TransactionHistoryResponse.builder()
                        .transactionId(tx.getTransactionId())
                        .idCustomer(tx.getIdCustomer())
                        .productName(productNameById.get(tx.getIdProduct()))
                        .idGoal(tx.getIdGoal())
                        .type(tx.getType())
                        .amount(tx.getAmount())
                        .status(tx.getStatus())
                        .navDate(tx.getNavDate())
                        .settledUnits(tx.getSettledUnits())
                        .createdAt(tx.getCreatedAt())
                        .build())
                .collect(Collectors.toList());
    }
}
