package com.wms.transaction.repository;

import com.wms.transaction.entity.NavBalance;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface NavBalanceRepository extends JpaRepository<NavBalance, UUID> {
    boolean existsByNavDate(LocalDate navDate);
    boolean existsByIdProductAndNavDate(UUID idProduct, LocalDate navDate);
    Optional<NavBalance> findTopByIdProductOrderByNavDateDesc(UUID idProduct);
    List<NavBalance> findByNavDate(LocalDate navDate);
    Optional<NavBalance> findTopByIdProductAndNavDateLessThanEqualOrderByNavDateDesc(UUID idProduct, LocalDate navDate);
}
