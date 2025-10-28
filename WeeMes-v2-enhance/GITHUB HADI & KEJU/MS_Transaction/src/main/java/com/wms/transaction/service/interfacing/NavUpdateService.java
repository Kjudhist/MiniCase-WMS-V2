package com.wms.transaction.service.interfacing;

import com.wms.transaction.dto.response.NavResponse;
import java.time.LocalDate;

public interface NavUpdateService {
    NavResponse updateNavForDate(LocalDate date);
    boolean isNavUpdated(LocalDate date);
}
