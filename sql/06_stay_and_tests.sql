-- Does a longer, more investigated stay predict a return? If it does, the readmission
-- is a symptom of how sick the patient was, not of the discharge process, and that
-- changes what the intervention should be.
SELECT
    CASE WHEN time_in_hospital <= 2 THEN '1-2 days'
         WHEN time_in_hospital <= 4 THEN '3-4 days'
         WHEN time_in_hospital <= 7 THEN '5-7 days'
         ELSE '8+ days' END                                    AS stay_length,
    COUNT(*)                                                   AS encounters,
    ROUND(AVG(num_lab_procedures), 1)                          AS avg_lab_procedures,
    ROUND(AVG(num_medications), 1)                             AS avg_medications,
    ROUND(100.0 * SUM(CASE WHEN readmit_30 THEN 1 ELSE 0 END) / COUNT(*), 1) AS rate_pct
FROM encounters
WHERE NOT died_in_hospital
GROUP BY 1
ORDER BY MIN(time_in_hospital);
