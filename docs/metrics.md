# Metric definitions

The reporting model uses one row per validated receipt. Monetary measures are expressed in IDR for the source dataset. Ratios should be calculated from their underlying totals rather than averaged across groups.

| Metric | Definition | Interpretation |
|---|---|---|
| Transaction count | Count of validated receipts | Includes zero-value and balanced negative-value receipts if present. |
| Net sales | Sum of net_sales | Restaurant sales, not profit or platform revenue. |
| Gross transaction value | Sum of total_amount | Includes tax. |
| Average transaction value (ATV) | Gross transaction value / receipt count | Includes all validated receipts. |
| Average net sales per receipt | Net sales / receipt count | Used in the net-sales driver analysis. |
| Positive-value ATV | Sum of total_amount for receipts with total_amount > 0 / count of those receipts | A separate measure for positive-value transactions. |
| Average basket size | Average of non-null item_count | Based on reported item counts, not reconstructed quantities. |
| Loyalty card usage | Count of true statuses / count of known statuses | Measures receipt-level usage, not customer retention. |
| Outlet sales share | Outlet net sales / total net sales | Recalculate after filtering the reporting scope. |
| Monthly growth | Net sales change / previous month's net sales | Undefined when months are not adjacent or previous sales are zero. |
| Rolling sales average | Average of up to three observed monthly rows | Not necessarily a three-calendar-month window if observations are missing. |
| Observed days | Distinct receipt dates for an outlet in a month | Does not establish operating days or source completeness. |

## Zero-value receipts

The source dataset contains 53,820 receipts, of which 1,733 have zero value. Every zero-value receipt is associated with loyalty card usage; all other 52,087 receipts have positive values. No negative-value receipts were observed in the real-data run.

Overall ATV is IDR 24,438.42 and positive-value ATV is IDR 25,251.52, a difference of 3.33%. The existing ATV definition is retained, and positive-value ATV is documented as a supplementary measure investigated in Notebook 02. The loyalty programme's underlying rules are not available in the source data.

Two catalogue entries, Add on Aren and Add on Simple Syrup, have zero prices. Both belong to the Add on category. Catalogue prices do not establish the price actually charged for an item.

## Sales driver decomposition

Net sales equal receipt volume multiplied by average net sales per receipt. For adjacent months:

- Volume effect = change in volume × previous average net sales.
- Unit-value effect = previous volume × change in average net sales per receipt.
- Interaction effect = change in volume × change in average net sales per receipt.

The three effects reconcile to the total sales change before display rounding. The unit-value effect includes changes in the transaction mix; it is not a pure price effect. These calculations explain the arithmetic change rather than establish operational causes.

## Outlet contribution

Outlet contribution = outlet net sales change / total net sales change. The report includes periods with a decline in total sales and compares adjacent observed months. Missing outlet-month observations are not replaced with zeros, so contributions may not sum to 100% if coverage changes. Offsetting increases can produce negative contributions or contributions above 100%.

## Calendar coverage

The date dimension spans the first day of the earliest observed month to the last day of the latest observed month. It supports calendar-based analysis but does not prove that the source contains complete trading records for every day.
