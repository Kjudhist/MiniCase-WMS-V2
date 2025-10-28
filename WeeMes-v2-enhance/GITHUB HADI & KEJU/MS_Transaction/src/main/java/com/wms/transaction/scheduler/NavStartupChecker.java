package com.wms.transaction.scheduler;

import com.wms.transaction.service.interfacing.NavUpdateService;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.beans.factory.annotation.Value;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

import java.time.*;

@Slf4j
@Component
@RequiredArgsConstructor
public class NavStartupChecker implements ApplicationRunner {

    private final NavUpdateService navUpdateService;
    private static final ZoneId ZONE = ZoneId.of("Asia/Jakarta");
    @Value("${nav.startup.enabled:true}")
    private boolean startupEnabled;
    @Value("${nav.startup.cutoff:17:00}")
    private String cutoffStr;

    @Override
    public void run(ApplicationArguments args) {
        if (!startupEnabled) {
            log.info("NAV startup check disabled via configuration.");
            return;
        }
        LocalDate today = LocalDate.now(ZONE);
        LocalDate yesterday = today.minusDays(1);
        LocalTime now = LocalTime.now(ZONE);
        LocalTime cutoff = LocalTime.parse(cutoffStr);

        log.info("App started at {} — running NAV data integrity check", now);

        // 1️⃣ Backfill yesterday NAV if missing
        if (!navUpdateService.isNavUpdated(yesterday)) {
            log.warn("Missing NAV for {} — backfilling...", yesterday);
            navUpdateService.updateNavForDate(yesterday);
        } else {
            log.info("NAV for {} already exists.", yesterday);
        }

        // 2️⃣ Update today's NAV if after 17:00 and missing
        if (now.isAfter(cutoff)) {
            if (!navUpdateService.isNavUpdated(today)) {
                log.warn("NAV for {} not found after 17:00 — generating...", today);
                navUpdateService.updateNavForDate(today);
            } else {
                log.info("NAV for {} already updated today.", today);
            }
        } else {
            log.info("Market open ({} < 17:00) — skipping today's NAV update.", now);
        }
    }
}
