CREATE OR REPLACE TABLE audit.transaction_exceptions AS

SELECT *
FROM audit.transaction_checks
WHERE quality_status != 'PASS';

CREATE OR REPLACE TABLE silver.transactions AS

SELECT *
FROM audit.transaction_checks
WHERE quality_status = 'PASS';
