package com.wms.transaction.dto.request;

import lombok.*;
import java.time.LocalDate;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class NavRequest {
    private LocalDate date; // optional — defaults to today
}
