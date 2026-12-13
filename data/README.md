# Data folder

Nothing here is committed. `python scripts/load_data.py` rebuilds it:

- `diabetes_readmission.zip` - the original UCI download (dataset 296, CC BY 4.0)
- `diabetic_data.csv` - the encounter table the SQL reads, exactly as shipped

The raw file is loaded untouched and all cleaning happens in `sql/01_clean.sql`, so
anyone reading the project can see and disagree with each decision:

- `?` is the file's missing marker (race, weight, payer_code, medical_specialty) and
  becomes NULL rather than a category.
- `discharge_disposition_id = 11` means the patient died. Those 1,642 encounters are
  flagged, not dropped, so the denominator can be chosen openly.
- `age` is a band such as `[70-80)`; the band is kept and a midpoint is added.

Size: 101,766 encounters, 50 columns, 19.2 MB.
