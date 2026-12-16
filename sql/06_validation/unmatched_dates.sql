SELECT COUNT(*)
        FROM gold.fact_receipts AS f
        LEFT JOIN gold.dim_date AS d
            ON f.transaction_date = d.date_key
        WHERE d.date_key IS NULL
