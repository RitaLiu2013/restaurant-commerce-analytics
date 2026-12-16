CREATE OR REPLACE TABLE silver.transactions_staged AS

SELECT
    NULLIF(TRIM("ReceiptNumber"), '') AS receipt_id,

    NULLIF(TRIM("Outlet"), '') AS outlet_id,

    COALESCE(
        TRY_STRPTIME(TRIM("Date"), '%Y-%m-%d'),
        TRY_STRPTIME(TRIM("Date"), '%d/%m/%Y')
    )::DATE AS transaction_date,

    TRY_CAST("Time" AS TIME) AS transaction_time,

    TRY_CAST("NetSales" AS DECIMAL(24, 6))
        AS net_sales,

    TRY_CAST("Tax" AS DECIMAL(24, 6))
        AS tax,

    TRY_CAST("TotalAmount" AS DECIMAL(24, 6))
        AS total_amount,

    TRY_CAST("TotalItem" AS INTEGER)
        AS item_count,

    NULLIF(TRIM("Items"), '') AS items_raw,

    NULLIF(TRIM("PaymentMethod"), '')
        AS payment_method,

    CASE
        WHEN TRIM("UseLoyaltyCard") = '1' THEN TRUE
        WHEN TRIM("UseLoyaltyCard") = '0' THEN FALSE
        ELSE NULL
    END AS loyalty_card_used,

    ingested_at,
    source_system,
    is_synthetic

FROM bronze.transactions;
