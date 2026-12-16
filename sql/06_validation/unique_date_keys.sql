SELECT COUNT(*) FROM (SELECT date_key FROM gold.dim_date GROUP BY date_key HAVING date_key IS NULL OR COUNT(*)>1) t;
