SELECT
    product_name,
    variant,
    COUNT(*) AS occurrences
FROM silver.products
GROUP BY product_name, variant
HAVING COUNT(*) > 1;
