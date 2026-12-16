SELECT
    COUNT(*) AS total_rows,
    COUNT("ReceiptNumber") AS non_null_receipts,
    COUNT(DISTINCT "ReceiptNumber") AS unique_receipts
FROM bronze.transactions;
