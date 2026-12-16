SELECT COUNT(*)
        FROM (
            SELECT receipt_id
            FROM gold.fact_receipts
            GROUP BY receipt_id
            HAVING COUNT(*) > 1
        ) AS duplicates
