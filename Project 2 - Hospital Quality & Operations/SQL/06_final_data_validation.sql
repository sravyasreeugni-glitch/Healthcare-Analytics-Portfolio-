-- DQ01: Validate hospital-KPI record uniqueness

SELECT
    facility_id,
    measure_id,
    start_date,
    end_date,
    COUNT(*) AS duplicate_count

FROM vw_ma_kpi_classification

GROUP BY
    facility_id,
    measure_id,
    start_date,
    end_date

HAVING COUNT(*) > 1;

-- DQ02: Validate adjusted national benchmark gaps

SELECT
    facility_id,
    kpi_name,
    numeric_score,
    national_benchmark,
    performance_direction,
    adjusted_national_gap

FROM vw_ma_kpi_classification

WHERE numeric_score IS NOT NULL
AND national_benchmark IS NOT NULL

AND (
    adjusted_national_gap IS NULL

    OR ABS(
        adjusted_national_gap -
        CASE
            WHEN performance_direction = 'Lower is Better'
                THEN national_benchmark - numeric_score

            WHEN performance_direction = 'Higher is Better'
                THEN numeric_score - national_benchmark
        END
    ) > 0.0001
);

-- DQ03: Validate adjusted state benchmark gaps

SELECT
    facility_id,
    kpi_name,
    numeric_score,
    state_benchmark,
    performance_direction,
    adjusted_state_gap

FROM vw_ma_kpi_classification

WHERE (
    numeric_score IS NOT NULL
    AND state_benchmark IS NOT NULL

    AND (
        adjusted_state_gap IS NULL

        OR ABS(
            adjusted_state_gap -
            CASE
                WHEN performance_direction = 'Lower is Better'
                    THEN state_benchmark - numeric_score

                WHEN performance_direction = 'Higher is Better'
                    THEN numeric_score - state_benchmark
            END
        ) > 0.0001
    )
)

OR (
    (numeric_score IS NULL OR state_benchmark IS NULL)
    AND adjusted_state_gap IS NOT NULL
);

-- DQ04: Validate national performance classification

SELECT
    facility_id,
    kpi_name,
    numeric_score,
    national_benchmark,
    adjusted_national_gap,
    national_performance_status

FROM vw_ma_kpi_classification

WHERE national_performance_status IS NOT (
    CASE
        WHEN numeric_score IS NULL
            THEN 'Score Unavailable'

        WHEN national_benchmark IS NULL
            THEN 'Benchmark Unavailable'

        WHEN adjusted_national_gap > 0
            THEN 'Favorable'

        WHEN adjusted_national_gap < 0
            THEN 'Unfavorable'

        WHEN adjusted_national_gap = 0
            THEN 'At Benchmark'

        ELSE 'Review Required'
    END
);

-- DQ05: Validate KPI score ranges

SELECT
    facility_id,
    hospital_name,
    kpi_name,
    unit,
    numeric_score

FROM vw_ma_kpi_classification

WHERE numeric_score IS NOT NULL

AND (
    (unit = 'Percentage'
        AND (numeric_score < 0
        OR numeric_score > 100))

    OR

    (unit = 'Minutes'
        AND numeric_score <= 0)

    OR

    (unit = 'Ratio'
        AND numeric_score < 0)

    OR

    (unit = 'Composite Score'
        AND numeric_score < 0)
);

-- DQ06: Validate missing-score handling

SELECT
    facility_id,
    hospital_name,
    kpi_name,
    raw_score,
    numeric_score,
    data_status

FROM vw_ma_kpi_classification

WHERE
    (data_status = 'Reported'
        AND numeric_score IS NULL)

    OR

    (data_status <> 'Reported'
        AND numeric_score IS NOT NULL)

    OR

    (TRIM(raw_score) = 'Not Available'
        AND numeric_score IS NOT NULL);

-- DQ07: Validate benchmark reporting period alignment

SELECT
    p.facility_id,
    p.kpi_name,
    p.start_date,
    p.end_date,
    p.national_benchmark

FROM vw_ma_kpi_classification p

WHERE p.national_benchmark IS NOT NULL

AND NOT EXISTS (

    SELECT 1

    FROM fact_benchmark b

    WHERE b.measure_id = p.measure_id
    AND b.measure_category = p.measure_category
    AND b.benchmark_level = 'National'
    AND b.geography = 'US'
    AND b.start_date = p.start_date
    AND b.end_date = p.end_date
    AND b.numeric_score = p.national_benchmark
);

-- DQ08: Validate state benchmark period alignment

SELECT
    p.facility_id,
    p.kpi_name,
    p.start_date,
    p.end_date,
    p.state_benchmark

FROM vw_ma_kpi_classification p

WHERE p.state_benchmark IS NOT NULL

AND NOT EXISTS (

    SELECT 1

    FROM fact_benchmark b

    WHERE b.measure_id = p.measure_id
    AND b.measure_category = p.measure_category
    AND b.benchmark_level = 'State'
    AND b.geography = 'MA'
    AND b.start_date = p.start_date
    AND b.end_date = p.end_date
    AND b.numeric_score = p.state_benchmark
);


-- DQ09: Validate hospital-level reporting reconciliation

SELECT
    facility_id,
    hospital_name,
    selected_kpi_count,
    existing_kpi_records,
    reported_kpis,
    unavailable_kpis,
    absent_kpi_records

FROM vw_ma_hospital_kpi_summary

WHERE selected_kpi_count <>
    reported_kpis + unavailable_kpis + absent_kpi_records

OR existing_kpi_records <>
    reported_kpis + unavailable_kpis

OR absent_kpi_records < 0

OR reporting_coverage_pct NOT BETWEEN 0 AND 100

OR portfolio_coverage_pct NOT BETWEEN 0 AND 100;

-- DQ10: Validate missing-data explanation completeness

SELECT
    facility_id,
    measure_id,
    start_date,
    end_date,
    COUNT(*) AS record_count,
    COUNT(footnote_description) AS documented_reasons

FROM vw_ma_kpi_missing_explanations

GROUP BY
    facility_id,
    measure_id,
    start_date,
    end_date

HAVING COUNT(*) <> 1
    OR COUNT(footnote_description) <> 1;



