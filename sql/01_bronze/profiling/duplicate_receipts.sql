SELECT
    "ReceiptNumber",
    COUNT(*) AS occurrences
FROM bronze.transactions
GROUP BY "ReceiptNumber"
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;
