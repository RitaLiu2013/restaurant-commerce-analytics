import csv
import json
import tempfile
import unittest
from pathlib import Path
import duckdb
from src.pipeline import demo_data, run

class PipelineTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.raw = Path(self.tmp.name) / "raw"
        self.output = Path(self.tmp.name) / "artifacts"
        demo_data(self.raw)

    def test_valid_fixture_and_repeat_run(self):
        first = run(self.raw, self.output, synthetic=True)
        manifest = json.loads((first / "manifest.json").read_text())
        self.assertEqual(manifest["status"], "PASS")
        self.assertEqual(manifest["tests"]["passed"], manifest["tests"]["total"])
        with duckdb.connect(str(first / "restaurant.duckdb"), read_only=True) as con:
            self.assertEqual(con.execute("SELECT COUNT(*), SUM(total_amount), BOOL_AND(is_synthetic) FROM gold.fact_receipts").fetchone(), (6, 561, True))
            self.assertEqual(con.execute("SELECT zero_amount, negative_amount FROM audit.warning_summary").fetchone(), (1, 1))
            self.assertEqual(con.execute("SELECT COUNT(*) FROM gold.dim_date").fetchone()[0], 61)
        second = run(self.raw, self.output, synthetic=True)
        self.assertNotEqual(first, second)
        pointer = json.loads((self.output / "latest.json").read_text())
        self.assertEqual((self.output / pointer["relative_path"]).resolve(),second.resolve())
        self.assertTrue((first / "processed/fact_receipts.csv").is_file())

    def test_duplicate_blocks_publication_and_preserves_latest(self):
        first = run(self.raw, self.output, synthetic=True)
        before = (self.output / "latest.json").read_text()
        path = self.raw / "Transactions.csv"
        with path.open(newline="") as handle:
            first_row = list(csv.reader(handle))[1]
        with path.open("a", newline="") as handle:
            csv.writer(handle).writerow(first_row)
        with self.assertRaisesRegex(RuntimeError, "Quality gate failed"):
            run(self.raw, self.output, synthetic=True)
        self.assertEqual((self.output / "latest.json").read_text(), before)
        failures = list((self.output / "failed").iterdir())
        self.assertEqual(len(failures), 1)
        self.assertFalse((failures[0] / "processed").exists())
        self.assertIn("no_quarantined_transactions,2,FAIL", (failures[0] / "reports/quality_tests.csv").read_text())
        self.assertTrue(first.exists())

    def test_invalid_money_blocks_publication(self):
        path = self.raw / "Transactions.csv"
        text = path.read_text().replace(",100,10,110,D001,", ",oops,10,110,D001,")
        self.assertIn("oops", text); path.write_text(text)
        with self.assertRaisesRegex(RuntimeError, "Quality gate failed"):
            run(self.raw, self.output, synthetic=True)
        self.assertFalse((self.output / "latest.json").exists())

    def test_schema_drift_is_rejected(self):
        path = self.raw / "Transactions.csv"
        path.write_text(path.read_text().replace("ReceiptNumber", "Receipt Number", 1))
        with self.assertRaisesRegex(ValueError, "Unexpected header"):
            run(self.raw, self.output, synthetic=True)
        self.assertFalse((self.output / "latest.json").exists())

if __name__ == "__main__":
    unittest.main()
