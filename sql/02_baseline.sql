-- The headline number, stated three ways because they are not the same number:
--   a) every encounter in the file
--   b) encounters where the patient was alive at discharge (the honest denominator)
--   c) encounters that are not the patient's last one in the file
--
-- (c) is the trap in this dataset. The file is a snapshot: the final encounter of
-- every patient has no later row to readmit them, so it can never be counted as a
-- readmission even if the patient came back after the data was cut. Any rate that
-- ignores that is slightly too low.
WITH ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY patient_nbr ORDER BY encounter_id DESC) AS rn
    FROM encounters
)
SELECT
    'all encounters'                                        AS population,
    COUNT(*)                                                AS encounters,
    SUM(CASE WHEN readmit_30 THEN 1 ELSE 0 END)             AS readmitted_30d,
    ROUND(100.0 * SUM(CASE WHEN readmit_30 THEN 1 ELSE 0 END) / COUNT(*), 2) AS rate_pct
FROM ranked
UNION ALL
SELECT 'alive at discharge', COUNT(*),
       SUM(CASE WHEN readmit_30 THEN 1 ELSE 0 END),
       ROUND(100.0 * SUM(CASE WHEN readmit_30 THEN 1 ELSE 0 END) / COUNT(*), 2)
FROM ranked WHERE NOT died_in_hospital
UNION ALL
SELECT 'not the last encounter', COUNT(*),
       SUM(CASE WHEN readmit_30 THEN 1 ELSE 0 END),
       ROUND(100.0 * SUM(CASE WHEN readmit_30 THEN 1 ELSE 0 END) / COUNT(*), 2)
FROM ranked WHERE rn > 1;
