CREATE OR REPLACE TABLE gold.dim_outlet AS

SELECT DISTINCT outlet_id
FROM silver.transactions;

CREATE OR REPLACE TABLE gold.dim_payment AS

SELECT DISTINCT payment_method
FROM silver.transactions
WHERE payment_method IS NOT NULL;
