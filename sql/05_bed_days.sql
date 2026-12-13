-- The number that makes it a hospital problem and not a chart: bed days.
-- 30-day readmissions are not just extra visits, they are beds that were already
-- promised to somebody else.
SELECT
    readmitted,
    COUNT(*)                                              AS encounters,
    SUM(time_in_hospital)                                 AS bed_days,
    ROUND(100.0 * SUM(time_in_hospital)
          / (SELECT SUM(time_in_hospital) FROM encounters), 1) AS share_of_bed_days_pct,
    ROUND(AVG(time_in_hospital), 2)                       AS avg_stay_days
FROM encounters
GROUP BY 1
ORDER BY bed_days DESC;
