WITH monthly_sales AS (

    SELECT
        DATE_TRUNC('month', transaction_date)::DATE
            AS month,

        SUM(net_sales) AS net_sales

    FROM gold.fact_receipts

    GROUP BY month

),

previous_month AS (

    SELECT
        *,

        LAG(month) OVER (
            ORDER BY month
        ) AS previous_period,

        LAG(net_sales) OVER (
            ORDER BY month
        ) AS previous_sales

    FROM monthly_sales

)

SELECT
    month,
    net_sales,
    previous_sales,

    CASE
        WHEN DATE_DIFF('month', previous_period, month) = 1
        THEN net_sales - previous_sales
    END AS absolute_change,

    CASE
        WHEN DATE_DIFF('month', previous_period, month) = 1
        THEN ROUND(
            100.0 * (net_sales - previous_sales)
            / NULLIF(previous_sales, 0),
            2
        )
    END AS mom_growth_pct

FROM previous_month

ORDER BY month;
