package com.wms.transaction.service.interfacing;

import java.time.LocalDate;

public interface TransactionSettlementService {
    String settleTransactions(LocalDate date);
}
