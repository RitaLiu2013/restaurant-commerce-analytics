SELECT
    quality_status,
    COUNT(*) AS record_count,

    ROUND(
        100.0 * COUNT(*) /
        NULLIF(SUM(COUNT(*)) OVER (), 0),
        2
    ) AS percentage

FROM audit.transaction_checks

GROUP BY quality_status
ORDER BY record_count DESC;
