CREATE OR REPLACE VIEW gold.monthly_outlet_performance AS

SELECT
    d.month_start AS month,
    f.outlet_id,

    COUNT(*) AS transaction_count,

    SUM(f.net_sales) AS net_sales,

    SUM(f.tax) AS total_tax,

    SUM(f.total_amount) AS total_transaction_value,

    AVG(f.total_amount) AS avg_transaction_value,

    AVG(f.item_count) AS avg_basket_size

FROM gold.fact_receipts AS f

INNER JOIN gold.dim_date AS d
    ON f.transaction_date = d.date_key

GROUP BY
    d.month_start,
    f.outlet_id;
