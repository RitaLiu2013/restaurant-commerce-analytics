SELECT
    product_id,
    COUNT(*) AS occurrences
FROM silver.products
GROUP BY product_id
HAVING COUNT(*) > 1
    OR product_id IS NULL;
