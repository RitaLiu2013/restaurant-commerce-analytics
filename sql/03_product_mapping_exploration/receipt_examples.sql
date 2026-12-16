SELECT
    receipt_id,
    items_raw,
    item_count
FROM silver.transactions
WHERE item_count > 1
LIMIT 30;
