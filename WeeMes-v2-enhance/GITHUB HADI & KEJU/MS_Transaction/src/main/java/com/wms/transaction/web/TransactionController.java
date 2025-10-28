package com.wms.transaction.web;

import com.wms.transaction.dto.request.NavRequest;
import com.wms.transaction.dto.request.TransactionRequest;
import com.wms.transaction.dto.response.NavResponse;
import com.wms.transaction.dto.response.TransactionResponse;
import com.wms.transaction.dto.response.TransactionHistoryResponse;
import com.wms.transaction.service.interfacing.NavUpdateService;
import com.wms.transaction.service.interfacing.TransactionService;
import com.wms.transaction.utility.ApiResponseUtil;
import com.wms.transaction.utility.ResponseWrapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.ResponseEntity;
import org.springframework.context.MessageSource;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import java.util.Locale;

@RestController
@RequestMapping("v1/transaction")
@RequiredArgsConstructor
@Slf4j
public class TransactionController {

    private final NavUpdateService navUpdateService;
    private final TransactionService transactionService;
    private final MessageSource messageSource;

    @PostMapping("/nav/update")
    public ResponseEntity<ResponseWrapper<NavResponse>> updateNav(
        @RequestBody(required = false) 
        NavRequest request,
        Locale locale) {
        LocalDate date = (request != null && request.getDate() != null)
                ? request.getDate()
                : LocalDate.now();
        NavResponse data = navUpdateService.updateNavForDate(date);
        return ResponseEntity.ok(
                ApiResponseUtil.success(
                        data,
                        "NAV_UPDATE_SUCCESS",
                        messageSource.getMessage("NAV_UPDATE_SUCCESS", null, locale)
                )
        );
    }

    @GetMapping("/nav/status")
    public ResponseEntity<ResponseWrapper<String>> checkStatus(Locale locale) {
        String data = "NAV Service Running normally";
        return ResponseEntity.ok(
                ApiResponseUtil.success(
                        data,
                        "NAV_STATUS_OK",
                        messageSource.getMessage("NAV_STATUS_OK", null, locale)
                )
        );
    }

    @PostMapping("/buy")
    public ResponseEntity<ResponseWrapper<TransactionResponse>> buy(
        @RequestBody TransactionRequest request,
        Locale locale) {
        TransactionResponse data = transactionService.createBuyTransaction(request);
        return ResponseEntity.ok(
                ApiResponseUtil.success(
                        data,
                        "TRANSACTION_BUY_SUCCESS",
                        messageSource.getMessage("TRANSACTION_BUY_SUCCESS", null, locale)
                )
        );
    }

    @GetMapping("/history/{customerId}")
    public ResponseEntity<ResponseWrapper<List<TransactionHistoryResponse>>> history(
            @PathVariable("customerId") UUID customerId,
            Locale locale) {
        List<TransactionHistoryResponse> data = transactionService.getTransactionHistoryView(customerId);
        return ResponseEntity.ok(
                ApiResponseUtil.success(
                        data,
                        "TRANSACTION_HISTORY_SUCCESS",
                        messageSource.getMessage("TRANSACTION_HISTORY_SUCCESS", new Object[]{customerId, data.size()}, locale)
                )
        );
    }
}