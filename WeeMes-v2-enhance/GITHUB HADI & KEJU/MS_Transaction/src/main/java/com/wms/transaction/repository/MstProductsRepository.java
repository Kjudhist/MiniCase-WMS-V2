package com.wms.transaction.repository;

import com.wms.transaction.entity.MstProducts;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.UUID;
import java.util.List;

@Repository
public interface MstProductsRepository extends JpaRepository<MstProducts, UUID> {
    List<MstProducts> findByProductTypeIgnoreCase(String productType);
    List<MstProducts> findByProductTypeId(UUID productTypeId);
}
