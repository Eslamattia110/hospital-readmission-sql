-- How concentrated is the repeat business? If a small group of patients produces
-- most of the encounters, the operational answer is a small list of names, not a
-- new triage model.
WITH per_patient AS (
    SELECT patient_nbr,
           COUNT(*)                                   AS encounters,
           SUM(CASE WHEN readmit_30 THEN 1 ELSE 0 END) AS readmits
    FROM encounters
    GROUP BY 1
)
SELECT
    CASE WHEN encounters = 1 THEN '1'
         WHEN encounters = 2 THEN '2'
         WHEN encounters <= 4 THEN '3-4'
         WHEN encounters <= 9 THEN '5-9'
         ELSE '10+' END                                          AS encounters_per_patient,
    COUNT(*)                                                     AS patients,
    SUM(encounters)                                              AS encounters,
    ROUND(100.0 * SUM(encounters) / (SELECT COUNT(*) FROM encounters), 1) AS share_of_encounters_pct,
    SUM(readmits)                                                AS readmits_30d
FROM per_patient
GROUP BY 1
ORDER BY MIN(encounters);
