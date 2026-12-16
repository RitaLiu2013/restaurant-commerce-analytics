WITH monthly_sales AS (

    SELECT
        DATE_TRUNC('month', transaction_date)::DATE
            AS month,

        SUM(net_sales) AS net_sales

    FROM gold.fact_receipts

    GROUP BY month

)

SELECT
    month,
    net_sales,

    SUM(net_sales) OVER (
        ORDER BY month
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS cumulative_sales,

    AVG(net_sales) OVER (
        ORDER BY month
        ROWS BETWEEN 2 PRECEDING
        AND CURRENT ROW
    ) AS rolling_avg_3_observations

FROM monthly_sales
ORDER BY month;
