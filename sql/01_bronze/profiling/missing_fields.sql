SELECT
    COUNT(*) AS total_rows,

    COUNT(*) - COUNT("ReceiptNumber")
        AS missing_receipt_ids,

    SUM(
        CASE
            WHEN "NetSales" IS NULL
              OR TRIM("NetSales") = ''
            THEN 1
            ELSE 0
        END
    ) AS missing_net_sales,

    SUM(
        CASE
            WHEN "Items" IS NULL
              OR TRIM("Items") = ''
            THEN 1
            ELSE 0
        END
    ) AS missing_items

FROM bronze.transactions;
