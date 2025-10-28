package com.wms.gateway.dto.entity;

import com.wms.gateway.utility.ColumnNameEntityUtility;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.UUID;

@Entity
@AllArgsConstructor
@NoArgsConstructor
@Getter
@Setter
@Table(name = "mst_customer")
public class UserEntityDTO {

    @Id
    @Column(name = ColumnNameEntityUtility.COLUMN_CUSTOMER_ID, nullable = false, updatable = false)
    private UUID userEntityDTOId;

    @Column(name = ColumnNameEntityUtility.COLUMN_CUSTOMER_NAME, nullable = false)
    private String userEntityDTOName;

    @Column(name = ColumnNameEntityUtility.COLUMN_CUSTOMER_EMAIL, nullable = false)
    private String userEntityDTOEmail;

    @Column(name = ColumnNameEntityUtility.COLUMN_CUSTOMER_PASSWORD, nullable = false)
    private String userEntityDTOPassword;

    @Column(name = ColumnNameEntityUtility.COLUMN_CUSTOMER_NIK, nullable = false)
    private String userEntityDTONationalIdentityNumber;

    @Column(name = ColumnNameEntityUtility.COLUMN_CUSTOMER_ADDRESS, nullable = false)
    private String userEntityDTOAddress;

    @Column(name = ColumnNameEntityUtility.COLUMN_CUSTOMER_ID_RISK_PROFILE, nullable = false)
    private UUID userEntityDTORiskProfileId;

    @Column(name = ColumnNameEntityUtility.COLUMN_CUSTOMER_PLACE_OF_BIRTH, nullable = false)
    private String userEntityDTOPlaceOfBirth;

    @Column(name = ColumnNameEntityUtility.COLUMN_CUSTOMER_DATE_OF_BIRTH, nullable = false)
    private String userEntityDTODateOfBirth;
}
