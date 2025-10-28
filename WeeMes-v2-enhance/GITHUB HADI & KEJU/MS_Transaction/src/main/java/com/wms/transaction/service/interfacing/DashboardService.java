package com.wms.transaction.service.interfacing;

import com.wms.transaction.dto.response.DashboardSummaryResponse;
import com.wms.transaction.dto.response.DashboardTrendResponse;

import java.util.UUID;

public interface DashboardService {
    DashboardSummaryResponse getSummary(UUID customerId);
    DashboardTrendResponse getTrend(UUID customerId, int days);
}
