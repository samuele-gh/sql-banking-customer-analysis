/*
BANKING CUSTOMER ANALYSIS
Building a customer-level feature table for data analysis.
*/

USE banca;

-- Remove the existing output table before rebuilding it.
DROP TABLE IF EXISTS banca.dati_clienti;

-- Create a customer-level analytical table.
CREATE TABLE banca.dati_clienti AS
SELECT
	cli.id_cliente AS customer_id,

    -- 1. CUSTOMER AGE
    -- Calculate the customer's age in years using their date of birth.
	TIMESTAMPDIFF(YEAR, cli.data_nascita, CURRENT_DATE()) AS age,

	-- 2-3. TRANSACTION COUNTS
	-- Classify transactions using the sign defined in the transaction type table.
	SUM(CASE WHEN tt.segno = '-' THEN 1 ELSE 0 END) as outgoing_transaction_count,  
	SUM(CASE WHEN tt.segno = '+' THEN 1 ELSE 0 END) as incoming_transaction_count,

	-- 4-5. TRANSACTION AMOUNTS
	ROUND(SUM(CASE WHEN tt.segno = '-' THEN trans.importo ELSE 0 END), 2) AS total_outgoing_amount,
	ROUND(SUM(CASE WHEN tt.segno = '+' THEN trans.importo ELSE 0 END), 2) AS total_incoming_amount,

	-- 6. TOTAL BANK ACCOUNTS
	-- DISTINCT prevents duplicate account counts caused by joins.
	COUNT(DISTINCT cont.id_conto) AS total_accounts,

	-- 7. ACCOUNTS BY TYPE
	COUNT(DISTINCT CASE WHEN cont.id_tipo_conto = 0 THEN cont.id_conto END) AS accounts_BASE,
	COUNT(DISTINCT CASE WHEN cont.id_tipo_conto = 1 THEN cont.id_conto END) AS accounts_BUSINESS,
	COUNT(DISTINCT CASE WHEN cont.id_tipo_conto = 2 THEN cont.id_conto END) AS accounts_PRIVATE,
	COUNT(DISTINCT CASE WHEN cont.id_tipo_conto = 3 THEN cont.id_conto END) AS accounts_FAMILY,

	-- 8-9. TRANSACTION COUNTS BY ACCOUNT TYPE
	SUM(CASE WHEN tt.segno = '-' AND cont.id_tipo_conto = 0 THEN 1 ELSE 0 END) AS outgoing_transactions_BASE,
	SUM(CASE WHEN tt.segno = '-' AND cont.id_tipo_conto = 1 THEN 1 ELSE 0 END) AS outgoing_transactions_BUSINESS,
	SUM(CASE WHEN tt.segno = '-' AND cont.id_tipo_conto = 2 THEN 1 ELSE 0 END) AS outgoing_transactions_PRIVATE,
	SUM(CASE WHEN tt.segno = '-' AND cont.id_tipo_conto = 3 THEN 1 ELSE 0 END) AS outgoing_transactions_FAMILY,

	SUM(CASE WHEN tt.segno = '+' AND cont.id_tipo_conto = 0 THEN 1 ELSE 0 END) AS incoming_transactions_BASE,
	SUM(CASE WHEN tt.segno = '+' AND cont.id_tipo_conto = 1 THEN 1 ELSE 0 END) AS incoming_transactions_BUSINESS,
	SUM(CASE WHEN tt.segno = '+' AND cont.id_tipo_conto = 2 THEN 1 ELSE 0 END) AS incoming_transactions_PRIVATE,
	SUM(CASE WHEN tt.segno = '+' AND cont.id_tipo_conto = 3 THEN 1 ELSE 0 END) AS incoming_transactions_FAMILY,

	-- 10-11. TRANSACTION AMOUNTS BY ACCOUNT TYPE
	ROUND(SUM(CASE WHEN tt.segno = '-' AND cont.id_tipo_conto = 0 THEN trans.importo ELSE 0 END), 2) AS outgoing_amount_BASE,
	ROUND(SUM(CASE WHEN tt.segno = '-' AND cont.id_tipo_conto = 1 THEN trans.importo ELSE 0 END), 2) AS outgoing_amount_BUSINESS,
	ROUND(SUM(CASE WHEN tt.segno = '-' AND cont.id_tipo_conto = 2 THEN trans.importo ELSE 0 END), 2) AS outgoing_amount_PRIVATE,
	ROUND(SUM(CASE WHEN tt.segno = '-' AND cont.id_tipo_conto = 3 THEN trans.importo ELSE 0 END), 2) AS outgoing_amount_FAMILY,
  
	ROUND(SUM(CASE WHEN tt.segno = '+' AND cont.id_tipo_conto = 0 THEN trans.importo ELSE 0 END), 2) AS incoming_amount_BASE,
	ROUND(SUM(CASE WHEN tt.segno = '+' AND cont.id_tipo_conto = 1 THEN trans.importo ELSE 0 END), 2) AS incoming_amount_BUSINESS,
	ROUND(SUM(CASE WHEN tt.segno = '+' AND cont.id_tipo_conto = 2 THEN trans.importo ELSE 0 END), 2) AS incoming_amount_PRIVATE,
	ROUND(SUM(CASE WHEN tt.segno = '+' AND cont.id_tipo_conto = 3 THEN trans.importo ELSE 0 END), 2) AS incoming_amount_FAMILY

FROM banca.cliente cli

LEFT JOIN banca.conto cont
	ON cli.id_cliente = cont.id_cliente

LEFT JOIN banca.transazioni trans
	ON cont.id_conto = trans.id_conto
    
LEFT JOIN banca.tipo_transazione tt
	ON trans.id_tipo_trans = tt.id_tipo_transazione

GROUP BY cli.id_cliente, cli.data_nascita;

-- DATA VALIDATION

-- Verify that the number of customers matches the source table.
SELECT
	(SELECT COUNT(*) FROM banca.cliente) AS source_customers,
	(SELECT COUNT(*) FROM banca.dati_clienti) AS output_customers;

-- Verify that each customer appears only once.
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM banca.dati_clienti;

-- Verify that the total number of accounts matches the source table.
SELECT
    (SELECT COUNT(*) FROM banca.conto) AS source_accounts,
    (SELECT SUM(total_accounts) FROM banca.dati_clienti) AS output_accounts;

-- Verify that the total number of transactions matches the source table.
SELECT
    (SELECT COUNT(*) FROM banca.transazioni) AS source_transactions,
    (SELECT SUM(incoming_transaction_count + outgoing_transaction_count)
     FROM banca.dati_clienti) AS output_transactions;
     
-- Check for transaction types without a valid classification.
SELECT
    COUNT(*) AS unclassified_transactions
FROM banca.transazioni trans
LEFT JOIN banca.tipo_transazione tt
    ON trans.id_tipo_trans = tt.id_tipo_transazione
WHERE tt.segno IS NULL
   OR tt.segno NOT IN ('+', '-');