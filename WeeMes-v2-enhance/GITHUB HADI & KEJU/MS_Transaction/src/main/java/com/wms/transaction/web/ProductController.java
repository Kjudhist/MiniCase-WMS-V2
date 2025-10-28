package com.wms.transaction.web;

import com.wms.transaction.entity.MstProducts;
import com.wms.transaction.service.interfacing.ProductQueryService;
import com.wms.transaction.utility.ApiResponseUtil;
import com.wms.transaction.utility.ResponseWrapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.context.MessageSource;

import java.util.List;
import java.util.Locale;

@RestController
@RequestMapping("v1/products")
@RequiredArgsConstructor
@Slf4j
public class ProductController {

    private final ProductQueryService productQueryService;
    private final MessageSource messageSource;

    @GetMapping("/show-product/{riskProfile}")
    public ResponseEntity<ResponseWrapper<List<MstProducts>>> showProduct(
            @PathVariable("riskProfile") String riskProfile,
            Locale locale) {
        List<MstProducts> data = productQueryService.listByRisk(riskProfile);
        return ResponseEntity.ok(
                ApiResponseUtil.success(
                        data,
                        "PRODUCT_LIST_SUCCESS",
                        messageSource.getMessage("PRODUCT_LIST_SUCCESS", new Object[]{data.size(), riskProfile}, locale)
                )
        );
    }
}