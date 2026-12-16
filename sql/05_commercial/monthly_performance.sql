SELECT
    DATE_TRUNC('month', transaction_date)::DATE
        AS month,

    COUNT(*) AS transaction_count,

    SUM(net_sales) AS net_sales,

    SUM(total_amount) AS transaction_value,

    AVG(total_amount) AS average_transaction_value

FROM gold.fact_receipts

GROUP BY month
ORDER BY month;
