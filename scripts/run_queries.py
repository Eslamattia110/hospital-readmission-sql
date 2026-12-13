"""Run every query in sql/ against DuckDB and write results/*.csv.

The files run in order: 00 and 01 build the raw view and the clean view, 02 onwards
are the questions. Each result is printed and saved so the README numbers can be
checked against the query that produced them.
"""
import pathlib

import duckdb

ROOT = pathlib.Path(__file__).resolve().parents[1]
SQL = ROOT / "sql"
RESULTS = ROOT / "results"
RESULTS.mkdir(exist_ok=True)


def main() -> None:
    con = duckdb.connect()
    con.execute(f"SET file_search_path = '{ROOT.as_posix()}'")
    for path in sorted(SQL.glob("*.sql")):
        sql = path.read_text()
        if path.name[:2] in {"00", "01"}:
            con.execute(sql)
            print(f"{path.name}: view built")
            continue
        df = con.execute(sql).df()
        out = RESULTS / (path.stem + ".csv")
        df.to_csv(out, index=False)
        print(f"\n== {path.name} -> {out.name}")
        print(df.to_string(index=False))


if __name__ == "__main__":
    main()
