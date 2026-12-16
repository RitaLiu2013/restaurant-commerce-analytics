SELECT
    outlet_id,

    COUNT(*) AS transaction_count,

    ROUND(SUM(net_sales), 2)
        AS net_sales,

    ROUND(SUM(total_amount), 2)
        AS total_transaction_value,

    ROUND(AVG(total_amount), 2)
        AS average_transaction_value,

    ROUND(AVG(item_count), 2)
        AS average_basket_size

FROM gold.fact_receipts

GROUP BY outlet_id
ORDER BY net_sales DESC;
