# Credit Card Transaction Processor Assignment

## Overview

This application implements a webhook endpoint for processing credit card transactions and a basic system for managing accounts, cards, and generating statements.

## Key Decisions

### 1. Data Model
*   **Account**: Represents the credit account. Holds `credit_limit_cents` and `current_balance_cents`.
    *   *Reasoning*: Central entity for managing credit risk.
*   **Card**: Linked to an Account. Represents the physical/virtual card.
    *   *Reasoning*: Allows multiple cards per account.
*   **Transaction**: Records individual approved/declined charges.
    *   *Reasoning*: Immutable ledger of activity.
*   **Statement**: Snapshot of balance for a billing cycle.
    *   *Reasoning*: Required for billing and history tracking.

### 2. Balance Tracking Strategy
*   **Real-time Balance**: `current_balance_cents` is updated atomically on every approved transaction.
    *   *Reasoning*: Critical for preventing over-limit spending.
*   **Statement Generation**: A `StatementGenerator` service calculates the balance for a specific date range (billing cycle) by summing transactions.
    *   *Reasoning*: Provides a reproducible historical record.

### 3. Concurrency & Integrity
*   **Database Locking**: `Account.lock!` is used within a transaction during processing.
    *   *Reasoning*: Prevents race conditions (double spending) where two parallel requests could approve a transaction that exceeds the limit.
*   **Idempotency**: Checked `Transaction` existence by `external_id` before processing.
    *   *Reasoning*: Webhooks can be retried; we must not double-charge.

### 4. Assumptions
*   **Currency**: Simplified to USD for now. Multi-currency would require FX rate tables.
*   **Payments**: The prompt focused on transactions. A full system would need a `Payment` model and logic to reduce the balance.
*   **Merchant Data**: Stored as JSON or structured fields. Used primarily for record-keeping in this scope.

## How to Run

Please refer to the [Getting Started](./README.md#getting-started) section in the main `README.md` for detailed setup and running instructions.

## Future Improvements
*   **Ledger System**: Move to a double-entry ledger (Debits/Credits) for immutable financial tracking instead of a mutable `current_balance`.
*   **Fraud Detection**: Integrate rules engine.
*   **Payments**: API for receiving payments.

