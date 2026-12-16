WITH monthly_outlet_sales AS (

    SELECT
        DATE_TRUNC('month', transaction_date)::DATE
            AS month,

        outlet_id,
        SUM(net_sales) AS net_sales

    FROM gold.fact_receipts

    GROUP BY month, outlet_id

)

SELECT
    month,
    outlet_id,
    net_sales,

    DENSE_RANK() OVER (
        PARTITION BY month
        ORDER BY net_sales DESC
    ) AS outlet_rank

FROM monthly_outlet_sales

ORDER BY month, outlet_rank;
