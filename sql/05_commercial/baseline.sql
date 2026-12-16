SELECT
    COUNT(*) AS transaction_count,

    ROUND(SUM(net_sales), 2)
        AS net_sales,

    ROUND(SUM(tax), 2)
        AS total_tax,

    ROUND(SUM(total_amount), 2)
        AS total_transaction_value,

    ROUND(AVG(total_amount), 2)
        AS average_transaction_value,

    ROUND(AVG(item_count), 2)
        AS average_basket_size,

    ROUND(
        100.0 * COUNT(
            CASE WHEN loyalty_card_used = TRUE
                 THEN 1 END
        )
        / NULLIF(COUNT(loyalty_card_used), 0),
        2
    ) AS loyalty_card_usage_pct

FROM gold.fact_receipts;
