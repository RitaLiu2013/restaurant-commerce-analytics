SELECT
    "PaymentMethod",
    COUNT(*) AS transaction_count
FROM bronze.transactions
GROUP BY "PaymentMethod"
ORDER BY transaction_count DESC;
