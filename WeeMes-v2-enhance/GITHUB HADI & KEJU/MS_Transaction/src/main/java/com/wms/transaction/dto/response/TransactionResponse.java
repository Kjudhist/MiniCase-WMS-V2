package com.wms.transaction.dto.response;

import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDate;

/**
 * JSON response for any transaction action.
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class TransactionResponse {
    private String message;
    private String status;
    private BigDecimal navPrice;
    private BigDecimal estimatedUnits;
    private LocalDate navDate;
}
