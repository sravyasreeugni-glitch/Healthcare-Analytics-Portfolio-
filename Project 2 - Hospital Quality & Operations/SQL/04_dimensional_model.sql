-- Task 3.1: Create hospital dimension

CREATE TABLE dim_hospital (
    facility_id TEXT PRIMARY KEY NOT NULL,
    hospital_name TEXT,
    address TEXT,
    city TEXT,
    state TEXT,
    zip_code TEXT,
    county TEXT,
    telephone_number TEXT,
    hospital_type TEXT,
    hospital_ownership TEXT,
    emergency_services TEXT,
    overall_rating INTEGER,
    overall_rating_footnote TEXT
);

INSERT INTO dim_hospital
SELECT
    CASE
        WHEN CAST("Facility ID" AS TEXT)
             GLOB '[0-9][0-9][0-9][0-9][0-9]F'
        THEN CAST("Facility ID" AS TEXT)
        ELSE PRINTF('%06d', "Facility ID")
    END AS facility_id,

    TRIM("Facility Name"),
    TRIM("Address"),
    TRIM("City/Town"),
    UPPER(TRIM("State")),
    PRINTF('%05d', "ZIP Code"),
    TRIM("County/Parish"),
    TRIM("Telephone Number"),
    TRIM("Hospital Type"),
    TRIM("Hospital Ownership"),
    TRIM("Emergency Services"),

    CASE
        WHEN TRIM(CAST("Hospital overall rating" AS TEXT))
             IN ('1', '2', '3', '4', '5')
        THEN CAST("Hospital overall rating" AS INTEGER)
        ELSE NULL
    END AS overall_rating,

    "Hospital overall rating footnote"

FROM raw_hospitals;


-- Validate hospital dimension



SELECT
    COUNT(*) AS total_hospitals,
    COUNT(DISTINCT facility_id) AS unique_hospitals,

    SUM(CASE
        WHEN state = 'MA' THEN 1 ELSE 0
    END) AS massachusetts_hospitals,

    SUM(CASE
        WHEN LENGTH(facility_id) <> 6
        THEN 1 ELSE 0
    END) AS invalid_facility_ids,

    SUM(CASE
        WHEN LENGTH(zip_code) <> 5
        THEN 1 ELSE 0
    END) AS invalid_zip_codes

FROM dim_hospital;


-- Task 3.2: Measure dimension profiling

WITH all_measures AS (
    SELECT
        'Readmissions' AS measure_category,
        "Measure ID" AS measure_id,
        "Measure Name" AS measure_name
    FROM raw_readmissions

    UNION ALL

    SELECT
        'Timely Care',
        "Measure ID",
        "Measure Name"
    FROM raw_timely_care

    UNION ALL

    SELECT
        'Patient Experience',
        "HCAHPS Measure ID",
        "HCAHPS Question"
    FROM raw_hcahps

    UNION ALL

    SELECT
        'Healthcare-Associated Infections',
        "Measure ID",
        "Measure Name"
    FROM raw_infections

    UNION ALL

    SELECT
        'Complications and Mortality',
        "Measure ID",
        "Measure Name"
    FROM raw_complications
)
SELECT
    measure_category,
    COUNT(DISTINCT measure_id) AS unique_measures,
    COUNT(DISTINCT measure_name) AS unique_measure_names,
    SUM(CASE
        WHEN measure_id IS NULL
          OR TRIM(measure_id) = ''
        THEN 1 ELSE 0
    END) AS missing_measure_ids
FROM all_measures
GROUP BY measure_category
ORDER BY measure_category;

-- Validate measure ID and measure name consistency

WITH all_measures AS (
    SELECT
        'Readmissions' AS measure_category,
        "Measure ID" AS measure_id,
        "Measure Name" AS measure_name
    FROM raw_readmissions

    UNION ALL

    SELECT
        'Timely Care',
        "Measure ID",
        "Measure Name"
    FROM raw_timely_care

    UNION ALL

    SELECT
        'Patient Experience',
        "HCAHPS Measure ID",
        "HCAHPS Question"
    FROM raw_hcahps

    UNION ALL

    SELECT
        'Healthcare-Associated Infections',
        "Measure ID",
        "Measure Name"
    FROM raw_infections

    UNION ALL

    SELECT
        'Complications and Mortality',
        "Measure ID",
        "Measure Name"
    FROM raw_complications
)
SELECT
    measure_category,
    measure_id,
    COUNT(DISTINCT measure_name) AS name_count
FROM all_measures
GROUP BY measure_category, measure_id
HAVING COUNT(DISTINCT measure_name) <> 1
    OR SUM(CASE
        WHEN measure_name IS NULL
          OR TRIM(measure_name) = ''
        THEN 1 ELSE 0
    END) > 0;


-- Create measure dimension

CREATE TABLE dim_measure (
    measure_key TEXT PRIMARY KEY NOT NULL,
    measure_id TEXT NOT NULL,
    measure_name TEXT NOT NULL,
    measure_category TEXT NOT NULL,
    UNIQUE (measure_category, measure_id)
);

WITH all_measures AS (
    SELECT
        'Readmissions' AS measure_category,
        "Measure ID" AS measure_id,
        "Measure Name" AS measure_name
    FROM raw_readmissions

    UNION ALL

    SELECT
        'Timely Care',
        "Measure ID",
        "Measure Name"
    FROM raw_timely_care

    UNION ALL

    SELECT
        'Patient Experience',
        "HCAHPS Measure ID",
        "HCAHPS Question"
    FROM raw_hcahps

    UNION ALL

    SELECT
        'Healthcare-Associated Infections',
        "Measure ID",
        "Measure Name"
    FROM raw_infections

    UNION ALL

    SELECT
        'Complications and Mortality',
        "Measure ID",
        "Measure Name"
    FROM raw_complications
)
INSERT INTO dim_measure (
    measure_key,
    measure_id,
    measure_name,
    measure_category
)
SELECT DISTINCT
    measure_category || '|' || measure_id,
    measure_id,
    measure_name,
    measure_category
FROM all_measures;

-- Validate measure dimension

SELECT
    COUNT(*) AS total_measures,
    COUNT(DISTINCT measure_key) AS unique_measure_keys,
    COUNT(DISTINCT measure_category) AS total_categories,
    SUM(CASE
        WHEN measure_name IS NULL
          OR TRIM(measure_name) = ''
        THEN 1 ELSE 0
    END) AS missing_measure_names
FROM dim_measure;

-- Task 3.3: Create performance fact table

CREATE TABLE fact_performance (
    performance_id INTEGER PRIMARY KEY,

    facility_id TEXT NOT NULL,
    measure_key TEXT NOT NULL,

    start_date TEXT NOT NULL,
    end_date TEXT NOT NULL,

    raw_score TEXT,
    numeric_score REAL,
    categorical_score TEXT,
    data_status TEXT NOT NULL,

    denominator REAL,
    sample_size INTEGER,

    lower_estimate REAL,
    higher_estimate REAL,

    compared_to_national TEXT,

    completed_surveys INTEGER,
    survey_response_rate REAL,
    star_rating INTEGER,
    linear_mean REAL,

    footnote TEXT,
    source_table TEXT NOT NULL,

    FOREIGN KEY (facility_id)
        REFERENCES dim_hospital(facility_id),

    FOREIGN KEY (measure_key)
        REFERENCES dim_measure(measure_key),

    UNIQUE (
        facility_id,
        measure_key,
        start_date,
        end_date
    )
);

-- Load readmission records into fact_performance

INSERT INTO fact_performance (
    facility_id,
    measure_key,
    start_date,
    end_date,
    raw_score,
    numeric_score,
    data_status,
    denominator,
    lower_estimate,
    higher_estimate,
    compared_to_national,
    footnote,
    source_table
)
SELECT
    CASE
        WHEN CAST("Facility ID" AS TEXT)
             GLOB '[0-9][0-9][0-9][0-9][0-9]F'
        THEN CAST("Facility ID" AS TEXT)
        ELSE PRINTF('%06d', "Facility ID")
    END,

    'Readmissions|' || "Measure ID",

    SUBSTR("Start Date", 7, 4) || '-' ||
    SUBSTR("Start Date", 1, 2) || '-' ||
    SUBSTR("Start Date", 4, 2),

    SUBSTR("End Date", 7, 4) || '-' ||
    SUBSTR("End Date", 1, 2) || '-' ||
    SUBSTR("End Date", 4, 2),

    CAST("Score" AS TEXT),

    CASE
        WHEN LOWER(TRIM("Score")) IN
             ('not available', 'not applicable', '')
        THEN NULL
        ELSE CAST("Score" AS REAL)
    END,

    CASE
        WHEN "Score" IS NULL OR TRIM("Score") = ''
        THEN 'Missing'
        WHEN LOWER(TRIM("Score")) = 'not available'
        THEN 'Unavailable'
        WHEN LOWER(TRIM("Score")) = 'not applicable'
        THEN 'Not Applicable'
        ELSE 'Reported'
    END,

    CASE
        WHEN LOWER(TRIM("Denominator")) IN
             ('not available', 'not applicable', '')
        THEN NULL
        ELSE CAST("Denominator" AS REAL)
    END,

    CASE
        WHEN LOWER(TRIM("Lower Estimate")) IN
             ('not available', 'not applicable', '')
        THEN NULL
        ELSE CAST("Lower Estimate" AS REAL)
    END,

    CASE
        WHEN LOWER(TRIM("Higher Estimate")) IN
             ('not available', 'not applicable', '')
        THEN NULL
        ELSE CAST("Higher Estimate" AS REAL)
    END,

    "Compared to National",
    "Footnote",
    'raw_readmissions'

FROM raw_readmissions;

-- Validate readmission fact records

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT facility_id) AS unique_hospitals,
    COUNT(DISTINCT measure_key) AS unique_measures,

    SUM(CASE
        WHEN data_status = 'Reported'
        THEN 1 ELSE 0
    END) AS reported_records,

    SUM(CASE
        WHEN numeric_score IS NULL
        THEN 1 ELSE 0
    END) AS missing_scores,

    SUM(CASE
        WHEN numeric_score = 0
        THEN 1 ELSE 0
    END) AS zero_scores

FROM fact_performance
WHERE source_table = 'raw_readmissions';


-- Load Timely Care records into fact_performance

INSERT INTO fact_performance (
    facility_id,
    measure_key,
    start_date,
    end_date,
    raw_score,
    numeric_score,
    categorical_score,
    data_status,
    sample_size,
    footnote,
    source_table
)
SELECT
    CASE
        WHEN CAST("Facility ID" AS TEXT)
             GLOB '[0-9][0-9][0-9][0-9][0-9]F'
        THEN CAST("Facility ID" AS TEXT)
        ELSE PRINTF('%06d', "Facility ID")
    END,

    'Timely Care|' || "Measure ID",

    SUBSTR("Start Date", 7, 4) || '-' ||
    SUBSTR("Start Date", 1, 2) || '-' ||
    SUBSTR("Start Date", 4, 2),

    SUBSTR("End Date", 7, 4) || '-' ||
    SUBSTR("End Date", 1, 2) || '-' ||
    SUBSTR("End Date", 4, 2),

    CAST("Score" AS TEXT),

    CASE
        WHEN LOWER(TRIM("Score")) IN (
            'not available', 'not applicable', '',
            'low', 'medium', 'high', 'very high'
        )
        THEN NULL
        ELSE CAST("Score" AS REAL)
    END,

    CASE
        WHEN "Measure ID" = 'EDV'
         AND LOWER(TRIM("Score")) IN (
             'low', 'medium', 'high', 'very high'
         )
        THEN LOWER(TRIM("Score"))
        ELSE NULL
    END,

    CASE
        WHEN "Score" IS NULL OR TRIM("Score") = ''
        THEN 'Missing'
        WHEN LOWER(TRIM("Score")) = 'not available'
        THEN 'Unavailable'
        WHEN LOWER(TRIM("Score")) = 'not applicable'
        THEN 'Not Applicable'
        ELSE 'Reported'
    END,

    CASE
        WHEN LOWER(TRIM("Sample")) IN (
            'not available', 'not applicable', ''
        )
        THEN NULL
        ELSE CAST("Sample" AS INTEGER)
    END,

    "Footnote",
    'raw_timely_care'

FROM raw_timely_care;

-- Validate Timely Care fact records

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT facility_id) AS unique_hospitals,
    COUNT(DISTINCT measure_key) AS unique_measures,

    COUNT(numeric_score) AS numeric_records,

    COUNT(categorical_score) AS categorical_records,

    SUM(CASE
        WHEN data_status = 'Reported'
        THEN 1 ELSE 0
    END) AS reported_records,

    SUM(CASE
        WHEN numeric_score IS NULL
         AND categorical_score IS NULL
        THEN 1 ELSE 0
    END) AS missing_scores

FROM fact_performance
WHERE source_table = 'raw_timely_care';
-- Load HCAHPS records into fact_performance

WITH prepared AS (
    SELECT *,
        CASE
            WHEN "HCAHPS Measure ID" = 'H_STAR_RATING'
            THEN CAST("Patient Survey Star Rating" AS TEXT)
            ELSE CAST("HCAHPS Answer Percent" AS TEXT)
        END AS selected_score
    FROM raw_hcahps
)
INSERT INTO fact_performance (
    facility_id,
    measure_key,
    start_date,
    end_date,
    raw_score,
    numeric_score,
    data_status,
    completed_surveys,
    survey_response_rate,
    star_rating,
    linear_mean,
    footnote,
    source_table
)
SELECT
    CASE
        WHEN CAST("Facility ID" AS TEXT)
             GLOB '[0-9][0-9][0-9][0-9][0-9]F'
        THEN CAST("Facility ID" AS TEXT)
        ELSE PRINTF('%06d', "Facility ID")
    END,

    'Patient Experience|' || "HCAHPS Measure ID",

    SUBSTR("Start Date", 7, 4) || '-' ||
    SUBSTR("Start Date", 1, 2) || '-' ||
    SUBSTR("Start Date", 4, 2),

    SUBSTR("End Date", 7, 4) || '-' ||
    SUBSTR("End Date", 1, 2) || '-' ||
    SUBSTR("End Date", 4, 2),

    selected_score,

    CASE
        WHEN LOWER(TRIM(selected_score)) IN (
            'not available', 'not applicable', ''
        )
        THEN NULL
        ELSE CAST(selected_score AS REAL)
    END,

    CASE
        WHEN selected_score IS NULL
          OR TRIM(selected_score) = ''
        THEN 'Missing'
        WHEN LOWER(TRIM(selected_score)) = 'not available'
        THEN 'Unavailable'
        WHEN LOWER(TRIM(selected_score)) = 'not applicable'
        THEN 'Not Applicable'
        ELSE 'Reported'
    END,

    CASE
        WHEN LOWER(TRIM("Number of Completed Surveys"))
             IN ('not available', 'not applicable', '')
        THEN NULL
        ELSE CAST("Number of Completed Surveys" AS INTEGER)
    END,

    CASE
        WHEN LOWER(TRIM("Survey Response Rate Percent"))
             IN ('not available', 'not applicable', '')
        THEN NULL
        ELSE CAST("Survey Response Rate Percent" AS REAL)
    END,

    CASE
        WHEN LOWER(TRIM("Patient Survey Star Rating"))
             IN ('not available', 'not applicable', '')
        THEN NULL
        ELSE CAST("Patient Survey Star Rating" AS INTEGER)
    END,

    CASE
        WHEN LOWER(TRIM("HCAHPS Linear Mean Value"))
             IN ('not available', 'not applicable', '')
        THEN NULL
        ELSE CAST("HCAHPS Linear Mean Value" AS REAL)
    END,

    CASE
        WHEN "HCAHPS Measure ID" = 'H_STAR_RATING'
        THEN "Patient Survey Star Rating Footnote"
        ELSE "HCAHPS Answer Percent Footnote"
    END,

    'raw_hcahps'

FROM prepared;

-- Validate HCAHPS fact records

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT facility_id) AS unique_hospitals,
    COUNT(DISTINCT measure_key) AS unique_measures,

    COUNT(numeric_score) AS numeric_records,
    COUNT(star_rating) AS star_rating_records,
    COUNT(completed_surveys) AS survey_count_records,
    COUNT(linear_mean) AS linear_mean_records,

    SUM(CASE
        WHEN data_status = 'Reported'
        THEN 1 ELSE 0
    END) AS reported_records,

    SUM(CASE
        WHEN numeric_score IS NULL
        THEN 1 ELSE 0
    END) AS missing_scores

FROM fact_performance
WHERE source_table = 'raw_hcahps';


-- Load infection records into fact_performance

INSERT INTO fact_performance (
    facility_id,
    measure_key,
    start_date,
    end_date,
    raw_score,
    numeric_score,
    data_status,
    compared_to_national,
    footnote,
    source_table
)
SELECT
    CASE
        WHEN CAST("Facility ID" AS TEXT)
             GLOB '[0-9][0-9][0-9][0-9][0-9]F'
        THEN CAST("Facility ID" AS TEXT)
        ELSE PRINTF('%06d', "Facility ID")
    END,

    'Healthcare-Associated Infections|' || "Measure ID",

    SUBSTR("Start Date", 7, 4) || '-' ||
    SUBSTR("Start Date", 1, 2) || '-' ||
    SUBSTR("Start Date", 4, 2),

    SUBSTR("End Date", 7, 4) || '-' ||
    SUBSTR("End Date", 1, 2) || '-' ||
    SUBSTR("End Date", 4, 2),

    CAST("Score" AS TEXT),

    CASE
        WHEN LOWER(TRIM("Score")) IN (
            'not available', 'not applicable', ''
        )
        THEN NULL
        ELSE CAST("Score" AS REAL)
    END,

    CASE
        WHEN "Score" IS NULL OR TRIM("Score") = ''
        THEN 'Missing'
        WHEN LOWER(TRIM("Score")) = 'not available'
        THEN 'Unavailable'
        WHEN LOWER(TRIM("Score")) = 'not applicable'
        THEN 'Not Applicable'
        ELSE 'Reported'
    END,

    "Compared to National",
    "Footnote",
    'raw_infections'

FROM raw_infections;

-- Validate infection fact records

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT facility_id) AS unique_hospitals,
    COUNT(DISTINCT measure_key) AS unique_measures,

    COUNT(numeric_score) AS numeric_records,

    SUM(CASE
        WHEN data_status = 'Reported'
        THEN 1 ELSE 0
    END) AS reported_records,

    SUM(CASE
        WHEN numeric_score IS NULL
        THEN 1 ELSE 0
    END) AS missing_scores,

    SUM(CASE
        WHEN numeric_score = 0
        THEN 1 ELSE 0
    END) AS zero_scores

FROM fact_performance
WHERE source_table = 'raw_infections';

-- Load complications and mortality records

INSERT INTO fact_performance (
    facility_id,
    measure_key,
    start_date,
    end_date,
    raw_score,
    numeric_score,
    data_status,
    denominator,
    lower_estimate,
    higher_estimate,
    compared_to_national,
    footnote,
    source_table
)
SELECT
    CASE
        WHEN CAST("Facility ID" AS TEXT)
             GLOB '[0-9][0-9][0-9][0-9][0-9]F'
        THEN CAST("Facility ID" AS TEXT)
        ELSE PRINTF('%06d', "Facility ID")
    END,

    'Complications and Mortality|' || "Measure ID",

    SUBSTR("Start Date", 7, 4) || '-' ||
    SUBSTR("Start Date", 1, 2) || '-' ||
    SUBSTR("Start Date", 4, 2),

    SUBSTR("End Date", 7, 4) || '-' ||
    SUBSTR("End Date", 1, 2) || '-' ||
    SUBSTR("End Date", 4, 2),

    CAST("Score" AS TEXT),

    CASE
        WHEN LOWER(TRIM("Score")) IN (
            'not available', 'not applicable', ''
        )
        THEN NULL
        ELSE CAST("Score" AS REAL)
    END,

    CASE
        WHEN "Score" IS NULL OR TRIM("Score") = ''
        THEN 'Missing'
        WHEN LOWER(TRIM("Score")) = 'not available'
        THEN 'Unavailable'
        WHEN LOWER(TRIM("Score")) = 'not applicable'
        THEN 'Not Applicable'
        ELSE 'Reported'
    END,

    CASE
        WHEN LOWER(TRIM("Denominator")) IN (
            'not available', 'not applicable', ''
        )
        THEN NULL
        ELSE CAST("Denominator" AS REAL)
    END,

    CASE
        WHEN LOWER(TRIM("Lower Estimate")) IN (
            'not available', 'not applicable', ''
        )
        THEN NULL
        ELSE CAST("Lower Estimate" AS REAL)
    END,

    CASE
        WHEN LOWER(TRIM("Higher Estimate")) IN (
            'not available', 'not applicable', ''
        )
        THEN NULL
        ELSE CAST("Higher Estimate" AS REAL)
    END,

    "Compared to National",
    "Footnote",
    'raw_complications'

FROM raw_complications;

-- Validate complications and mortality fact records

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT facility_id) AS unique_hospitals,
    COUNT(DISTINCT measure_key) AS unique_measures,

    COUNT(numeric_score) AS numeric_records,

    SUM(CASE
        WHEN data_status = 'Reported'
        THEN 1 ELSE 0
    END) AS reported_records,

    SUM(CASE
        WHEN numeric_score IS NULL
        THEN 1 ELSE 0
    END) AS missing_scores,

    SUM(CASE
        WHEN numeric_score = 0
        THEN 1 ELSE 0
    END) AS zero_scores

FROM fact_performance
WHERE source_table = 'raw_complications';


-- Consolidated performance fact table validation

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT facility_id) AS unique_hospitals,
    COUNT(DISTINCT measure_key) AS unique_measures,

    COUNT(numeric_score) AS numeric_records,
    COUNT(categorical_score) AS categorical_records,

    SUM(CASE
        WHEN data_status = 'Reported'
        THEN 1 ELSE 0
    END) AS reported_records,

    SUM(CASE
        WHEN numeric_score IS NULL
         AND categorical_score IS NULL
        THEN 1 ELSE 0
    END) AS missing_scores,

    SUM(CASE
        WHEN data_status = 'Reported'
         AND numeric_score IS NULL
         AND categorical_score IS NULL
        THEN 1 ELSE 0
    END) AS inconsistent_reported_records,

    SUM(CASE
        WHEN data_status <> 'Reported'
         AND (numeric_score IS NOT NULL
           OR categorical_score IS NOT NULL)
        THEN 1 ELSE 0
    END) AS inconsistent_missing_records,

    SUM(CASE
        WHEN numeric_score IS NOT NULL
         AND categorical_score IS NOT NULL
        THEN 1 ELSE 0
    END) AS conflicting_scores

FROM fact_performance;

-- Validate performance fact table relationships

SELECT
    COUNT(*) AS total_records,

    SUM(CASE
        WHEN h.facility_id IS NULL
        THEN 1 ELSE 0
    END) AS orphan_hospital_records,

    SUM(CASE
        WHEN m.measure_key IS NULL
        THEN 1 ELSE 0
    END) AS orphan_measure_records,

    SUM(CASE
        WHEN h.state = 'MA'
        THEN 1 ELSE 0
    END) AS massachusetts_records

FROM fact_performance f

LEFT JOIN dim_hospital h
    ON f.facility_id = h.facility_id

LEFT JOIN dim_measure m
    ON f.measure_key = m.measure_key;
	
	
	-- Reconcile Massachusetts performance records

SELECT
    m.measure_category,
    COUNT(*) AS total_records,
    COUNT(DISTINCT f.facility_id) AS unique_hospitals,
    COUNT(DISTINCT f.measure_key) AS unique_measures,

    COUNT(DISTINCT f.facility_id) *
    COUNT(DISTINCT f.measure_key) AS expected_records,

    COUNT(DISTINCT f.facility_id) *
    COUNT(DISTINCT f.measure_key) -
    COUNT(*) AS record_difference

FROM fact_performance f

JOIN dim_hospital h
    ON f.facility_id = h.facility_id

JOIN dim_measure m
    ON f.measure_key = m.measure_key

WHERE h.state = 'MA'

GROUP BY m.measure_category
ORDER BY m.measure_category;

-- Investigate incomplete Timely Care measure coverage

WITH raw_coverage AS (
    SELECT
        CASE
            WHEN CAST("Facility ID" AS TEXT)
                 GLOB '[0-9][0-9][0-9][0-9][0-9]F'
            THEN CAST("Facility ID" AS TEXT)
            ELSE PRINTF('%06d', "Facility ID")
        END AS facility_id,

        COUNT(*) AS raw_records,
        COUNT(DISTINCT "Measure ID") AS raw_measures

    FROM raw_timely_care
    GROUP BY facility_id
),
fact_coverage AS (
    SELECT
        facility_id,
        COUNT(*) AS fact_records,
        COUNT(DISTINCT measure_key) AS fact_measures
    FROM fact_performance
    WHERE source_table = 'raw_timely_care'
    GROUP BY facility_id
)
SELECT
    h.facility_id,
    h.hospital_name,
    h.hospital_type,
    r.raw_records,
    r.raw_measures,
    f.fact_records,
    f.fact_measures,
    35 - f.fact_measures AS absent_measures
FROM fact_coverage f
JOIN dim_hospital h
    ON f.facility_id = h.facility_id
LEFT JOIN raw_coverage r
    ON f.facility_id = r.facility_id
WHERE h.state = 'MA'
  AND (
      f.fact_measures <> 35
      OR r.raw_records IS NULL
      OR r.raw_records <> f.fact_records
      OR r.raw_measures <> f.fact_measures
  )
ORDER BY absent_measures DESC;

-- Task 3.5: Create benchmark fact table

CREATE TABLE fact_benchmark (
    benchmark_id INTEGER PRIMARY KEY,

    measure_category TEXT NOT NULL,
    measure_id TEXT NOT NULL,
    measure_name TEXT,

    benchmark_level TEXT NOT NULL
        CHECK (benchmark_level IN ('National', 'State')),

    geography TEXT NOT NULL,

    start_date TEXT NOT NULL,
    end_date TEXT NOT NULL,

    raw_score TEXT,
    numeric_score REAL,
    data_status TEXT NOT NULL,

    hospitals_better INTEGER,
    hospitals_same INTEGER,
    hospitals_worse INTEGER,
    hospitals_too_few INTEGER,

    footnote TEXT,
    source_table TEXT NOT NULL,

    UNIQUE (
        measure_category,
        measure_id,
        benchmark_level,
        geography,
        start_date,
        end_date
    )
);



-- Load national readmission benchmarks

INSERT INTO fact_benchmark (
    measure_category,
    measure_id,
    measure_name,
    benchmark_level,
    geography,
    start_date,
    end_date,
    raw_score,
    numeric_score,
    data_status,
    footnote,
    source_table
)
SELECT
    'Readmissions',
    "Measure ID",
    "Measure Name",
    'National',
    'US',

    SUBSTR("Start Date", 7, 4) || '-' ||
    SUBSTR("Start Date", 1, 2) || '-' ||
    SUBSTR("Start Date", 4, 2),

    SUBSTR("End Date", 7, 4) || '-' ||
    SUBSTR("End Date", 1, 2) || '-' ||
    SUBSTR("End Date", 4, 2),

    CAST("National Rate" AS TEXT),

    CASE
        WHEN LOWER(TRIM("National Rate")) IN (
            'not available', 'not applicable', ''
        )
        THEN NULL
        ELSE CAST("National Rate" AS REAL)
    END,

    CASE
        WHEN "National Rate" IS NULL
          OR TRIM("National Rate") = ''
        THEN 'Missing'
        WHEN LOWER(TRIM("National Rate")) = 'not available'
        THEN 'Unavailable'
        WHEN LOWER(TRIM("National Rate")) = 'not applicable'
        THEN 'Not Applicable'
        ELSE 'Reported'
    END,

    "Footnote",
    'raw_readmissions_national'

FROM raw_readmissions_national;

-- Validate national readmission benchmarks

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT measure_id) AS unique_measures,
    COUNT(numeric_score) AS numeric_records,

    SUM(CASE
        WHEN numeric_score IS NULL
        THEN 1 ELSE 0
    END) AS missing_scores

FROM fact_benchmark
WHERE source_table = 'raw_readmissions_national';

-- Load state readmission benchmarks

INSERT INTO fact_benchmark (
    measure_category,
    measure_id,
    measure_name,
    benchmark_level,
    geography,
    start_date,
    end_date,
    raw_score,
    numeric_score,
    data_status,
    hospitals_better,
    hospitals_same,
    hospitals_worse,
    hospitals_too_few,
    footnote,
    source_table
)
SELECT
    'Readmissions',
    "Measure ID",
    "Measure Name",
    'State',
    UPPER(TRIM("State")),

    SUBSTR("Start Date", 7, 4) || '-' ||
    SUBSTR("Start Date", 1, 2) || '-' ||
    SUBSTR("Start Date", 4, 2),

    SUBSTR("End Date", 7, 4) || '-' ||
    SUBSTR("End Date", 1, 2) || '-' ||
    SUBSTR("End Date", 4, 2),

    NULL,
    NULL,
    'No Rate Provided',

    CASE
        WHEN LOWER(TRIM("Number of Hospitals Better"))
             IN ('not available', 'not applicable', '')
        THEN NULL
        ELSE CAST("Number of Hospitals Better" AS INTEGER)
    END,

    CASE
        WHEN LOWER(TRIM("Number of Hospitals Same"))
             IN ('not available', 'not applicable', '')
        THEN NULL
        ELSE CAST("Number of Hospitals Same" AS INTEGER)
    END,

    CASE
        WHEN LOWER(TRIM("Number of Hospitals Worse"))
             IN ('not available', 'not applicable', '')
        THEN NULL
        ELSE CAST("Number of Hospitals Worse" AS INTEGER)
    END,

    CASE
        WHEN LOWER(TRIM("Number of Hospitals Too Few"))
             IN ('not available', 'not applicable', '')
        THEN NULL
        ELSE CAST("Number of Hospitals Too Few" AS INTEGER)
    END,

    "Footnote",
    'raw_readmissions_state'

FROM raw_readmissions_state;

-- Validate state readmission benchmarks

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT geography) AS unique_geographies,
    COUNT(DISTINCT measure_id) AS unique_measures,
    COUNT(numeric_score) AS numeric_records,

    SUM(CASE
        WHEN geography = 'MA'
        THEN 1 ELSE 0
    END) AS massachusetts_records,

    SUM(CASE
        WHEN hospitals_better IS NOT NULL
          OR hospitals_same IS NOT NULL
          OR hospitals_worse IS NOT NULL
          OR hospitals_too_few IS NOT NULL
        THEN 1 ELSE 0
    END) AS records_with_comparison_counts

FROM fact_benchmark
WHERE source_table = 'raw_readmissions_state';

-- Load national Timely Care benchmarks

INSERT INTO fact_benchmark (
    measure_category,
    measure_id,
    measure_name,
    benchmark_level,
    geography,
    start_date,
    end_date,
    raw_score,
    numeric_score,
    data_status,
    footnote,
    source_table
)
SELECT
    'Timely Care',
    "Measure ID",
    "Measure Name",
    'National',
    'US',

    SUBSTR("Start Date", 7, 4) || '-' ||
    SUBSTR("Start Date", 1, 2) || '-' ||
    SUBSTR("Start Date", 4, 2),

    SUBSTR("End Date", 7, 4) || '-' ||
    SUBSTR("End Date", 1, 2) || '-' ||
    SUBSTR("End Date", 4, 2),

    CAST("Score" AS TEXT),

    CASE
        WHEN LOWER(TRIM("Score")) IN (
            'not available', 'not applicable', ''
        )
        THEN NULL
        ELSE CAST("Score" AS REAL)
    END,

    CASE
        WHEN "Score" IS NULL OR TRIM("Score") = ''
        THEN 'Missing'
        WHEN LOWER(TRIM("Score")) = 'not available'
        THEN 'Unavailable'
        WHEN LOWER(TRIM("Score")) = 'not applicable'
        THEN 'Not Applicable'
        ELSE 'Reported'
    END,

    "Footnote",
    'raw_timely_care_national'

FROM raw_timely_care_national;


-- Validate national Timely Care benchmarks

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT measure_id) AS unique_measures,
    COUNT(numeric_score) AS numeric_records,

    SUM(CASE
        WHEN numeric_score IS NULL
        THEN 1 ELSE 0
    END) AS missing_scores

FROM fact_benchmark
WHERE source_table = 'raw_timely_care_national';

-- Load state Timely Care benchmarks

INSERT INTO fact_benchmark (
    measure_category,
    measure_id,
    measure_name,
    benchmark_level,
    geography,
    start_date,
    end_date,
    raw_score,
    numeric_score,
    data_status,
    footnote,
    source_table
)
SELECT
    'Timely Care',
    "Measure ID",
    "Measure Name",
    'State',
    UPPER(TRIM("State")),

    SUBSTR("Start Date", 7, 4) || '-' ||
    SUBSTR("Start Date", 1, 2) || '-' ||
    SUBSTR("Start Date", 4, 2),

    SUBSTR("End Date", 7, 4) || '-' ||
    SUBSTR("End Date", 1, 2) || '-' ||
    SUBSTR("End Date", 4, 2),

    CAST("Score" AS TEXT),

    CASE
        WHEN LOWER(TRIM("Score")) IN (
            'not available', 'not applicable', ''
        )
        THEN NULL
        ELSE CAST("Score" AS REAL)
    END,

    CASE
        WHEN "Score" IS NULL OR TRIM("Score") = ''
        THEN 'Missing'
        WHEN LOWER(TRIM("Score")) = 'not available'
        THEN 'Unavailable'
        WHEN LOWER(TRIM("Score")) = 'not applicable'
        THEN 'Not Applicable'
        ELSE 'Reported'
    END,

    "Footnote",
    'raw_timely_care_state'

FROM raw_timely_care_state;


-- Validate state Timely Care benchmarks

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT geography) AS unique_geographies,
    COUNT(DISTINCT measure_id) AS unique_measures,
    COUNT(numeric_score) AS numeric_records,

    SUM(CASE
        WHEN numeric_score IS NULL
        THEN 1 ELSE 0
    END) AS missing_scores,

    SUM(CASE
        WHEN geography = 'MA'
        THEN 1 ELSE 0
    END) AS massachusetts_records

FROM fact_benchmark
WHERE source_table = 'raw_timely_care_state';


-- Load national HCAHPS benchmarks

INSERT INTO fact_benchmark (
    measure_category,
    measure_id,
    measure_name,
    benchmark_level,
    geography,
    start_date,
    end_date,
    raw_score,
    numeric_score,
    data_status,
    footnote,
    source_table
)
SELECT
    'Patient Experience',
    "HCAHPS Measure ID",
    "HCAHPS Question",
    'National',
    'US',

    SUBSTR("Start Date", 7, 4) || '-' ||
    SUBSTR("Start Date", 1, 2) || '-' ||
    SUBSTR("Start Date", 4, 2),

    SUBSTR("End Date", 7, 4) || '-' ||
    SUBSTR("End Date", 1, 2) || '-' ||
    SUBSTR("End Date", 4, 2),

    CAST("HCAHPS Answer Percent" AS TEXT),

    CASE
        WHEN LOWER(TRIM("HCAHPS Answer Percent"))
             IN ('not available', 'not applicable', '')
        THEN NULL
        ELSE CAST("HCAHPS Answer Percent" AS REAL)
    END,

    CASE
        WHEN "HCAHPS Answer Percent" IS NULL
          OR TRIM("HCAHPS Answer Percent") = ''
        THEN 'Missing'
        WHEN LOWER(TRIM("HCAHPS Answer Percent"))
             = 'not available'
        THEN 'Unavailable'
        WHEN LOWER(TRIM("HCAHPS Answer Percent"))
             = 'not applicable'
        THEN 'Not Applicable'
        ELSE 'Reported'
    END,

    "Footnote",
    'raw_hcahps_national'

FROM raw_hcahps_national;


-- Validate national HCAHPS benchmarks

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT measure_id) AS unique_measures,
    COUNT(numeric_score) AS numeric_records,

    SUM(CASE
        WHEN numeric_score IS NULL
        THEN 1 ELSE 0
    END) AS missing_scores

FROM fact_benchmark
WHERE source_table = 'raw_hcahps_national';


-- Load state HCAHPS benchmarks

INSERT INTO fact_benchmark (
    measure_category,
    measure_id,
    measure_name,
    benchmark_level,
    geography,
    start_date,
    end_date,
    raw_score,
    numeric_score,
    data_status,
    footnote,
    source_table
)
SELECT
    'Patient Experience',
    "HCAHPS Measure ID",
    "HCAHPS Question",
    'State',
    UPPER(TRIM("State")),

    SUBSTR("Start Date", 7, 4) || '-' ||
    SUBSTR("Start Date", 1, 2) || '-' ||
    SUBSTR("Start Date", 4, 2),

    SUBSTR("End Date", 7, 4) || '-' ||
    SUBSTR("End Date", 1, 2) || '-' ||
    SUBSTR("End Date", 4, 2),

    CAST("HCAHPS Answer Percent" AS TEXT),

    CASE
        WHEN LOWER(TRIM("HCAHPS Answer Percent"))
             IN ('not available', 'not applicable', '')
        THEN NULL
        ELSE CAST("HCAHPS Answer Percent" AS REAL)
    END,

    CASE
        WHEN "HCAHPS Answer Percent" IS NULL
          OR TRIM("HCAHPS Answer Percent") = ''
        THEN 'Missing'
        WHEN LOWER(TRIM("HCAHPS Answer Percent"))
             = 'not available'
        THEN 'Unavailable'
        WHEN LOWER(TRIM("HCAHPS Answer Percent"))
             = 'not applicable'
        THEN 'Not Applicable'
        ELSE 'Reported'
    END,

    "Footnote",
    'raw_hcahps_state'

FROM raw_hcahps_state;


-- Validate state HCAHPS benchmarks

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT geography) AS unique_geographies,
    COUNT(DISTINCT measure_id) AS unique_measures,
    COUNT(numeric_score) AS numeric_records,

    COUNT(*) - COUNT(numeric_score) AS missing_scores,

    SUM(CASE
        WHEN geography = 'MA'
        THEN 1 ELSE 0
    END) AS massachusetts_records

FROM fact_benchmark
WHERE source_table = 'raw_hcahps_state';


-- Load national infection benchmarks

INSERT INTO fact_benchmark (
    measure_category,
    measure_id,
    measure_name,
    benchmark_level,
    geography,
    start_date,
    end_date,
    raw_score,
    numeric_score,
    data_status,
    footnote,
    source_table
)
SELECT
    'Healthcare-Associated Infections',
    "Measure ID",
    "Measure Name",
    'National',
    'US',

    SUBSTR("Start Date", 7, 4) || '-' ||
    SUBSTR("Start Date", 1, 2) || '-' ||
    SUBSTR("Start Date", 4, 2),

    SUBSTR("End Date", 7, 4) || '-' ||
    SUBSTR("End Date", 1, 2) || '-' ||
    SUBSTR("End Date", 4, 2),

    CAST("Score" AS TEXT),

    CASE
        WHEN LOWER(TRIM("Score")) IN (
            'not available', 'not applicable', ''
        )
        THEN NULL
        ELSE CAST("Score" AS REAL)
    END,

    CASE
        WHEN "Score" IS NULL OR TRIM("Score") = ''
        THEN 'Missing'
        WHEN LOWER(TRIM("Score")) = 'not available'
        THEN 'Unavailable'
        WHEN LOWER(TRIM("Score")) = 'not applicable'
        THEN 'Not Applicable'
        ELSE 'Reported'
    END,

    "Footnote",
    'raw_infections_national'

FROM raw_infections_national;

-- Validate national infection benchmarks

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT measure_id) AS unique_measures,
    COUNT(numeric_score) AS numeric_records,
    COUNT(*) - COUNT(numeric_score) AS missing_scores,
    MIN(numeric_score) AS minimum_sir,
    MAX(numeric_score) AS maximum_sir
FROM fact_benchmark
WHERE source_table = 'raw_infections_national';


-- Load state infection benchmarks

INSERT INTO fact_benchmark (
    measure_category,
    measure_id,
    measure_name,
    benchmark_level,
    geography,
    start_date,
    end_date,
    raw_score,
    numeric_score,
    data_status,
    footnote,
    source_table
)
SELECT
    'Healthcare-Associated Infections',
    "Measure ID",
    "Measure Name",
    'State',
    UPPER(TRIM("State")),

    SUBSTR("Start Date", 7, 4) || '-' ||
    SUBSTR("Start Date", 1, 2) || '-' ||
    SUBSTR("Start Date", 4, 2),

    SUBSTR("End Date", 7, 4) || '-' ||
    SUBSTR("End Date", 1, 2) || '-' ||
    SUBSTR("End Date", 4, 2),

    CAST("Score" AS TEXT),

    CASE
        WHEN LOWER(TRIM("Score")) IN (
            'not available', 'not applicable', ''
        )
        THEN NULL
        ELSE CAST("Score" AS REAL)
    END,

    CASE
        WHEN "Score" IS NULL OR TRIM("Score") = ''
        THEN 'Missing'
        WHEN LOWER(TRIM("Score")) = 'not available'
        THEN 'Unavailable'
        WHEN LOWER(TRIM("Score")) = 'not applicable'
        THEN 'Not Applicable'
        ELSE 'Reported'
    END,

    "Footnote",
    'raw_infections_state'

FROM raw_infections_state;


-- Validate state infection benchmarks

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT geography) AS unique_geographies,
    COUNT(DISTINCT measure_id) AS unique_measures,
    COUNT(numeric_score) AS numeric_records,

    COUNT(*) - COUNT(numeric_score) AS missing_scores,

    SUM(CASE
        WHEN geography = 'MA'
        THEN 1 ELSE 0
    END) AS massachusetts_records

FROM fact_benchmark
WHERE source_table = 'raw_infections_state';

-- Load national complications benchmarks

INSERT INTO fact_benchmark (
    measure_category,
    measure_id,
    measure_name,
    benchmark_level,
    geography,
    start_date,
    end_date,
    raw_score,
    numeric_score,
    data_status,
    footnote,
    source_table
)
SELECT
    'Complications and Mortality',
    "Measure ID",
    "Measure Name",
    'National',
    'US',

    SUBSTR("Start Date", 7, 4) || '-' ||
    SUBSTR("Start Date", 1, 2) || '-' ||
    SUBSTR("Start Date", 4, 2),

    SUBSTR("End Date", 7, 4) || '-' ||
    SUBSTR("End Date", 1, 2) || '-' ||
    SUBSTR("End Date", 4, 2),

    CAST("National Rate" AS TEXT),

    CASE
        WHEN LOWER(TRIM("National Rate")) IN (
            'not available', 'not applicable', ''
        )
        THEN NULL
        ELSE CAST("National Rate" AS REAL)
    END,

    CASE
        WHEN "National Rate" IS NULL
          OR TRIM("National Rate") = ''
        THEN 'Missing'
        WHEN LOWER(TRIM("National Rate")) = 'not available'
        THEN 'Unavailable'
        WHEN LOWER(TRIM("National Rate")) = 'not applicable'
        THEN 'Not Applicable'
        ELSE 'Reported'
    END,

    "Footnote",
    'raw_complications_national'

FROM raw_complications_national;


-- Validate national complications benchmarks

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT measure_id) AS unique_measures,
    COUNT(numeric_score) AS numeric_records,
    COUNT(*) - COUNT(numeric_score) AS missing_scores
FROM fact_benchmark
WHERE source_table = 'raw_complications_national';

-- Load state complications benchmarks

INSERT INTO fact_benchmark (
    measure_category,
    measure_id,
    measure_name,
    benchmark_level,
    geography,
    start_date,
    end_date,
    raw_score,
    numeric_score,
    data_status,
    hospitals_better,
    hospitals_same,
    hospitals_worse,
    hospitals_too_few,
    footnote,
    source_table
)
SELECT
    'Complications and Mortality',
    "Measure ID",
    "Measure Name",
    'State',
    UPPER(TRIM("State")),

    SUBSTR("Start Date", 7, 4) || '-' ||
    SUBSTR("Start Date", 1, 2) || '-' ||
    SUBSTR("Start Date", 4, 2),

    SUBSTR("End Date", 7, 4) || '-' ||
    SUBSTR("End Date", 1, 2) || '-' ||
    SUBSTR("End Date", 4, 2),

    NULL,
    NULL,
    'No Rate Provided',

    CASE
        WHEN LOWER(TRIM("Number of Hospitals Better"))
             IN ('not available', 'not applicable', '')
        THEN NULL
        ELSE CAST("Number of Hospitals Better" AS INTEGER)
    END,

    CASE
        WHEN LOWER(TRIM("Number of Hospitals Same"))
             IN ('not available', 'not applicable', '')
        THEN NULL
        ELSE CAST("Number of Hospitals Same" AS INTEGER)
    END,

    CASE
        WHEN LOWER(TRIM("Number of Hospitals Worse"))
             IN ('not available', 'not applicable', '')
        THEN NULL
        ELSE CAST("Number of Hospitals Worse" AS INTEGER)
    END,

    CASE
        WHEN LOWER(TRIM("Number of Hospitals Too Few"))
             IN ('not available', 'not applicable', '')
        THEN NULL
        ELSE CAST("Number of Hospitals Too Few" AS INTEGER)
    END,

    "Footnote",
    'raw_complications_state'

FROM raw_complications_state;

-- Validate state complications benchmarks

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT geography) AS unique_geographies,
    COUNT(DISTINCT measure_id) AS unique_measures,
    COUNT(numeric_score) AS numeric_records,

    SUM(CASE
        WHEN geography = 'MA'
        THEN 1 ELSE 0
    END) AS massachusetts_records,

    SUM(CASE
        WHEN hospitals_better IS NOT NULL
          OR hospitals_same IS NOT NULL
          OR hospitals_worse IS NOT NULL
          OR hospitals_too_few IS NOT NULL
        THEN 1 ELSE 0
    END) AS records_with_comparison_counts

FROM fact_benchmark
WHERE source_table = 'raw_complications_state';

-- Consolidated benchmark validation

SELECT
    COUNT(*) AS total_records,

    COUNT(DISTINCT source_table) AS source_datasets,

    SUM(CASE
        WHEN benchmark_level = 'National'
        THEN 1 ELSE 0
    END) AS national_records,

    SUM(CASE
        WHEN benchmark_level = 'State'
        THEN 1 ELSE 0
    END) AS state_records,

    COUNT(numeric_score) AS numeric_records,

    COUNT(*) - COUNT(numeric_score)
        AS missing_numeric_scores,

    SUM(CASE
        WHEN geography = 'MA'
        THEN 1 ELSE 0
    END) AS massachusetts_records,

    SUM(CASE
        WHEN data_status = 'Reported'
         AND numeric_score IS NULL
        THEN 1 ELSE 0
    END) AS inconsistent_reported_records,

    SUM(CASE
        WHEN data_status <> 'Reported'
         AND numeric_score IS NOT NULL
        THEN 1 ELSE 0
    END) AS inconsistent_missing_records,

    SUM(CASE
        WHEN start_date > end_date
        THEN 1 ELSE 0
    END) AS invalid_chronology

FROM fact_benchmark;

-- Task 3.7: Create analytical database indexes

CREATE INDEX IF NOT EXISTS idx_hospital_state
ON dim_hospital(state);

CREATE INDEX IF NOT EXISTS idx_hospital_type
ON dim_hospital(hospital_type);

CREATE INDEX IF NOT EXISTS idx_measure_category
ON dim_measure(measure_category);

CREATE INDEX IF NOT EXISTS idx_performance_measure
ON fact_performance(measure_key);

CREATE INDEX IF NOT EXISTS idx_performance_dates
ON fact_performance(start_date, end_date);

CREATE INDEX IF NOT EXISTS idx_performance_source
ON fact_performance(source_table);

CREATE INDEX IF NOT EXISTS idx_benchmark_geography
ON fact_benchmark(geography, benchmark_level);

CREATE INDEX IF NOT EXISTS idx_benchmark_source
ON fact_benchmark(source_table);

-- Update database query-planning statistics

ANALYZE;

-- Validate analytical database indexes

SELECT
    tbl_name AS table_name,
    name AS index_name
FROM sqlite_master
WHERE type = 'index'
  AND name LIKE 'idx_%'
ORDER BY tbl_name, name;

--  Final analytical database validation

SELECT
    'dim_hospital' AS table_name,
    COUNT(*) AS total_records
FROM dim_hospital

UNION ALL

SELECT
    'dim_measure',
    COUNT(*)
FROM dim_measure

UNION ALL

SELECT
    'fact_performance',
    COUNT(*)
FROM fact_performance

UNION ALL

SELECT
    'fact_benchmark',
    COUNT(*)
FROM fact_benchmark;

PRAGMA integrity_check;

PRAGMA foreign_key_check;

-- Task 3.9: Massachusetts hospital performance view

CREATE VIEW vw_ma_hospital_performance AS

SELECT
    f.*,
    h.hospital_name,
    h.hospital_type,
    h.state,
    m.measure_category,
    m.measure_id,
    m.measure_name

FROM fact_performance f

JOIN dim_hospital h
    ON f.facility_id = h.facility_id

JOIN dim_measure m
    ON f.measure_key = m.measure_key

WHERE h.state = 'MA';


-- Validate Massachusetts performance view

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT facility_id) AS unique_hospitals,
    COUNT(DISTINCT measure_key) AS unique_measures,
    COUNT(DISTINCT measure_category) AS categories
FROM vw_ma_hospital_performance;


-- Massachusetts hospital benchmark comparison view

CREATE VIEW vw_ma_benchmark_comparison AS

SELECT
    p.*,

    n.numeric_score AS national_benchmark,
    s.numeric_score AS state_benchmark,

    ROUND(
        p.numeric_score - n.numeric_score, 4
    ) AS national_gap,

    ROUND(
        p.numeric_score - s.numeric_score, 4
    ) AS state_gap,

    n.data_status AS national_benchmark_status,
    s.data_status AS state_benchmark_status

FROM vw_ma_hospital_performance p

LEFT JOIN fact_benchmark n
    ON p.measure_category = n.measure_category
    AND p.measure_id = n.measure_id
    AND p.start_date = n.start_date
    AND p.end_date = n.end_date
    AND n.benchmark_level = 'National'
    AND n.geography = 'US'

LEFT JOIN fact_benchmark s
    ON p.measure_category = s.measure_category
    AND p.measure_id = s.measure_id
    AND p.start_date = s.start_date
    AND p.end_date = s.end_date
    AND s.benchmark_level = 'State'
    AND s.geography = 'MA';


-- Validate benchmark comparison view

SELECT
    COUNT(*) AS total_records,

    COUNT(DISTINCT facility_id) AS unique_hospitals,

    COUNT(national_benchmark)
        AS records_with_national_benchmark,

    COUNT(state_benchmark)
        AS records_with_state_benchmark,

    COUNT(national_gap)
        AS national_comparisons,

    COUNT(state_gap)
        AS state_comparisons

FROM vw_ma_benchmark_comparison;


-- Validate benchmark coverage by measure category

SELECT
    measure_category,

    COUNT(*) AS total_records,

    COUNT(numeric_score) AS hospital_numeric_scores,

    COUNT(national_benchmark)
        AS national_benchmarks,

    COUNT(state_benchmark)
        AS state_benchmarks,

    COUNT(national_gap)
        AS national_comparisons,

    COUNT(state_gap)
        AS state_comparisons,

    ROUND(
        100.0 * COUNT(national_gap) /
        NULLIF(COUNT(numeric_score), 0), 2
    ) AS national_comparison_pct,

    ROUND(
        100.0 * COUNT(state_gap) /
        NULLIF(COUNT(numeric_score), 0), 2
    ) AS state_comparison_pct

FROM vw_ma_benchmark_comparison

GROUP BY measure_category
ORDER BY measure_category;



