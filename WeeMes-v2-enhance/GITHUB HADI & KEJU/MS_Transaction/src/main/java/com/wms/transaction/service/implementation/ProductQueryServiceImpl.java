package com.wms.transaction.service.implementation;

import com.wms.transaction.entity.MstProducts;
import com.wms.transaction.repository.MstProductsRepository;
import com.wms.transaction.service.interfacing.ProductQueryService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class ProductQueryServiceImpl implements ProductQueryService {

    private final MstProductsRepository productsRepository;

    @Override
    public List<MstProducts> listByRisk(String riskProfile) {
        if (riskProfile == null) return List.of();
        String r = riskProfile.trim().toUpperCase();

        if (r.equals("CONSERVATIVE") || r.equals("LOW")) {
            return productsRepository.findByProductTypeIgnoreCase("Reksa Dana Pasar Uang");
        } else if (r.equals("MODERATE") || r.equals("MEDIUM")) {
            return productsRepository.findByProductTypeIgnoreCase("Reksa Dana Campuran");
        } else if (r.equals("AGGRESSIVE") || r.equals("HIGH")) {
            return productsRepository.findByProductTypeIgnoreCase("Reksa Dana Saham");
        }
        return List.of();
    }
}
