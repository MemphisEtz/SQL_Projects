# Bank Database
Memphis Etzler | Database Fundamentals

This MariaDB project tracks customers, the branches where they hold accounts, and deposits and withdrawals on those accounts. A customer can hold several accounts. Each new account starts at $0.00. Posting a transaction updates the account balance through a trigger.

## Setup in phpMyAdmin

1. Start MariaDB and open phpMyAdmin. The project export, `bank_db (5).sql`, was generated from MariaDB 10.4.32.
2. Create an empty database named `bank_db` and select it. If you already have a working copy, choose a new name such as `bank_db_review` for the import. The dump expects an empty schema.
3. Open **Import**, choose `bank_db (5).sql`, select SQL as the format, and click **Go**. The dump creates the tables, sample records, keys, procedures, and trigger. The procedure definitions name `root`@`localhost` as their definer. If a hosted server rejects that account, use a copy of the dump with the explicit definer clauses removed and import with an account authorized to create routines and triggers.
4. In the selected database's **SQL** tab, run the following checks. Expect four tables, four procedures, and the trigger `update_balance_after_transaction`.

```sql
SHOW TABLES;
SHOW PROCEDURE STATUS WHERE Db = DATABASE();
SHOW TRIGGERS;
```

## Entity relationship diagram

```mermaid
erDiagram
    CUSTOMERS ||--o{ ACCOUNTS : owns
    BRANCHES ||--o{ ACCOUNTS : serves
    ACCOUNTS ||--o{ TRANSACTIONS : records
```

Each account belongs to exactly one customer and one branch. Each transaction belongs to exactly one account. A customer, branch, or account can exist before it has any related child records.

| Table | Primary key | Foreign keys | Other fields |
|---|---|---|---|
| customers | customer_id | None | name, email, zipcode |
| branches | branch_id | None | branch_name, city, routing_number (unique) |
| accounts | account_id | customer_id, branch_id | balance |
| transactions | transaction_id | account_id | transaction_type, amount |

All primary keys are auto-incrementing integers. Storing customer details and branch details once avoids repeating them for every account. Transactions reference the account, which already identifies the customer and branch. The foreign-key columns are indexed for these lookups. ZIP codes use five-character storage to preserve leading zeros. Balances and transaction amounts use DECIMAL(12,2) for dollars and cents.

## Adding a customer, account, and transaction

| Procedure | Inputs in order | Result |
|---|---|---|
| AddCustomer | c_name, c_email, c_zipcode | Trims the inputs, checks for a name, a nonblank email, and a five-digit ZIP code, and returns new_customer_id. |
| AddAccount | c_customer_id, c_branch_id | Checks that the customer and branch exist, opens a zero-balance account, and returns new_account_id. |
| AddTransaction | c_account_id, c_transaction_type, c_amount | Checks the account, the type (Deposit or Withdrawal), and a positive amount. Returns new_transaction_id on success. |

Run this example in one database session. Branch 1 exists in the supplied data. The expected final balance is $74.50. The rollback removes the example records.

```sql
START TRANSACTION;
CALL AddCustomer('Jordan Lee', 'jordan.lee@example.com', '02108');
SET @customer_id = LAST_INSERT_ID();

CALL AddAccount(@customer_id, 1);
SET @account_id = LAST_INSERT_ID();

CALL AddTransaction(@account_id, 'Deposit', 100.00);
CALL AddTransaction(@account_id, 'Withdrawal', 25.50);

SELECT account_id, balance FROM accounts WHERE account_id = @account_id;
ROLLBACK;
```

## How balances stay in sync

AddTransaction inserts one transaction. The AFTER INSERT trigger adds a deposit or subtracts a withdrawal from the matching account. For withdrawals, the update requires the current balance to cover the amount. An exact-balance withdrawal leaves $0.00. An overdraft raises the error “Insufficient funds for withdrawal.”

The dump loads its saved balances and transaction history before creating the trigger. Replaying the imported history against those balances would apply transactions again. The trigger covers inserts only. Editing or deleting a posted transaction can therefore leave the balance inconsistent.

## Testing and validation

After importing, run this call on its own in the selected database. The procedure creates a test customer and account at an existing branch, checks balances and transaction counts, rolls back its test records, and returns six labeled PASS or FAIL rows.

```sql
CALL TestBankTransactionRules();
```

| Test | Action | Expected business behavior |
|---|---|---|
| 1 | Deposit $50.50 into a new account | Balance is $50.50 with one transaction. |
| 2 | Withdraw $0.50 | Balance is $50.00 with two transactions. |
| 3 | Try to withdraw $50.01 | Withdrawal is rejected. Balance stays $50.00 with two transactions. |
| 4 | Withdraw exactly $50.00 | Balance reaches $0.00 with three transactions. |
| 5 | Directly insert a withdrawal of −$10.00 | The database should reject it and preserve the balance and row count. |
| 6 | Directly insert the type “Depsoit” | The database should reject it and preserve the balance and row count. |

**Export limitation.** Tests 5 and 6 write directly to the table. AddTransaction rejects both inputs, but the supplied export contains no table-level CHECK for positive amounts or permitted types. With the exported definitions, a negative withdrawal can increase the balance, and a misspelled type can create a history row without changing the balance. These two tests are expected to fail on a fresh import. To compare a live database with the submitted dump, run `SHOW CREATE TABLE transactions;` in each and inspect the constraints. The test results above describe intended behavior. Record actual results from the imported database when submitting test evidence.
