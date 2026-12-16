WITH typed AS (
 SELECT TRY_CAST(NetSales AS DECIMAL(24,6)) AS net_sales,
 TRY_CAST(Tax AS DECIMAL(24,6)) AS tax,
 TRY_CAST(TotalAmount AS DECIMAL(24,6)) AS total_amount
 FROM bronze.transactions
)
SELECT COUNT(*) AS total_rows,
 COUNT(*) FILTER (WHERE total_amount = 0) AS zero_total,
 COUNT(*) FILTER (WHERE total_amount < 0) AS negative_total,
 COUNT(*) FILTER (WHERE total_amount IS NULL OR net_sales IS NULL OR tax IS NULL) AS invalid_amounts,
 MIN(total_amount) AS min_total, MAX(total_amount) AS max_total
FROM typed;
