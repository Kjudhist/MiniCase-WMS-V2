package com.wms.transaction.entity;

import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.util.UUID;
import java.math.BigDecimal;
import org.hibernate.annotations.CreationTimestamp;

@Entity
@Table(name = EntityNames.Portfolios.TABLE_NAME)
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Portfolios {

    @Id
    @GeneratedValue
    @Column(name = EntityNames.Portfolios.PORTFOLIO_ID)
    private UUID portfolioId;

    @Column(name = EntityNames.Portfolios.ID_PRODUCT, nullable = false)
    private UUID idProduct;

    @Column(name = EntityNames.Portfolios.ID_CUSTOMER, nullable = false)
    private UUID idCustomer;

    @Column(name = EntityNames.Portfolios.ID_GOAL, nullable = false)
    private UUID idGoal;

    @Column(name = EntityNames.Portfolios.CURRENT_UNIT, precision = 18, scale = 6)
    private BigDecimal currentUnit;

}
