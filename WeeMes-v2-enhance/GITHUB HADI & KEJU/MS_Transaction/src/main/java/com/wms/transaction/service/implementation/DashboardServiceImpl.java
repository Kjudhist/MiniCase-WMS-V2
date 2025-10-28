package com.wms.transaction.service.implementation;

import com.wms.transaction.dto.response.DashboardSummaryResponse;
import com.wms.transaction.dto.response.DashboardTrendResponse;
import com.wms.transaction.entity.NavBalance;
import com.wms.transaction.entity.Portfolios;
import com.wms.transaction.repository.MstProductsRepository;
import com.wms.transaction.repository.NavBalanceRepository;
import com.wms.transaction.repository.PortfoliosRepository;
import com.wms.transaction.service.interfacing.DashboardService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class DashboardServiceImpl implements DashboardService {

    private final PortfoliosRepository portfoliosRepository;
    private final NavBalanceRepository navBalanceRepository;
    private final MstProductsRepository productsRepository;

    @Override
    public DashboardSummaryResponse getSummary(UUID customerId) {
        List<Portfolios> portfolios = portfoliosRepository.findByIdCustomer(customerId);
        if (portfolios.isEmpty()) {
            return DashboardSummaryResponse.builder()
                    .totalValue(BigDecimal.ZERO)
                    .breakdown(List.of())
                    .build();
        }

        List<DashboardSummaryResponse.ProductBreakdown> breakdown = new ArrayList<>();
        BigDecimal total = BigDecimal.ZERO;
        for (Portfolios p : portfolios) {
            BigDecimal units = nvl(p.getCurrentUnit());
            BigDecimal nav = resolveLatestNav(p.getIdProduct());
            BigDecimal value = units.multiply(nav).setScale(2, RoundingMode.HALF_UP);
            breakdown.add(DashboardSummaryResponse.ProductBreakdown.builder()
                    .productId(p.getIdProduct())
                    .units(units)
                    .nav(nav)
                    .value(value)
                    .build());
            total = total.add(value);
        }

        return DashboardSummaryResponse.builder()
                .totalValue(total)
                .breakdown(breakdown)
                .build();
    }

    @Override
    public DashboardTrendResponse getTrend(UUID customerId, int days) {
        int window = days <= 0 ? 30 : Math.min(days, 180);
        LocalDate today = LocalDate.now();
        LocalDate start = today.minusDays(window - 1);

        List<Portfolios> portfolios = portfoliosRepository.findByIdCustomer(customerId);
        if (portfolios.isEmpty()) {
            return DashboardTrendResponse.builder()
                    .points(buildEmptyPoints(start, today))
                    .build();
        }

        List<DashboardTrendResponse.Point> points = new ArrayList<>();
        for (LocalDate d = start; !d.isAfter(today); d = d.plusDays(1)) {
            BigDecimal dayValue = BigDecimal.ZERO;
            for (Portfolios p : portfolios) {
                BigDecimal units = nvl(p.getCurrentUnit());
                BigDecimal nav = resolveNavForDate(p.getIdProduct(), d);
                dayValue = dayValue.add(units.multiply(nav));
            }
            points.add(DashboardTrendResponse.Point.builder()
                    .date(d)
                    .value(dayValue.setScale(2, RoundingMode.HALF_UP))
                    .build());
        }

        return DashboardTrendResponse.builder().points(points).build();
    }

    private List<DashboardTrendResponse.Point> buildEmptyPoints(LocalDate start, LocalDate end) {
        List<DashboardTrendResponse.Point> pts = new ArrayList<>();
        for (LocalDate d = start; !d.isAfter(end); d = d.plusDays(1)) {
            pts.add(DashboardTrendResponse.Point.builder().date(d).value(BigDecimal.ZERO).build());
        }
        return pts;
    }

    private BigDecimal resolveLatestNav(UUID productId) {
        return navBalanceRepository.findTopByIdProductOrderByNavDateDesc(productId)
                .map(NavBalance::getNavPrice)
                .or(() -> productsRepository.findById(productId).map(com.wms.transaction.entity.MstProducts::getNavPrice))
                .orElse(BigDecimal.ZERO);
    }

    private BigDecimal resolveNavForDate(UUID productId, LocalDate date) {
        return navBalanceRepository
                .findTopByIdProductAndNavDateLessThanEqualOrderByNavDateDesc(productId, date)
                .map(NavBalance::getNavPrice)
                .or(() -> Optional.of(resolveLatestNav(productId)))
                .orElse(BigDecimal.ZERO);
    }

    private static BigDecimal nvl(BigDecimal v) { return v == null ? BigDecimal.ZERO : v; }
}
