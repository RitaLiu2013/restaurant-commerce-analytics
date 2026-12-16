CREATE OR REPLACE TABLE gold.fact_receipts AS

SELECT
    receipt_id,
    outlet_id,
    transaction_date,
    transaction_time,
    payment_method,
    net_sales,
    tax,
    total_amount,
    item_count,
    loyalty_card_used,
    source_system,
    is_synthetic

FROM silver.transactions;
