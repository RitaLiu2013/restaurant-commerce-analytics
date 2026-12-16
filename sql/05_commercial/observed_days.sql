SELECT DATE_TRUNC('month',transaction_date)::DATE AS month, outlet_id,
 COUNT(DISTINCT transaction_date) AS days_with_transactions,
 COUNT(*) AS transactions, SUM(net_sales) AS net_sales,
 COUNT(*)::DOUBLE / NULLIF(COUNT(DISTINCT transaction_date),0) AS transactions_per_observed_day
FROM gold.fact_receipts GROUP BY 1,2 ORDER BY 1,2;
