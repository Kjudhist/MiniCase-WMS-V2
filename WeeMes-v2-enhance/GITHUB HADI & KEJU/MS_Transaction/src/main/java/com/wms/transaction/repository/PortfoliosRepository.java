package com.wms.transaction.repository;

import com.wms.transaction.entity.Portfolios;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;
import java.util.Optional;

@Repository
public interface PortfoliosRepository extends JpaRepository<Portfolios, UUID> {
    List<Portfolios> findByIdCustomer(UUID idCustomer);
    Optional<Portfolios> findByIdCustomerAndIdGoalAndIdProduct(UUID idCustomer, UUID idGoal, UUID idProduct);
}
