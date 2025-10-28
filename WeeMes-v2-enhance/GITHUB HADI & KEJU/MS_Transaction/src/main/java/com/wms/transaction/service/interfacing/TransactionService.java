package com.wms.transaction.service.interfacing;

import com.wms.transaction.dto.request.TransactionRequest;
import com.wms.transaction.dto.response.TransactionResponse;
import com.wms.transaction.entity.Transaction;
import com.wms.transaction.dto.response.TransactionHistoryResponse;
import java.util.List;
import java.util.UUID;

/**
 * Handles user transaction operations such as creating a buy order.
 */
public interface TransactionService {
    TransactionResponse createBuyTransaction(TransactionRequest request);
    List<Transaction> getTransactionHistory(UUID customerId);
    List<TransactionHistoryResponse> getTransactionHistoryView(UUID customerId);
}