package com.wms.transaction.dto;

import lombok.*;
import java.time.LocalDate;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class NavUpdatedEvent {
    private String productName;
    private Double oldPrice;
    private Double newPrice;
    private LocalDate date;
}
