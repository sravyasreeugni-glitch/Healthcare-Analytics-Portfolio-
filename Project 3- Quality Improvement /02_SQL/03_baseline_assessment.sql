-- 4.1 Hospital Baseline Performance and Gap Analysis
SELECT
    facility_id,
    hospital_name,
    measure_id,
    CAST(numeric_score AS REAL) AS baseline_value,
    CAST(national_benchmark AS REAL) AS national_benchmark,
    CAST(state_benchmark AS REAL) AS state_benchmark,

    ROUND(numeric_score - national_benchmark, 2)
        AS national_gap,

    ROUND(numeric_score - state_benchmark, 2)
        AS state_gap,

    ROUND(100.0 * (numeric_score - national_benchmark)
        / NULLIF(national_benchmark, 0), 2)
        AS national_gap_pct,

    ROUND(100.0 * (numeric_score - state_benchmark)
        / NULLIF(state_benchmark, 0), 2)
        AS state_gap_pct

FROM kpi_performance
WHERE facility_id = '220163'
    AND measure_id IN ('OP_18a', 'OP_22')
    AND data_status = 'Reported';
	
	---4.2 ED Volume-Specific Benchmarking
	
	SELECT *
FROM ed_volume_comparison
WHERE facility_id = '220163';
	
	
	