SELECT CASE WHEN (SELECT COUNT(*) FROM gold.fact_receipts)>0 AND (SELECT COUNT(*) FROM silver.products)>0 THEN 0 ELSE 1 END;
