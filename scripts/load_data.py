"""Download the UCI diabetes readmission data.

Source: UCI Machine Learning Repository, dataset 296, CC BY 4.0
"Diabetes 130-US hospitals for years 1999-2008"
https://archive.ics.uci.edu/dataset/296/diabetes+130-us+hospitals+for+years+1999-2008
Strack, B. et al. (2014). Impact of HbA1c Measurement on Hospital Readmission Rates.
"""
import pathlib
import urllib.request
import zipfile

ROOT = pathlib.Path(__file__).resolve().parents[1]
DATA = ROOT / "data"
URL = ("https://archive.ics.uci.edu/static/public/296/"
       "diabetes+130-us+hospitals+for+years+1999-2008.zip")


def main() -> None:
    DATA.mkdir(exist_ok=True)
    zip_path = DATA / "diabetes_readmission.zip"
    if not zip_path.exists():
        print(f"downloading {URL}")
        urllib.request.urlretrieve(URL, zip_path)
    with zipfile.ZipFile(zip_path) as z:
        z.extractall(DATA)
    target = DATA / "diabetic_data.csv"
    print(f"{target} ready ({target.stat().st_size:,} bytes)")


if __name__ == "__main__":
    main()
