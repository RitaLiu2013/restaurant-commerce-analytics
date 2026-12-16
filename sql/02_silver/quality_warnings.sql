CREATE OR REPLACE VIEW audit.transaction_warnings AS
SELECT receipt_id, outlet_id, transaction_date,
 transaction_time IS NULL AS invalid_time,
 (item_count IS NULL OR item_count <= 0) AS invalid_item_count,
 items_raw IS NULL AS missing_items,
 payment_method IS NULL AS missing_payment,
 loyalty_card_used IS NULL AS unknown_loyalty,
 COALESCE(total_amount = 0, FALSE) AS zero_amount,
 COALESCE(total_amount < 0, FALSE) AS negative_amount
FROM silver.transactions_staged;

CREATE OR REPLACE VIEW audit.warning_summary AS
SELECT COUNT(*) AS staged_rows,
 COUNT(*) FILTER (WHERE invalid_time) AS invalid_time,
 COUNT(*) FILTER (WHERE invalid_item_count) AS invalid_item_count,
 COUNT(*) FILTER (WHERE missing_items) AS missing_items,
 COUNT(*) FILTER (WHERE missing_payment) AS missing_payment,
 COUNT(*) FILTER (WHERE unknown_loyalty) AS unknown_loyalty,
 COUNT(*) FILTER (WHERE zero_amount) AS zero_amount,
 COUNT(*) FILTER (WHERE negative_amount) AS negative_amount
FROM audit.transaction_warnings;

CREATE OR REPLACE VIEW audit.product_warning_summary AS
SELECT COUNT(*) AS product_rows,
 COUNT(*) FILTER (WHERE product_name IS NULL) AS missing_name,
 COUNT(*) FILTER (WHERE category IS NULL) AS missing_category,
 COUNT(*) FILTER (WHERE catalogue_price IS NULL) AS invalid_price,
 COUNT(*) FILTER (WHERE catalogue_price = 0) AS zero_price,
 COUNT(*) FILTER (WHERE catalogue_price < 0) AS negative_price
FROM silver.products;
