CREATE OR REPLACE TABLE bronze.transactions AS

SELECT
    *,
    current_timestamp AS ingested_at,
    ?::VARCHAR AS source_system,
    ?::BOOLEAN AS is_synthetic

FROM read_csv_auto(
    ?,
    header = true, all_varchar = true
);
