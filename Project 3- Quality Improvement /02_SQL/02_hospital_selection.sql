SELECT
    e.facility_id,
    e.hospital_name,
    CAST(e.numeric_score AS REAL) AS ed_minutes,
    CAST(e.national_benchmark AS REAL) AS national_minutes,
    CAST(e.state_benchmark AS REAL) AS state_minutes,

    CAST(e.numeric_score AS REAL) -
    CAST(e.national_benchmark AS REAL) AS ed_gap_minutes,

    CAST(l.numeric_score AS REAL) AS lwbs_pct,
    CAST(l.national_benchmark AS REAL) AS national_lwbs,
    CAST(l.state_benchmark AS REAL) AS state_lwbs,

    CAST(l.numeric_score AS REAL) -
    CAST(l.national_benchmark AS REAL) AS lwbs_gap_pp,

    v.ed_volume_category

FROM kpi_performance e

JOIN kpi_performance l
    ON e.facility_id = l.facility_id
    AND l.measure_id = 'OP_22'

JOIN ed_volume_comparison v
    ON e.facility_id = v.facility_id

WHERE e.measure_id = 'OP_18a'
    AND e.hospital_type = 'Acute Care Hospitals'
    AND e.facility_id <> '220175'
    AND e.data_status = 'Reported'
    AND l.data_status = 'Reported'

    AND CAST(e.numeric_score AS REAL) >
        CAST(e.national_benchmark AS REAL)

    AND CAST(e.numeric_score AS REAL) >
        CAST(e.state_benchmark AS REAL)

    AND CAST(l.numeric_score AS REAL) >
        CAST(l.national_benchmark AS REAL)

    AND v.ed_volume_category IN
        ('low', 'medium', 'high', 'very high')

ORDER BY ed_gap_minutes DESC,
         lwbs_gap_pp DESC,
         e.facility_id;