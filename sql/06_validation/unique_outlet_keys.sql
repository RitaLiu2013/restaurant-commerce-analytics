SELECT COUNT(*) FROM (SELECT outlet_id FROM gold.dim_outlet GROUP BY outlet_id HAVING outlet_id IS NULL OR COUNT(*)>1) t;
