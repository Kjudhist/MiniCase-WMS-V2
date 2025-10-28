package com.wms.transaction.entity;

import jakarta.persistence.*;
import lombok.*;
import java.time.OffsetDateTime;
import java.time.LocalTime;
import java.math.BigDecimal;
import java.util.UUID;
import org.hibernate.annotations.UpdateTimestamp;

@Entity
@Table(name = EntityNames.MstProducts.TABLE_NAME)
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class MstProducts {

    @Id
    @GeneratedValue
    @Column(name = EntityNames.MstProducts.PRODUCT_ID)
    private UUID productId;

    @Column(name = EntityNames.MstProducts.PRODUCT_NAME, nullable = false, length = 100)
    private String productName;

    @Column(name = EntityNames.MstProducts.PRODUCT_TYPE, nullable = false, length = 100)
    private String productType;

    @Column(name = EntityNames.MstProducts.NAV_PRICE, nullable = false, precision = 18, scale = 2)
    private BigDecimal navPrice;

    @Column(name = EntityNames.MstProducts.CUT_OFF_TIME)
    private LocalTime cutOffTime;

    @Column(name = EntityNames.MstProducts.PRODUCT_TYPE_ID)
    private UUID productTypeId;

    @UpdateTimestamp
    @Column(name = EntityNames.MstProducts.UPDATED_AT)
    private OffsetDateTime updatedAt;
}
