SELECT
    "Outlet",
    COUNT(*) AS transaction_count
FROM bronze.transactions
GROUP BY "Outlet"
ORDER BY transaction_count DESC;
