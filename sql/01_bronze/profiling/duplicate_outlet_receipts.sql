SELECT
    "Outlet",
    "ReceiptNumber",
    COUNT(*) AS occurrences
FROM bronze.transactions
GROUP BY
    "Outlet",
    "ReceiptNumber"
HAVING COUNT(*) > 1;
