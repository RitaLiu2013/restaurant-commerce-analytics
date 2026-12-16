WITH amounts AS (

    SELECT
        (
            SELECT COALESCE(SUM(total_amount), 0)
            FROM silver.transactions_staged
        ) AS staged_amount,

        (
            SELECT COALESCE(SUM(total_amount), 0)
            FROM silver.transactions
        ) AS valid_amount,

        (
            SELECT COALESCE(SUM(total_amount), 0)
            FROM audit.transaction_exceptions
        ) AS exception_amount

)

SELECT
    *,
    staged_amount - valid_amount - exception_amount
        AS difference,

    CASE
        WHEN staged_amount = valid_amount + exception_amount
        THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result

FROM amounts;
