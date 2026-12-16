# Pipeline design and notebook structure

The project began with two exploratory notebooks. As the analysis grew, the SQL transformations, quality checks and reporting logic were separated from the notebooks so that the full dataset could be rebuilt and validated consistently.

## Responsibilities

| Component | Purpose |
|---|---|
| `sql/01_bronze/` | Load source CSVs with provenance metadata and profile their structure. |
| `sql/02_silver/` | Standardise types and identifiers, classify receipt exceptions, reconcile records and amounts, and profile warnings. |
| `sql/03_product_mapping_exploration/` | Inspect item descriptions and catalogue entries before designing product-level facts. |
| `sql/04_gold/` | Build receipt-level facts, shared reporting dimensions and a monthly outlet view. |
| `sql/05_commercial/` | Calculate KPIs, trends, outlet contributions and sales driver decomposition. |
| `sql/06_validation/` | Check financial totals, record counts and key integrity before publishing outputs. |
| `src/pipeline.py` | Coordinate the SQL steps, record input fingerprints, manage connections and retain execution results. |
| `notebooks/` | Query the generated database, review the transformation logic and investigate business findings. |

## Execution design

The pipeline is the write path. The notebooks use read-only database connections so an investigation cannot inadvertently change a validated run. A new execution creates a separate database rather than overwriting the previous one. The latest-run pointer is updated after a successful run; a failed validation leaves the previous successful result available.

The current implementation performs a full refresh on a local machine. This provides a reproducible baseline for future incremental loading and scheduling. Synthetic and source-data runs share the same transformation and validation logic but write to separate output directories.

The original two notebooks can be retained as development history outside the public repository. The numbered notebooks reflect the current division of analytical responsibilities.
