SELECT COUNT(*) FROM (SELECT product_id FROM silver.products GROUP BY product_id HAVING product_id IS NULL OR COUNT(*)>1) t;
