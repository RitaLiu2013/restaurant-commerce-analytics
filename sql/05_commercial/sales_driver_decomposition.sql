WITH monthly_performance AS (

    SELECT
        DATE_TRUNC('month', transaction_date)::DATE
            AS month,

        COUNT(*) AS volume,

        SUM(net_sales) AS sales,

        AVG(net_sales) AS avg_net_sales

    FROM gold.fact_receipts
    GROUP BY month

),

comparison AS (

    SELECT
        *,

        LAG(month) OVER (ORDER BY month)
            AS prev_month,

        LAG(volume) OVER (ORDER BY month)
            AS prev_volume,

        LAG(sales) OVER (ORDER BY month)
            AS prev_sales,

        LAG(avg_net_sales) OVER (ORDER BY month)
            AS prev_avg_net_sales

    FROM monthly_performance

),

decomposition AS (

    SELECT
        *,

        sales - prev_sales AS total_change,

        (volume - prev_volume)
            * prev_avg_net_sales
            AS volume_effect,

        prev_volume
            * (avg_net_sales - prev_avg_net_sales)
            AS unit_value_effect,

        (volume - prev_volume)
            * (avg_net_sales - prev_avg_net_sales)
            AS interaction_effect

    FROM comparison

    WHERE DATE_DIFF('month', prev_month, month) = 1

)

SELECT
    month,
    ROUND(prev_sales, 2) AS previous_sales,
    ROUND(sales, 2) AS current_sales,
    ROUND(total_change, 2) AS total_change,
    ROUND(volume_effect, 2) AS volume_effect,
    ROUND(unit_value_effect, 2) AS unit_value_effect,
    ROUND(interaction_effect, 2) AS interaction_effect,

    ROUND(
        total_change
        - volume_effect
        - unit_value_effect
        - interaction_effect,
        6
    ) AS reconciliation_difference

FROM decomposition

ORDER BY month;
