"""Run from the project root: python run_pipeline.py [--demo]."""
import argparse
import logging
import tempfile
from pathlib import Path
from src.pipeline import ROOT, demo_data, run

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--raw-dir", type=Path, default=ROOT / "data" / "raw")
    parser.add_argument("--output-dir", type=Path, default=None)
    parser.add_argument("--demo", action="store_true", help="Run the pipeline with generated synthetic test data")
    args = parser.parse_args()
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
    output = args.output_dir or ROOT / "artifacts" / ("demo" if args.demo else "real")
    if args.demo:
        with tempfile.TemporaryDirectory() as tmp:
            raw = Path(tmp); demo_data(raw); run(raw, output, synthetic=True)
    else:
        run(args.raw_dir, output)

if __name__ == "__main__":
    main()
