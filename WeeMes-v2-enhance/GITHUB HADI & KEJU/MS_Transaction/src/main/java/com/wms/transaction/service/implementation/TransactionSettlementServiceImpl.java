package com.wms.transaction.service.implementation;

import com.wms.transaction.entity.NavBalance;
import com.wms.transaction.entity.Transaction;
import com.wms.transaction.kafka.AuditEventProducer;
import com.wms.transaction.repository.MstProductsRepository;
import com.wms.transaction.repository.NavBalanceRepository;
import com.wms.transaction.repository.TransactionRepository;
import com.wms.transaction.repository.PortfoliosRepository;
import com.wms.transaction.entity.Portfolios;
import com.wms.transaction.service.interfacing.TransactionSettlementService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.scheduling.annotation.Scheduled;

import jakarta.transaction.Transactional;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.*;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Service
@RequiredArgsConstructor
@Slf4j
public class TransactionSettlementServiceImpl implements TransactionSettlementService {

    private final TransactionRepository transactionRepository;
    private final NavBalanceRepository navBalanceRepository;
    private final MstProductsRepository productsRepository;
    private final PortfoliosRepository portfoliosRepository;
    private final AuditEventProducer auditEventProducer;

    private static final ZoneId ZONE = ZoneId.of("Asia/Jakarta");
    private static final String STATUS_PENDING = "PENDING";
    private static final String STATUS_SETTLED = "SETTLED";
    private static final String TYPE_BUY = "BUY";
    private static final int UNIT_SCALE = 6;     // numeric(18,6)
    private static final int DIV_SCALE = 9;      // intermediate division precision
    private static final RoundingMode RM = RoundingMode.HALF_UP;

    @Override
    @Transactional
    public String settleTransactions(LocalDate date) {
        // Only run after 17:00 WIB
        if (LocalTime.now(ZONE).isBefore(LocalTime.of(17, 0))) {
            return "Market still open — settlement postponed.";
        }

        List<Transaction> pendings = transactionRepository.findByStatusAndNavDate(STATUS_PENDING, date);
        if (pendings.isEmpty()) {
            log.info("No PENDING transactions to settle for {}", date);
            return "No pending transactions.";
        }

        int settled = 0;
        for (Transaction tx : pendings) {
            try {
                BigDecimal navPrice = resolveNavPrice(tx.getIdProduct(), date);
                if (navPrice == null) {
                    auditEventProducer.sendAuditEvent(
                            "TRANSACTION_SETTLED",
                            tx.getIdCustomer() != null ? tx.getIdCustomer().toString() : null,
                            null,
                            "FAILED",
                            String.format("No NAV available for product %s on %s", tx.getIdProduct(), date)
                    );
                    continue;
                }

                BigDecimal units = tx.getAmount().divide(navPrice, DIV_SCALE, RM)
                        .setScale(UNIT_SCALE, RM); // match numeric(18,6)
                tx.setSettledUnits(units);
                tx.setStatus(STATUS_SETTLED);

                transactionRepository.save(tx);
                // Minimal inline portfolio update using repository finder
                if (TYPE_BUY.equalsIgnoreCase(tx.getType())
                        && tx.getIdCustomer() != null && tx.getIdGoal() != null && tx.getIdProduct() != null) {
                    try {
                        Optional<Portfolios> existing = portfoliosRepository
                                .findByIdCustomerAndIdGoalAndIdProduct(tx.getIdCustomer(), tx.getIdGoal(), tx.getIdProduct());
                        if (existing.isPresent()) {
                            Portfolios p = existing.get();
                            BigDecimal cur = p.getCurrentUnit() == null ? BigDecimal.ZERO : p.getCurrentUnit();
                            p.setCurrentUnit(cur.add(units).setScale(UNIT_SCALE, RM));
                            portfoliosRepository.save(p);
                        } else {
                            Portfolios p = Portfolios.builder()
                                    .idCustomer(tx.getIdCustomer())
                                    .idGoal(tx.getIdGoal())
                                    .idProduct(tx.getIdProduct())
                                    .currentUnit(units)
                                    .build();
                            portfoliosRepository.save(p);
                        }
                    } catch (Exception e) {
                        log.warn("Inline portfolio update failed for tx {}: {}", tx.getTransactionId(), e.getMessage());
                    }
                }
                settled++;

                auditEventProducer.sendAuditEvent(
                        "TRANSACTION_SETTLED",
                        tx.getIdCustomer() != null ? tx.getIdCustomer().toString() : null,
                        null,
                        "SUCCESS",
                        String.format("Settled tx=%s units=%s nav=%s date=%s", tx.getTransactionId(), units.toPlainString(), navPrice.toPlainString(), date)
                );
            } catch (Exception ex) {
                log.warn("Failed to settle tx {}: {}", tx.getTransactionId(), ex.getMessage());
                auditEventProducer.sendAuditEvent(
                        "TRANSACTION_SETTLED",
                        tx.getIdCustomer() != null ? tx.getIdCustomer().toString() : null,
                        null,
                        "FAILED",
                        String.format("Settlement failed for tx=%s: %s", tx.getTransactionId(), ex.getMessage())
                );
            }
        }
        return "Settled " + settled + " transactions.";
    }

    // Scheduler settlement at 17:30 WIB using the latest NAV (normally refreshed around 17:00)
    @Scheduled(cron = "0 30 17 * * *", zone = "Asia/Jakarta")
    public void scheduledSettlement1730() {
        LocalDate today = LocalDate.now(ZONE);
        log.info("🕠 17:30 — Running scheduled settlement for {}", today);
        String result = settleTransactions(today);
        log.info("Settlement summary: {}", result);
    }

    private BigDecimal resolveNavPrice(UUID productId, LocalDate date) {
        Optional<NavBalance> nav = navBalanceRepository.findTopByIdProductAndNavDateLessThanEqualOrderByNavDateDesc(productId, date);
        if (nav.isPresent()) {
            return nav.get().getNavPrice();
        }
        // fallback to latest price on product
        return productsRepository.findById(productId)
                .map(p -> p.getNavPrice())
                .orElse(null);
    }
}
