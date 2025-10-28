package com.wms.transaction.entity;

import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.util.UUID;
import java.math.BigDecimal;
import org.hibernate.annotations.CreationTimestamp;

@Entity
@Table(name = EntityNames.NavBalance.TABLE_NAME, uniqueConstraints = {
        @UniqueConstraint(columnNames = {EntityNames.NavBalance.ID_PRODUCT, EntityNames.NavBalance.NAV_DATE})
})
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class NavBalance {

    @Id
    @GeneratedValue
    @Column(name = EntityNames.NavBalance.NAV_ID)
    private UUID navId;

    @Column(name = EntityNames.NavBalance.ID_PRODUCT, nullable = false)
    private UUID idProduct;

    @Column(name = EntityNames.NavBalance.NAV_PRICE, nullable = false, precision = 18, scale = 2)
    private BigDecimal navPrice;

    @Column(name = EntityNames.NavBalance.NAV_DATE, nullable = false)
    private LocalDate navDate;

    @CreationTimestamp
    @Column(name = EntityNames.NavBalance.CREATED_AT)
    private OffsetDateTime createdAt;
}
