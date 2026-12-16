SELECT COUNT(*)
        FROM gold.fact_receipts AS f
        LEFT JOIN gold.dim_outlet AS d
            ON f.outlet_id = d.outlet_id
        WHERE d.outlet_id IS NULL
