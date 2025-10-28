package com.wms.transaction.entity;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.time.LocalDate;
import java.util.UUID;

@Entity
@Table(name = EntityNames.Transaction.TABLE_NAME)
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Transaction {
    @Id
    @GeneratedValue(strategy = GenerationType.AUTO)
    @Column(name = EntityNames.Transaction.TRANSACTION_ID, nullable = false, updatable = false)
    private UUID transactionId;

    @Column(name = EntityNames.Transaction.ID_CUSTOMER, nullable = false)
    private UUID idCustomer;

    @Column(name = EntityNames.Transaction.ID_PRODUCT, nullable = false)
    private UUID idProduct;

    @Column(name = EntityNames.Transaction.ID_GOAL)
    private UUID idGoal;

    @Column(name = EntityNames.Transaction.TYPE, nullable = false, length = 20)
    private String type;

    @Column(name = EntityNames.Transaction.AMOUNT, nullable = false, precision = 18, scale = 2)
    private BigDecimal amount;

    @Column(name = EntityNames.Transaction.STATUS, length = 20)
    private String status;

    @Column(name = EntityNames.Transaction.NAV_DATE)
    private LocalDate navDate;

    @Column(name = EntityNames.Transaction.SETTLED_UNITS, precision = 18, scale = 9)
    private BigDecimal settledUnits;

    @CreationTimestamp
    @Column(name = EntityNames.Transaction.CREATED_AT, columnDefinition = "TIMESTAMPTZ")
    private OffsetDateTime createdAt;
}
