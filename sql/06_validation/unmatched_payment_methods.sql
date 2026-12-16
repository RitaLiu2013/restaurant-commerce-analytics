SELECT COUNT(*) FROM gold.fact_receipts f LEFT JOIN gold.dim_payment d USING(payment_method) WHERE d.payment_method IS NULL;
