SELECT COUNT(*) FROM (SELECT payment_method FROM gold.dim_payment GROUP BY payment_method HAVING payment_method IS NULL OR COUNT(*)>1) t;
