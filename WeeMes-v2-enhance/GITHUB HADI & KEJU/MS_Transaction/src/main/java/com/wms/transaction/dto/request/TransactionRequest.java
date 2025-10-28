package com.wms.transaction.dto.request;

import lombok.*;
import java.math.BigDecimal;
import java.util.UUID;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class TransactionRequest {
    private UUID customerId;
    private UUID productId;
    private UUID goalId;
    private BigDecimal amount;
}