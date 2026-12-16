SELECT
    "UseLoyaltyCard",
    COUNT(*) AS transaction_count
FROM bronze.transactions
GROUP BY "UseLoyaltyCard";
