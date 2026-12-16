# Restaurant Commerce & Financial Analytics

What drives changes in restaurant sales, and how can we make sure the numbers behind those changes are reliable?

I started this project to investigate sales performance across three restaurant outlets in Indonesia. Using 53,820 point-of-sale receipts and a catalogue of 96 products, I built a reporting dataset that supports monthly sales comparisons, outlet-level analysis and financial driver decomposition. The project combines SQL, DuckDB and Python to handle data ingestion, validation, dimensional modelling and reporting.

## Key findings

The data covers 2 January to 30 September 2025. All monetary values are in Indonesian rupiah (IDR).

| Metric | Result |
|---|---:|
| Receipts | 53,820 |
| Outlets | 3 |
| Catalogue records | 96 |
| Net sales | 1,184,933,340.54 |
| Gross transaction value | 1,315,276,000 |
| Average transaction value | 24,438.42 |
| Average reported basket size | 1.15 |
| Loyalty card usage | 3.22% |

### Why did net sales fall in April?

Net sales fell by 27.69% from March to April, a decrease of approximately IDR 38.01 million. I separated the change into three components:

| Driver | Impact (million IDR) |
|---|---:|
| Transaction volume | -39.86 |
| Average net sales per receipt | +2.60 |
| Interaction | -0.76 |
| Total change | -38.01 |

Lower transaction volume was the main driver. SHOP003 accounted for 80.64% of the net decline, making it the first outlet I would investigate. The next step would be to check transaction coverage, trading days and operational records before drawing conclusions about demand or store performance. The decomposition identifies where the change occurred, not its underlying cause. Values are rounded independently.

### What do zero-value receipts tell us?

All 1,733 zero-value receipts were associated with loyalty card usage. The other 52,087 receipts had positive values. Including every receipt gives an average transaction value of IDR 24,438.42; restricting the calculation to positive-value receipts gives IDR 25,251.52, a difference of 3.33%.

I retained the zero-value receipts because they are recorded business events. Both definitions are useful, depending on whether the question concerns all recorded transactions or positive-value transactions. The available data does not establish how the loyalty programme works. Two zero-price catalogue entries are add-ons; their relationship to the zero-value receipts has not been established.

## Data architecture

The pipeline separates source ingestion, transformation and reporting. Each execution creates a new database and run directory. Reports and BI exports become available as a successful run only after the validation checks pass.

```mermaid
flowchart TD
  A[Source CSV files] --> B[Bronze: source records and metadata]
  B --> C[Silver: standardised transactions and products]
  C --> D[Audit: exceptions and warning summaries]
  C --> E[Gold: receipt fact and dimensions]
  D --> F[Data quality checks]
  E --> F
  F -->|Pass| G[Validated reports and CSV exports]
  F -->|Fail| H[Retain diagnostics and previous successful run]
```

The Python runner manages execution and output files. SQL contains the transformation and analytical logic. The notebooks query the generated database to investigate data quality, review the model and explain business findings.

### Dimensional model

```mermaid
erDiagram
  DIM_DATE ||--o{ FACT_RECEIPTS : transaction_date
  DIM_OUTLET ||--o{ FACT_RECEIPTS : outlet_id
  DIM_PAYMENT ||--o{ FACT_RECEIPTS : payment_method
  DIM_DATE {
    date date_key PK
  }
  DIM_OUTLET {
    string outlet_id PK
  }
  DIM_PAYMENT {
    string payment_method PK
  }
  FACT_RECEIPTS {
    string receipt_id PK
    date transaction_date FK
    string outlet_id FK
    string payment_method FK
    decimal net_sales
    decimal tax
    decimal total_amount
    int item_count
    boolean loyalty_card_used
  }
```

The fact table has one row per receipt. Date, outlet and payment dimensions support consistent reporting without duplicating transaction amounts. Key integrity is checked by the validation queries rather than enforced through database constraints. Product catalogue data is standardised separately; receipt-to-product mapping is a planned extension.

## Validation and reconciliation

The 19 SQL checks cover unique keys, missing dimension references, row counts, financial amounts across data layers and reporting totals. Invalid receipts are recorded in an exception table, and the current publication policy blocks a run if any receipts are quarantined. Zero or negative values are investigated separately rather than rejected automatically. Financial comparisons use the pipeline's six-decimal monetary precision.

| Local verification (16 December 2026) | Result |
|---|---|
| Integration tests | 4/4 passed |
| Synthetic data checks | 19/19 passed |
| Real-data checks | 19/19 passed |
| Notebook execution | 6/6 completed |
| Core table-count regression checks | 5/5 passed |
| Quarantined real-data receipts | 0 |

Verified locally on macOS with Python 3.12.11 and DuckDB 2.0.1. The refactored pipeline reproduced the original analytical results. The integration tests and synthetic-data pipeline also passed on GitHub Actions.

## Running the project

From the repository root, create a Python environment and install the dependencies:

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python -m unittest discover -s tests -v
```

### Run with source data

Download the transaction and product files from the dataset reference below and save them as `data/raw/Transactions.csv` and `data/raw/Products.csv`.

```bash
python run_pipeline.py
```

An alternative source folder can be passed using `--raw-dir /path/to/csv-folder`. A successful run updates `artifacts/real/latest.json` with the location of the validated database and reports.

### Run without source data

```bash
python run_pipeline.py --demo
```

This command generates a small synthetic dataset for testing the same pipeline without the original CSVs. The expected result is six receipts, a gross total of 561, one zero-value warning and one negative-value warning. Outputs are stored separately under `artifacts/demo/`.

### Review the analysis

```bash
python -m pip install -r requirements-notebooks.txt
```

Open the notebooks using the project Python environment after running the pipeline. Set `MODE = "real"` to inspect the source dataset or `MODE = "demo"` to inspect a successful synthetic run.

| Notebook | Focus |
|---|---|
| 01 | Source structure, identifiers and transaction distributions |
| 02 | Transformation controls, financial reconciliation and quality warnings |
| 03 | Receipt item descriptions and product catalogue mapping exploration |
| 04 | Receipt fact table, dimensions and monthly outlet reporting |
| 05 | Commercial KPIs, trends and sales driver analysis |
| 06 | Validation results, execution metadata and exported datasets |

## Generated outputs

Each successful run is stored in `artifacts/real/runs/<run_id>/` (or `artifacts/demo/runs/<run_id>/` for synthetic data).

- `restaurant.duckdb`: the database containing all data layers.
- `manifest.json`: execution status, input file fingerprints, engine version, elapsed time and validation counts.
- `reports/`: quality checks, reconciliations, KPI summaries and sales analysis.
- `processed/`: fact, dimension and monthly outlet reporting CSVs for downstream analysis.

If validation fails, diagnostic files are retained under `failed/<run_id>/` when available. The latest successful run remains available. The source files and generated outputs are kept local and excluded from Git.

## Repository structure

```text
run_pipeline.py          # command-line entry point
src/                     # pipeline execution and validation
sql/                     # ingestion, transformation, modelling and reporting
notebooks/               # analysis and investigation
tests/                   # integration tests
docs/                    # metric definitions, design and verification
.github/workflows/       # automated tests on GitHub
data/raw/                # local source files
artifacts/               # generated local outputs
```

GitHub Actions runs the integration tests and synthetic pipeline on push and pull request. The workflow does not access the source data or deploy the project.

## Data source and analytical scope

Engel, Mychael Maoeretz; Gaol, Ford Lumban; Kurniawan, Aditya; Budiharto, Widodo (2026), *Anonymous Transactional Dataset*, Mendeley Data, V2, [DOI: 10.17632/kcgf45y24m.2](https://doi.org/10.17632/kcgf45y24m.2). See the [dataset page](https://data.mendeley.com/datasets/kcgf45y24m/2) and [associated article](https://pmc.ncbi.nlm.nih.gov/articles/PMC12907624/).

The source was collected from an Indonesian food and beverage business and prepared for publication by the dataset authors. The repository lists CC BY 4.0, while the article describes access for non-commercial purposes. Source CSVs are not redistributed here. Confirm the downloaded dataset version before reproducing the results and review the terms before commercial reuse.

The data does not include customer IDs, actual item-level prices or operating costs. Loyalty usage therefore cannot be interpreted as customer retention, catalogue prices cannot establish item-level revenue, and net sales cannot establish profitability. The absence of receipts on a date does not establish that an outlet was closed.

## Next steps

- Validate receipt-to-product matching and build an item-level model without duplicating receipt values.
- Develop a Power BI semantic model and dashboard using the validated reporting tables.
- Extend the local full-refresh pipeline with incremental processing and scheduled execution where needed.
- Explore subscription business reporting using a separate synthetic dataset.

## Documentation

- [Data architecture](docs/architecture.md)
- [Business metrics and definitions](docs/metrics.md)
- [Validation and reconciliation results](docs/verification.md)

The project began with exploratory analysis in two notebooks and was subsequently developed into a modular pipeline with AI-assisted refactoring and local runtime verification.
