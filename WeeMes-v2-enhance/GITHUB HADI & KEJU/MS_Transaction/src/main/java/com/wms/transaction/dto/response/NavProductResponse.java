package com.wms.transaction.dto.response;

import lombok.*;
import java.time.LocalDate;
import java.math.BigDecimal;
import java.util.UUID;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class NavProductResponse {
    private UUID productId;
    private String productName;
    private BigDecimal oldPrice;
    private BigDecimal newPrice;
    private LocalDate date;
}
