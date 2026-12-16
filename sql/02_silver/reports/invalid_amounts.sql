SELECT
    COUNT(*) AS staged_rows,
    COUNT(*) - COUNT(total_amount)
        AS missing_or_invalid_total_amounts,
    COUNT(*) - COUNT(net_sales)
        AS missing_or_invalid_net_sales
FROM silver.transactions_staged;
