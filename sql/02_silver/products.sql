CREATE OR REPLACE TABLE silver.products AS

SELECT
    NULLIF(TRIM("ProductID"), '') AS product_id,
    NULLIF(TRIM("ProductName"), '') AS product_name,
    NULLIF(TRIM("Variant"), '') AS variant,
    NULLIF(TRIM("Category"), '') AS category,

    TRY_CAST("Price" AS DECIMAL(24, 6))
        AS catalogue_price,

    "Description" AS description,

    ingested_at,
    source_system,
    is_synthetic

FROM bronze.products;
