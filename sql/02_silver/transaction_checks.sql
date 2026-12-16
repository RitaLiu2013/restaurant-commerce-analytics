CREATE OR REPLACE VIEW audit.transaction_checks AS

WITH key_checks AS (

    SELECT
        *,
        COUNT(*) OVER (
            PARTITION BY receipt_id
        ) AS receipt_occurrences

    FROM silver.transactions_staged

)

SELECT
    *,

    CASE
        WHEN receipt_id IS NULL
            THEN 'MISSING_RECEIPT_ID'

        WHEN receipt_occurrences > 1
            THEN 'DUPLICATE_RECEIPT_ID'

        WHEN outlet_id IS NULL
            THEN 'MISSING_OUTLET_ID'

        WHEN transaction_date IS NULL
            THEN 'INVALID_DATE'

        WHEN net_sales IS NULL
          OR tax IS NULL
          OR total_amount IS NULL
            THEN 'INVALID_AMOUNT'

        WHEN ABS(total_amount - net_sales - tax) > 0.01
            THEN 'AMOUNT_MISMATCH'

        ELSE 'PASS'

    END AS quality_status

FROM key_checks;
