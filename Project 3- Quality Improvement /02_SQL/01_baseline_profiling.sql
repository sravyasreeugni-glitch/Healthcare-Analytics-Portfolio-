SELECT 'kpi_performance' AS table_name, COUNT(*) AS total_records
FROM kpi_performance

UNION ALL

SELECT 'ed_volume_comparison', COUNT(*)
FROM ed_volume_comparison

UNION ALL

SELECT 'hospital_summary', COUNT(*)
FROM hospital_summary

UNION ALL

SELECT 'kpi_rankings', COUNT(*)
FROM kpi_rankings;