-- Load the raw file exactly as shipped. Nothing is cleaned here, on purpose:
-- every cleaning decision is visible in 01_clean.sql so a reader can disagree with it.
CREATE OR REPLACE VIEW raw AS
SELECT *
FROM read_csv_auto('data/diabetic_data.csv', header = true, sample_size = -1);
