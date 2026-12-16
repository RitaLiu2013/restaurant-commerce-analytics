CREATE OR REPLACE TABLE gold.dim_date AS

SELECT
    d::DATE AS date_key,

    YEAR(d) AS year,

    MONTH(d) AS month_number,

    MONTHNAME(d) AS month_name,

    QUARTER(d) AS quarter,

    DAYNAME(d) AS weekday_name,

    DATE_TRUNC('month', d)::DATE AS month_start,

    CASE
        WHEN ISODOW(d) IN (6, 7)
        THEN TRUE
        ELSE FALSE
    END AS is_weekend

FROM (
    SELECT DATE_TRUNC('month', MIN(transaction_date))::DATE AS start_date,
           LAST_DAY(MAX(transaction_date)) AS end_date
    FROM silver.transactions
) AS bounds
CROSS JOIN LATERAL GENERATE_SERIES(
    bounds.start_date, bounds.end_date, INTERVAL '1 day'
) AS t(d);
