WITH outlet_performance AS (

    SELECT
        outlet_id,
        SUM(net_sales) AS outlet_sales

    FROM gold.fact_receipts

    GROUP BY outlet_id

)

SELECT
    outlet_id,
    outlet_sales,

    SUM(outlet_sales) OVER ()
        AS company_sales,

    ROUND(
        100.0 * outlet_sales /
        NULLIF(SUM(outlet_sales) OVER (), 0),
        2
    ) AS sales_share_pct

FROM outlet_performance

ORDER BY sales_share_pct DESC;
