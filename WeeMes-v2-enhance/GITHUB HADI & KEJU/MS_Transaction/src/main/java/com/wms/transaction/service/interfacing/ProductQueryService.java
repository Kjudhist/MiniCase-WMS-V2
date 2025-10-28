package com.wms.transaction.service.interfacing;

import com.wms.transaction.entity.MstProducts;

import java.util.List;

public interface ProductQueryService {
    List<MstProducts> listByRisk(String riskProfile);
}
