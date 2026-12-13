-- The cleaning layer, and the three decisions that change the numbers:
--
-- 1. '?' is the file's missing marker, not a value. It appears in race, weight,
--    payer_code and medical_specialty. Leaving it as text quietly creates a
--    "?" category that ranks in every group-by, so it becomes NULL here.
-- 2. discharge_disposition_id = 11 means the patient died. A dead patient cannot
--    be readmitted, so keeping them drags the rate down for reasons that have
--    nothing to do with care. They are flagged, not silently dropped.
-- 3. age is a band ('[70-80)'), not a number. I keep the band and add its midpoint
--    so it can be ordered and averaged honestly.
CREATE OR REPLACE VIEW encounters AS
SELECT
    encounter_id,
    patient_nbr,
    CASE WHEN race = '?' THEN NULL ELSE race END                    AS race,
    gender,
    age,
    CASE age
        WHEN '[0-10)'   THEN 5   WHEN '[10-20)' THEN 15  WHEN '[20-30)' THEN 25
        WHEN '[30-40)'  THEN 35  WHEN '[40-50)' THEN 45  WHEN '[50-60)' THEN 55
        WHEN '[60-70)'  THEN 65  WHEN '[70-80)' THEN 75  WHEN '[80-90)' THEN 85
        WHEN '[90-100)' THEN 95
    END                                                              AS age_mid,
    time_in_hospital,
    number_outpatient,
    number_emergency,
    number_inpatient,
    number_diagnoses,
    num_lab_procedures,
    num_medications,
    CASE WHEN medical_specialty = '?' THEN NULL ELSE medical_specialty END AS medical_specialty,
    discharge_disposition_id,
    discharge_disposition_id = 11                                    AS died_in_hospital,
    insulin,
    change,
    diabetesMed,
    readmitted,
    readmitted = '<30'                                               AS readmit_30,
    readmitted IN ('<30', '>30')                                     AS readmit_any
FROM raw;
