package com.wms.transaction.dto.response;

import lombok.*;
import java.time.LocalDateTime;
import java.util.List;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class NavResponse {
    private String message;
    private LocalDateTime timestamp;
    private List<NavProductResponse> updatedProducts;
}
