SELECT COUNT(*)
        FROM gold.fact_receipts
        WHERE total_amount IS NULL
           OR net_sales IS NULL
           OR tax IS NULL
           OR ABS(total_amount - net_sales - tax) > 0.01
