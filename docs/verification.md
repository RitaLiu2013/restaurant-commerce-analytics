# Verification results

## Execution and validation — 16 December 2026

Local environment: macOS, Python 3.12.11, DuckDB 2.0.1.

| Check | Result |
|---|---|
| Integration tests | 4/4 passed |
| Synthetic pipeline quality checks | 19/19 passed |
| Real-data pipeline quality checks | 19/19 passed |
| Core table-count regression checks | 5/5 passed |
| Notebooks | 6/6 executed successfully |
| Additional transaction and catalogue investigations | 4/4 executed successfully |
| GitHub Actions | Passed |

The integration tests cover valid inputs, repeat execution, duplicate receipt rejection, invalid monetary amounts and schema changes. The repeat-run test initially encountered a macOS symbolic-link path comparison issue. Resolving both paths corrected the assertion; the four tests then passed.

## Regression against the original analysis

| Metric | Verified result |
|---|---:|
| Receipts | 53,820 |
| Catalogue records | 96 |
| Outlets | 3 |
| Payment methods | 3 |
| Calendar dimension records | 273 |
| Net sales (IDR) | 1,184,933,340.54 |
| Gross transaction value (IDR) | 1,315,276,000 |
| ATV (IDR) | 24,438.42 |
| Average reported basket size | 1.15 |
| Loyalty card usage | 3.22% |
| April net sales growth | -27.69% |
| SHOP003 contribution to April decline | 80.64% |

The refactored pipeline reproduced the original core results at the reported precision. The eight adjacent-month driver decompositions reconciled at the precision shown in the report.

## Quality warnings

The real-data run contained no quarantined receipts. It reported 1,733 zero-value receipts, no negative-value receipts and two zero-price catalogue records. All zero-value receipts correspond to loyalty card usage. These records remain in the model; see [metric definitions](metrics.md) for the analytical implications.

## Reproducing verification

Run from the repository root:

```bash
python -m unittest discover -s tests -v
python run_pipeline.py --demo
python run_pipeline.py
```

The last command requires the original CSV files. Use `artifacts/real/latest.json` to locate the successful run and inspect `manifest.json`, `reports/quality_tests.csv`, the reconciliation reports and commercial outputs. Synthetic output uses `artifacts/demo/` instead.

## Release scope

The full-refresh pipeline, receipt-level reporting model and notebook analysis have been verified locally. The integration tests and synthetic-data pipeline have also passed on GitHub Actions.

Source data and generated files remain outside version control. Future development will focus on receipt-to-product mapping, Power BI dashboards, subscription analytics and scheduled cloud execution.
