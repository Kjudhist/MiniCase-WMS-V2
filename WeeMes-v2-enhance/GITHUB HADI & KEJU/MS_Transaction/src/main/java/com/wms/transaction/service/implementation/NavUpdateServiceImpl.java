package com.wms.transaction.service.implementation;

import com.wms.transaction.dto.response.NavProductResponse;
import com.wms.transaction.dto.response.NavResponse;
import com.wms.transaction.entity.MstProducts;
import com.wms.transaction.entity.NavBalance;
import com.wms.transaction.kafka.AuditEventProducer;
import com.wms.transaction.repository.MstProductsRepository;
import com.wms.transaction.repository.NavBalanceRepository;
import com.wms.transaction.service.interfacing.NavUpdateService;
import com.wms.transaction.service.interfacing.TransactionSettlementService;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

import java.time.*;
import java.util.*;
import java.math.BigDecimal;
import java.math.RoundingMode;
import io.micrometer.core.annotation.Timed;

@Slf4j
@Service
@RequiredArgsConstructor
public class NavUpdateServiceImpl implements NavUpdateService {

    private final MstProductsRepository productsRepo;
    private final NavBalanceRepository navBalanceRepo;
    private final AuditEventProducer auditEventProducer; 
    private final TransactionSettlementService settlementService;
    private static final ZoneId ZONE = ZoneId.of("Asia/Jakarta");

    @Override
    public boolean isNavUpdated(LocalDate date) {
        return navBalanceRepo.existsByNavDate(date);
    }

    @Override
    @Transactional
    @Timed(value = "nav.update", description = "NAV update duration and count")
    public NavResponse updateNavForDate(LocalDate date) {
        List<MstProducts> products = productsRepo.findAll();
        List<NavProductResponse> updated = new ArrayList<>();

        if (products.isEmpty()) {
            log.warn("No products found for NAV update at {}", date);
            auditEventProducer.sendAuditEvent(
                    "NAV_UPDATE",
                    null,
                    null,
                    "FAILURE",
                    "No products found for NAV update on " + date
            );
            return NavResponse.builder()
                    .message("No products found.")
                    .timestamp(LocalDateTime.now())
                    .updatedProducts(List.of())
                    .build();
        }

        for (MstProducts p : products) {
            if (navBalanceRepo.existsByIdProductAndNavDate(p.getProductId(), date)) {
                log.info("⏭️ {} already has NAV for {}. Skipping.", p.getProductName(), date);
                continue;
            }

            BigDecimal oldPrice = p.getNavPrice();
            double driftDouble = (Math.random() - 0.5) * 0.10; // ±5%
            BigDecimal factor = BigDecimal.ONE.add(BigDecimal.valueOf(driftDouble));
            BigDecimal candidate = oldPrice.multiply(factor);
            BigDecimal newPrice = candidate.max(BigDecimal.ONE).setScale(2, RoundingMode.HALF_UP);

            NavBalance nb = NavBalance.builder()
                    .idProduct(p.getProductId())
                    .navPrice(newPrice)
                    .navDate(date)
                    .build();

            try {
                navBalanceRepo.save(nb);
            } catch (Exception e) {
                log.warn("Duplicate NAV entry for {} {}. {}", p.getProductName(), date, e.getMessage());
                continue;
            }

            // Update harga produk utama
            p.setNavPrice(newPrice);
            p.setUpdatedAt(OffsetDateTime.now(ZONE));
            productsRepo.save(p);

            // Tambahkan ke response
            updated.add(NavProductResponse.builder()
                    .productId(p.getProductId())
                    .productName(p.getProductName())
                    .oldPrice(oldPrice.setScale(2, RoundingMode.HALF_UP))
                    .newPrice(newPrice)
                    .date(date)
                    .build());

            // Kirim audit event ke Kafka
            String description = String.format(
                    "NAV updated for product '%s' on %s: oldPrice=%s → newPrice=%s",
                    p.getProductName(), date,
                    oldPrice.setScale(2, RoundingMode.HALF_UP).toPlainString(),
                    newPrice.toPlainString()
            );
            auditEventProducer.sendAuditEvent(
                    "NAV_UPDATE",
                    null, // customerId (not applicable)
                    null, // email (not applicable)
                    "SUCCESS",
                    description
            );

            log.info("[{}] NAV updated: {} → {}", p.getProductName(),
                    oldPrice.setScale(2, RoundingMode.HALF_UP).toPlainString(),
                    newPrice.toPlainString());
        }

        String settlementSummary = settlementService.settleTransactions(date);
        String msg = "NAV updated successfully for " + updated.size() + " products. " + settlementSummary;
        return NavResponse.builder()
                .message(msg)
                .timestamp(LocalDateTime.now())
                .updatedProducts(updated)
                .build();
    }

    // Scheduler utama jam 17:00 WIB
    @Scheduled(cron = "0 0 17 * * *", zone = "Asia/Jakarta")
    public void scheduledNavUpdate() {
        LocalDate today = LocalDate.now(ZONE);
        log.info("17:00 — Running scheduled NAV update for {}", today);
        updateNavForDate(today);
    }
}
