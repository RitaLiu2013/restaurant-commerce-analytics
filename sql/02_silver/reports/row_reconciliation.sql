WITH counts AS (

    SELECT
        (SELECT COUNT(*) FROM bronze.transactions)
            AS raw_rows,

        (SELECT COUNT(*) FROM silver.transactions_staged)
            AS staged_rows,

        (SELECT COUNT(*) FROM silver.transactions)
            AS valid_rows,

        (SELECT COUNT(*) FROM audit.transaction_exceptions)
            AS exception_rows

)

SELECT
    *,
    raw_rows - staged_rows AS staging_difference,

    raw_rows - valid_rows - exception_rows
        AS unaccounted_rows,

    CASE
        WHEN raw_rows = staged_rows
         AND raw_rows = valid_rows + exception_rows
        THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result

FROM counts;
