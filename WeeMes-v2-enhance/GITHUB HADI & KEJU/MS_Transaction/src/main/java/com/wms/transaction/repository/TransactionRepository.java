package com.wms.transaction.repository;

import com.wms.transaction.entity.Transaction;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

/**
 * Repository interface for accessing transaction data.
 * <p>
 * Provides built-in CRUD operations from JpaRepository and
 * custom finder methods for transaction status and date filtering.
 */
@Repository
public interface TransactionRepository extends JpaRepository<Transaction, UUID> {

    /**
     * Finds transactions by status and NAV date.
     * <p>
     * Example: find all "PENDING" transactions for today's NAV.
     *
     * @param status  transaction status (e.g. "PENDING", "SETTLED")
     * @param navDate the NAV date of the transaction
     * @return list of matching transactions
     */
    List<Transaction> findByStatusAndNavDate(String status, LocalDate navDate);

    /**
     * Finds all transactions for a specific customer.
     *
     * @param idCustomer customer UUID
     * @return list of all transactions belonging to that customer
     */
    List<Transaction> findByIdCustomer(UUID idCustomer);
}
