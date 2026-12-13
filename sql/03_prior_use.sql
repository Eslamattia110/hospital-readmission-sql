-- The signal a discharge nurse already has on the screen: how much this patient
-- used the hospital before. number_inpatient counts inpatient visits in the year
-- before this encounter, so it is known before the discharge decision is made.
SELECT
    CASE WHEN number_inpatient >= 4 THEN '4+'
         ELSE CAST(number_inpatient AS VARCHAR) END              AS prior_inpatient_visits,
    COUNT(*)                                                     AS encounters,
    SUM(CASE WHEN readmit_30 THEN 1 ELSE 0 END)                  AS readmitted_30d,
    ROUND(100.0 * SUM(CASE WHEN readmit_30 THEN 1 ELSE 0 END) / COUNT(*), 1) AS rate_pct
FROM encounters
WHERE NOT died_in_hospital
GROUP BY 1
ORDER BY MIN(number_inpatient);
