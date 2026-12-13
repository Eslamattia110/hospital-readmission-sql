"""Turn the result CSVs into the markdown tables used in the README.

Kept separate so the README numbers are generated from results/ rather than typed by
hand. Run after scripts/run_queries.py.
"""
import pathlib

import pandas as pd

ROOT = pathlib.Path(__file__).resolve().parents[1]
RESULTS = ROOT / "results"


def table(name: str) -> str:
    df = pd.read_csv(RESULTS / name)
    return df.to_markdown(index=False)


if __name__ == "__main__":
    for f in sorted(RESULTS.glob("*.csv")):
        print(f"\n## {f.stem}\n")
        print(table(f.name))
