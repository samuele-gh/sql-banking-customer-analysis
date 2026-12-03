# Banking Customer Analysis — SQL

Customer-level data preparation using MySQL, combining customer, account, and transaction records into a single analytical table.

## Tools

- MySQL and MySQL Workbench
- SQL: `LEFT JOIN`, `CASE WHEN`, `SUM`, `COUNT(DISTINCT)`, `GROUP BY`, `ROUND`, and `TIMESTAMPDIFF`

## Project Overview

This project uses a **synthetic banking dataset** containing **200 customers**, **240 bank accounts**, and **14,685 transactions**. The objective is to transform data from five related source tables into a customer-level dataset suitable for further analysis.

The resulting table, `banca.dati_clienti`, contains one row per customer and features describing account ownership and transaction activity. It could support future analytical work.

## Source Data

| Source table | Description |
| --- | --- |
| `cliente` | Customer identifiers and dates of birth |
| `conto` | Bank accounts and their owners |
| `tipo_conto` | Account type descriptions |
| `transazioni` | Transaction dates, amounts, and account references |
| `tipo_transazione` | Transaction categories and their direction (`+` or `-`) |

The original database uses Italian table and field names, which are preserved in the source files. Comments and output-column aliases in the analysis script are in English.

## Analysis & Features

The SQL script produces:

- Customer age and total number of accounts
- Account counts by type: **BASE, BUSINESS, PRIVATE, FAMILY**
- Incoming and outgoing transaction counts and amounts per customer
- Incoming and outgoing transaction counts and amounts by account type

### Implementation Details

- `LEFT JOIN` retains customers even if they have no linked accounts or transactions.
- `COUNT(DISTINCT ...)` prevents accounts from being counted multiple times after joining transactions.
- Transaction direction is determined from `tipo_transazione.segno`, rather than hard-coded transaction type IDs.
- Monetary aggregates are rounded to two decimal places. Outgoing amounts retain the negative signs present in the source data.

## Data Validation

The script includes checks that compare:

- Source customer count with the output row count
- Output row count with the number of distinct customers
- Source account count with the sum of customer account counts
- Source transaction count with the sum of incoming and outgoing transaction counts
- Transactions with an unknown or invalid transaction-direction sign

## Files & How to Run

| File | Purpose |
| --- | --- |
| [`banking_database.sql`](banking_database.sql) | Creates the original `banca` schema and inserts the synthetic source data |
| [`banking_customer_analysis.sql`](banking_customer_analysis.sql) | Builds the customer-level table and runs validation queries |

1. Open MySQL Workbench and connect to a MySQL server.
2. On a **fresh database setup**, execute `banking_database.sql` to create and populate the `banca` schema. Skip this step if the original schema is already installed.
3. Execute `banking_customer_analysis.sql` to create `banca.dati_clienti` and run the checks.
4. Explore the resulting dataset:

```sql
SELECT *
FROM banca.dati_clienti
LIMIT 10;
```

**Note:** The analysis script drops and recreates only the derived `banca.dati_clienti` table when rerun.

## Limitations

- The dataset is synthetic and intended for educational use; results do not describe real banking customers.
- Age is calculated using `CURRENT_DATE()`, so it changes depending on when the query runs.
- The project focuses on SQL data preparation and validation, not predictive modeling or a deployed analytics application.
