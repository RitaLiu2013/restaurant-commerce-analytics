SELECT CASE WHEN (SELECT COUNT(*) FROM bronze.products)=(SELECT COUNT(*) FROM silver.products) THEN 0 ELSE 1 END;
