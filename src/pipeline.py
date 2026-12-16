"""Full-refresh pipeline with an isolated run directory and a validation gate."""
import csv
import hashlib
import json
import logging
import shutil
import time
from datetime import datetime, timezone
from pathlib import Path
from uuid import uuid4

import duckdb

ROOT = Path(__file__).resolve().parents[1]
SQL = ROOT / "sql"
TRANSACTION_COLUMNS = ("Outlet", "Date", "Time", "NetSales", "Tax", "TotalAmount", "ReceiptNumber", "Items", "TotalItem", "PaymentMethod", "UseLoyaltyCard")
PRODUCT_COLUMNS = ("ProductId", "ProductName", "Variant", "Category", "Price", "Description")
LOGGER = logging.getLogger(__name__)

def read_sql(relative):
    return (SQL / relative).read_text(encoding="utf-8")

def write_json(path, value):
    path.write_text(json.dumps(value, indent=2, default=str) + "\n", encoding="utf-8")

def check_header(path, expected):
    with path.open(encoding="utf-8-sig", newline="") as handle:
        header = next(csv.reader(handle), [])
    actual = [x.casefold() for x in header]
    if len(actual) != len(expected) or set(actual) != {x.casefold() for x in expected}:
        raise ValueError(f"Unexpected header in {path.name}: expected {expected}; got {header}")

def fingerprint(path):
    h = hashlib.sha256()
    with path.open("rb") as handle:
        for block in iter(lambda: handle.read(1024 * 1024), b""):
            h.update(block)
    return {"file": path.name, "bytes": path.stat().st_size, "sha256": h.hexdigest()}

def query_csv(con, query, path):
    # Stream results with exact Decimal values, avoiding pandas float conversion.
    cursor = con.execute(query)
    columns = [d[0] for d in cursor.description]
    with path.open("w", encoding="utf-8", newline="") as handle:
        writer = csv.writer(handle)
        writer.writerow(columns)
        while rows := cursor.fetchmany(10000):
            writer.writerows(rows)

def run_sql(con, folder, files):
    for name in files:
        LOGGER.info("Executing %s/%s", folder, name)
        con.execute(read_sql(f"{folder}/{name}.sql"))

def run_checks(con, run_id):
    results = []
    for path in sorted((SQL / "06_validation").glob("*.sql")):
        try:
            row = con.execute(path.read_text(encoding="utf-8")).fetchone()
            count = row[0] if row else None
            if not isinstance(count, int) or count < 0:
                raise ValueError("Check must return a non-negative integer")
            status = "PASS" if count == 0 else "FAIL"
            detail = ""
        except Exception as exc:
            count, status, detail = None, "ERROR", str(exc)
        results.append({"run_id": run_id, "test_name": path.stem, "failure_count": count, "status": status, "detail": detail})
        LOGGER.info("%s: %s (%s)", path.stem, status, count)
    if not results:
        raise RuntimeError("No quality checks found")
    return results

def demo_data(folder):
    """Generate synthetic test data covering positive, zero and negative transaction values."""
    folder.mkdir(parents=True, exist_ok=True)
    rows = [
        ("DEMO_A", "2025-03-01", "09:00:00", "100", "10", "110", "D001", "Coffee", 1, "Cash", 0),
        ("DEMO_A", "2025-03-02", "10:00:00", "200", "20", "220", "D002", "Coffee, Cake", 2, "Card", 1),
        ("DEMO_B", "2025-03-02", "11:00:00", "100", "10", "110", "D003", "Cake", 1, "Card", 0),
        ("DEMO_A", "2025-04-01", "09:00:00", "120", "12", "132", "D004", "Coffee", 1, "Cash", 0),
        ("DEMO_B", "2025-04-01", "09:30:00", "0", "0", "0", "D005", "Cake", 1, "Cash", 0),
        ("DEMO_B", "2025-04-02", "09:30:00", "-10", "-1", "-11", "D006", "Cake", 1, "Cash", 0),
    ]
    for filename, header, data in [
        ("Transactions.csv", TRANSACTION_COLUMNS, rows),
        ("Products.csv", PRODUCT_COLUMNS, [("1", "Coffee", "-", "Drink", "100", "Fictional"), ("2", "Cake", "-", "Food", "100", "Fictional")]),
    ]:
        with (folder / filename).open("w", encoding="utf-8", newline="") as handle:
            writer = csv.writer(handle); writer.writerow(header); writer.writerows(data)

def run(raw_dir, output_root, *, synthetic=False):
    raw_dir = Path(raw_dir).resolve()
    output_root = Path(output_root).resolve()
    files = [raw_dir / "Transactions.csv", raw_dir / "Products.csv"]
    for path, expected in zip(files, (TRANSACTION_COLUMNS, PRODUCT_COLUMNS)):
        if not path.is_file():
            raise FileNotFoundError(f"Missing {path.name}; put both CSV files in the input directory")
        check_header(path, expected)
    run_id = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%S") + "_" + uuid4().hex[:8]
    output_root.mkdir(parents=True, exist_ok=True)
    staging = output_root / ".staging" / run_id
    staging.mkdir(parents=True)
    reports = staging / "reports"; reports.mkdir()
    manifest = {"run_id": run_id, "status": "RUNNING", "is_synthetic": synthetic,
                "duckdb_version": duckdb.__version__, "started_at": datetime.now(timezone.utc).isoformat(),
                "inputs": [fingerprint(p) for p in files]}
    write_json(staging / "manifest.json", manifest)
    start = time.perf_counter()
    con = None
    try:
        con = duckdb.connect(str(staging / "restaurant.duckdb"))
        con.execute(read_sql("01_bronze/schema.sql"))
        for path, name in zip(files, ("transactions", "products")):
            con.execute(read_sql(f"01_bronze/{name}.sql"), ["synthetic_demo" if synthetic else "real_pos_source", synthetic, str(path)])
        run_sql(con, "02_silver", ["transactions_staged", "transaction_checks", "transaction_partition", "products", "quality_warnings"])
        query_csv(con, "SELECT * FROM audit.warning_summary", reports / "transaction_warnings.csv")
        query_csv(con, "SELECT * FROM audit.product_warning_summary", reports / "product_warnings.csv")
        for name in ("quality_status", "row_reconciliation", "amount_reconciliation", "invalid_amounts"):
            query_csv(con, read_sql(f"02_silver/reports/{name}.sql"), reports / f"{name}.csv")
        run_sql(con, "04_gold", ["dim_date", "dimensions", "fact_receipts", "monthly_outlet_performance"])
        results = run_checks(con, run_id)
        with (reports / "quality_tests.csv").open("w", encoding="utf-8", newline="") as handle:
            writer = csv.DictWriter(handle, fieldnames=list(results[0])); writer.writeheader(); writer.writerows(results)
        manifest["tests"] = {"total": len(results), "passed": sum(r["status"] == "PASS" for r in results)}
        if manifest["tests"]["passed"] != len(results):
            raise RuntimeError("Quality gate failed; no data published. Inspect failed run reports.")
        # Only publish BI-ready data after checks succeed.
        exports = staging / "processed"; exports.mkdir()
        for table in ("dim_date", "dim_outlet", "dim_payment", "fact_receipts", "monthly_outlet_performance"):
            query_csv(con, f"SELECT * FROM gold.{table}", exports / f"{table}.csv")
        for path in sorted((SQL / "05_commercial").glob("*.sql")):
            query_csv(con, path.read_text(encoding="utf-8"), reports / f"{path.stem}.csv")
        manifest["rows"] = {t: con.execute(f"SELECT COUNT(*) FROM {t}").fetchone()[0] for t in ("bronze.transactions", "silver.transactions", "silver.products", "gold.fact_receipts", "audit.transaction_exceptions")}
        if [fingerprint(p) for p in files] != manifest["inputs"]:
            raise RuntimeError("Input files changed during the run")
        con.close(); con = None
        manifest.update(status="PASS", elapsed_seconds=round(time.perf_counter()-start, 3), completed_at=datetime.now(timezone.utc).isoformat())
        write_json(staging / "manifest.json", manifest)
        dest = output_root / "runs" / run_id; dest.parent.mkdir(exist_ok=True)
        staging.rename(dest)
        # Update pointer only after a fully validated, closed run exists.
        pointer = output_root / f".latest-{run_id}.json"
        write_json(pointer, {"run_id": run_id, "relative_path": f"runs/{run_id}", "is_synthetic": synthetic})
        pointer.replace(output_root / "latest.json")
        LOGGER.info("PIPELINE COMPLETED: %s", dest)
        return dest
    except Exception as exc:
        if con is not None:
            con.close()
        if staging.exists():
            # Failed runs keep diagnostics and DB, never a processed delivery.
            shutil.rmtree(staging / "processed", ignore_errors=True)
            manifest.update(status="FAIL", error=str(exc), elapsed_seconds=round(time.perf_counter()-start, 3))
            write_json(staging / "manifest.json", manifest)
            failed = output_root / "failed" / run_id; failed.parent.mkdir(exist_ok=True)
            staging.rename(failed)
            LOGGER.error("Failed run: %s", failed)
        raise
