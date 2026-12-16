WITH example AS (

    SELECT
        'R001' AS receipt_id,
        'Coffee,Tea,Cake' AS items

)

SELECT
    receipt_id,
    UNNEST(STRING_SPLIT(items, ',')) AS item
FROM example;
