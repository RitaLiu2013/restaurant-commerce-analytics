SELECT
    COUNT(*) AS total_rows,
    COUNT("ProductID") AS non_null_ids,
    COUNT(DISTINCT "ProductID") AS unique_products
FROM bronze.products;
