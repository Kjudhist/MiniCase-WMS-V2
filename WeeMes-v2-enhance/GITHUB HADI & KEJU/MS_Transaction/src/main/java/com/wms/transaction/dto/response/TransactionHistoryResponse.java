package com.wms.transaction.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.util.UUID;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class TransactionHistoryResponse {
    private UUID transactionId;
    private UUID idCustomer;
    private String productName;
    private UUID idGoal;
    private String type;
    private BigDecimal amount;
    private String status;
    private LocalDate navDate;
    private BigDecimal settledUnits;
    private OffsetDateTime createdAt;
}
