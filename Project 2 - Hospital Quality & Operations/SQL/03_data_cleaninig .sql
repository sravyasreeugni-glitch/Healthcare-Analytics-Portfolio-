-- Task 2.1: Facility ID length validation

SELECT
    LENGTH(CAST("Facility ID" AS TEXT)) AS id_length,
    COUNT(*) AS record_count
FROM raw_hospitals
GROUP BY LENGTH(CAST("Facility ID" AS TEXT))
ORDER BY id_length;

-- Check missing and malformed Facility IDs

-- Validate numeric and federal facility IDs

SELECT
    "Facility ID",
    "Facility Name",
    "State"
FROM raw_hospitals
WHERE "Facility ID" IS NULL
   OR NOT (
       (
           LENGTH(CAST("Facility ID" AS TEXT)) IN (5, 6)
           AND CAST("Facility ID" AS TEXT) NOT GLOB '*[^0-9]*'
           AND CAST("Facility ID" AS INTEGER) > 0
       )
       OR
       (
           CAST("Facility ID" AS TEXT)
           GLOB '[0-9][0-9][0-9][0-9][0-9]F'
       )
   );
   
   -- Preview standardized Facility IDs

SELECT
    "Facility ID" AS original_id,
    CASE
        WHEN CAST("Facility ID" AS TEXT)
             GLOB '[0-9][0-9][0-9][0-9][0-9]F'
        THEN CAST("Facility ID" AS TEXT)
        ELSE PRINTF('%06d', "Facility ID")
    END AS standardized_id,
    "Facility Name",
    "State"
FROM raw_hospitals
WHERE LENGTH(CAST("Facility ID" AS TEXT)) = 5
   OR CAST("Facility ID" AS TEXT) LIKE '%F'
ORDER BY "State", "Facility ID"
LIMIT 15;
   
   -- Validate uniqueness after Facility ID standardization

WITH standardized AS (
    SELECT
        CASE
            WHEN CAST("Facility ID" AS TEXT)
                 GLOB '[0-9][0-9][0-9][0-9][0-9]F'
            THEN CAST("Facility ID" AS TEXT)
            ELSE PRINTF('%06d', "Facility ID")
        END AS facility_id
    FROM raw_hospitals
)
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT facility_id) AS unique_ids,
    COUNT(*) - COUNT(DISTINCT facility_id) AS duplicate_ids
FROM standardized;
   
   -- Task 2.2: ZIP code length validation

SELECT
    LENGTH(CAST("ZIP Code" AS TEXT)) AS zip_length,
    COUNT(*) AS record_count
FROM raw_hospitals
GROUP BY LENGTH(CAST("ZIP Code" AS TEXT))
ORDER BY zip_length;
   
   -- Identify missing or malformed ZIP codes

SELECT
    "Facility ID",
    "Facility Name",
    "State",
    "ZIP Code"
FROM raw_hospitals
WHERE "ZIP Code" IS NULL
   OR TRIM(CAST("ZIP Code" AS TEXT)) = ''
   OR CAST("ZIP Code" AS TEXT) GLOB '*[^0-9]*'
   OR LENGTH(CAST("ZIP Code" AS TEXT)) > 5
   OR "ZIP Code" <= 0;
   
   -- Preview restoration of ZIP code leading zeros

SELECT
    "Facility Name",
    "State",
    "ZIP Code" AS original_zip,
    PRINTF('%05d', "ZIP Code") AS standardized_zip
FROM raw_hospitals
WHERE "State" = 'MA'
  AND LENGTH(CAST("ZIP Code" AS TEXT)) BETWEEN 1 AND 4
  AND CAST("ZIP Code" AS TEXT) NOT GLOB '*[^0-9]*'
  AND "ZIP Code" > 0
LIMIT 10;
   
   -- Task 2.3: Missing value profiling

WITH all_scores AS (
    SELECT 'Readmissions' AS dataset,
           CAST("Score" AS TEXT) AS score
    FROM raw_readmissions

    UNION ALL

    SELECT 'Timely Care', CAST("Score" AS TEXT)
    FROM raw_timely_care

    UNION ALL

    SELECT 'Infections', CAST("Score" AS TEXT)
    FROM raw_infections

    UNION ALL

    SELECT 'Complications', CAST("Score" AS TEXT)
    FROM raw_complications

    UNION ALL

    SELECT 'HCAHPS', CAST("HCAHPS Answer Percent" AS TEXT)
    FROM raw_hcahps
)
SELECT
    dataset,
    score AS raw_value,
    COUNT(*) AS record_count
FROM all_scores
WHERE score IS NULL
   OR TRIM(score) = ''
   OR TRIM(score) GLOB '*[A-Za-z]*'
GROUP BY dataset, score
ORDER BY dataset, record_count DESC;
   
   
   -- Identify measures containing categorical scores

SELECT
    "Measure ID",
    "Measure Name",
    "Score",
    COUNT(*) AS record_count
FROM raw_timely_care
WHERE LOWER(TRIM("Score")) IN (
    'low', 'medium', 'high', 'very high'
)
GROUP BY
    "Measure ID",
    "Measure Name",
    "Score"
ORDER BY "Measure ID", "Score";
   
   -- Task 2.4: Reporting date format validation

WITH all_dates AS (
    SELECT 'Readmissions' AS dataset,
           "Start Date" AS start_date,
           "End Date" AS end_date
    FROM raw_readmissions

    UNION ALL

    SELECT 'Timely Care', "Start Date", "End Date"
    FROM raw_timely_care

    UNION ALL

    SELECT 'HCAHPS', "Start Date", "End Date"
    FROM raw_hcahps

    UNION ALL

    SELECT 'Infections', "Start Date", "End Date"
    FROM raw_infections

    UNION ALL

    SELECT 'Complications', "Start Date", "End Date"
    FROM raw_complications
)
SELECT
    dataset,
    LENGTH(start_date) AS start_date_length,
    LENGTH(end_date) AS end_date_length,
    COUNT(*) AS record_count
FROM all_dates
GROUP BY
    dataset,
    LENGTH(start_date),
    LENGTH(end_date)
ORDER BY dataset;
   
   
   -- Validate calendar dates and reporting chronology

WITH all_dates AS (
    SELECT 'Readmissions' AS dataset,
           "Start Date" AS start_date,
           "End Date" AS end_date
    FROM raw_readmissions

    UNION ALL

    SELECT 'Timely Care', "Start Date", "End Date"
    FROM raw_timely_care

    UNION ALL

    SELECT 'HCAHPS', "Start Date", "End Date"
    FROM raw_hcahps

    UNION ALL

    SELECT 'Infections', "Start Date", "End Date"
    FROM raw_infections

    UNION ALL

    SELECT 'Complications', "Start Date", "End Date"
    FROM raw_complications
),
standardized_dates AS (
    SELECT
        dataset,
        start_date,
        end_date,
        SUBSTR(start_date, 7, 4) || '-' ||
        SUBSTR(start_date, 1, 2) || '-' ||
        SUBSTR(start_date, 4, 2) AS iso_start,

        SUBSTR(end_date, 7, 4) || '-' ||
        SUBSTR(end_date, 1, 2) || '-' ||
        SUBSTR(end_date, 4, 2) AS iso_end
    FROM all_dates
)
SELECT
    dataset,
    COUNT(*) AS total_records,

    SUM(CASE
        WHEN start_date IS NULL
          OR end_date IS NULL
          OR start_date NOT GLOB
             '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
          OR end_date NOT GLOB
             '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
          OR DATE(iso_start, '+0 days') IS NULL
          OR DATE(iso_end, '+0 days') IS NULL
          OR DATE(iso_start, '+0 days') <> iso_start
          OR DATE(iso_end, '+0 days') <> iso_end
        THEN 1 ELSE 0
    END) AS invalid_dates,

    SUM(CASE
        WHEN iso_end < iso_start
        THEN 1 ELSE 0
    END) AS invalid_chronology

FROM standardized_dates
GROUP BY dataset
ORDER BY dataset;
   
   
   -- Validate national and state benchmark dates

WITH benchmark_dates AS (
    SELECT 'Readmissions National' AS dataset,
           "Start Date" AS start_date,
           "End Date" AS end_date
    FROM raw_readmissions_national

    UNION ALL
    SELECT 'Readmissions State', "Start Date", "End Date"
    FROM raw_readmissions_state

    UNION ALL
    SELECT 'Timely Care National', "Start Date", "End Date"
    FROM raw_timely_care_national

    UNION ALL
    SELECT 'Timely Care State', "Start Date", "End Date"
    FROM raw_timely_care_state

    UNION ALL
    SELECT 'HCAHPS National', "Start Date", "End Date"
    FROM raw_hcahps_national

    UNION ALL
    SELECT 'HCAHPS State', "Start Date", "End Date"
    FROM raw_hcahps_state

    UNION ALL
    SELECT 'Infections National', "Start Date", "End Date"
    FROM raw_infections_national

    UNION ALL
    SELECT 'Infections State', "Start Date", "End Date"
    FROM raw_infections_state

    UNION ALL
    SELECT 'Complications National', "Start Date", "End Date"
    FROM raw_complications_national

    UNION ALL
    SELECT 'Complications State', "Start Date", "End Date"
    FROM raw_complications_state
),
standardized AS (
    SELECT *,
        SUBSTR(start_date, 7, 4) || '-' ||
        SUBSTR(start_date, 1, 2) || '-' ||
        SUBSTR(start_date, 4, 2) AS iso_start,

        SUBSTR(end_date, 7, 4) || '-' ||
        SUBSTR(end_date, 1, 2) || '-' ||
        SUBSTR(end_date, 4, 2) AS iso_end
    FROM benchmark_dates
)
SELECT
    dataset,
    COUNT(*) AS total_records,

    SUM(CASE
        WHEN start_date IS NULL
          OR end_date IS NULL
          OR start_date NOT GLOB
             '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
          OR end_date NOT GLOB
             '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
          OR DATE(iso_start, '+0 days') IS NULL
          OR DATE(iso_end, '+0 days') IS NULL
          OR DATE(iso_start, '+0 days') <> iso_start
          OR DATE(iso_end, '+0 days') <> iso_end
        THEN 1 ELSE 0
    END) AS invalid_dates,

    SUM(CASE
        WHEN iso_end < iso_start
        THEN 1 ELSE 0
    END) AS invalid_chronology

FROM standardized
GROUP BY dataset
ORDER BY dataset;
   
   
   -- Task 2.5: Numeric score validation

WITH all_scores AS (
    SELECT 'Readmissions' AS dataset,
           TRIM(CAST("Score" AS TEXT)) AS score
    FROM raw_readmissions

    UNION ALL

    SELECT 'Timely Care', TRIM(CAST("Score" AS TEXT))
    FROM raw_timely_care

    UNION ALL

    SELECT 'Infections', TRIM(CAST("Score" AS TEXT))
    FROM raw_infections

    UNION ALL

    SELECT 'Complications', TRIM(CAST("Score" AS TEXT))
    FROM raw_complications

    UNION ALL

    SELECT 'HCAHPS',
           TRIM(CAST("HCAHPS Answer Percent" AS TEXT))
    FROM raw_hcahps
),
numeric_candidates AS (
    SELECT *
    FROM all_scores
    WHERE score IS NOT NULL
      AND LOWER(score) NOT IN (
          '', 'not available', 'not applicable',
          'low', 'medium', 'high', 'very high'
      )
),
normalized AS (
    SELECT *,
        CASE
            WHEN SUBSTR(score, 1, 1) IN ('-', '+')
            THEN SUBSTR(score, 2)
            ELSE score
        END AS unsigned_score
    FROM numeric_candidates
)
SELECT
    dataset,
    score,
    COUNT(*) AS record_count
FROM normalized
WHERE unsigned_score GLOB '*[^0-9.]*'
   OR unsigned_score NOT GLOB '*[0-9]*'
   OR LENGTH(unsigned_score) -
      LENGTH(REPLACE(unsigned_score, '.', '')) > 1
GROUP BY dataset, score
ORDER BY dataset, record_count DESC;
   
   -- Validate benchmark numeric score formats

WITH benchmark_scores AS (
    SELECT 'Readmissions National' AS dataset,
           TRIM(CAST("National Rate" AS TEXT)) AS score
    FROM raw_readmissions_national

    UNION ALL
    SELECT 'Timely Care National', TRIM(CAST("Score" AS TEXT))
    FROM raw_timely_care_national

    UNION ALL
    SELECT 'Timely Care State', TRIM(CAST("Score" AS TEXT))
    FROM raw_timely_care_state

    UNION ALL
    SELECT 'HCAHPS National',
           TRIM(CAST("HCAHPS Answer Percent" AS TEXT))
    FROM raw_hcahps_national

    UNION ALL
    SELECT 'HCAHPS State',
           TRIM(CAST("HCAHPS Answer Percent" AS TEXT))
    FROM raw_hcahps_state

    UNION ALL
    SELECT 'Infections National', TRIM(CAST("Score" AS TEXT))
    FROM raw_infections_national

    UNION ALL
    SELECT 'Infections State', TRIM(CAST("Score" AS TEXT))
    FROM raw_infections_state

    UNION ALL
    SELECT 'Complications National',
           TRIM(CAST("National Rate" AS TEXT))
    FROM raw_complications_national
),
numeric_candidates AS (
    SELECT *
    FROM benchmark_scores
    WHERE score IS NOT NULL
      AND LOWER(score) NOT IN (
          '', 'not available', 'not applicable'
      )
),
normalized AS (
    SELECT *,
        CASE
            WHEN SUBSTR(score, 1, 1) IN ('-', '+')
            THEN SUBSTR(score, 2)
            ELSE score
        END AS unsigned_score
    FROM numeric_candidates
)
SELECT
    dataset,
    score,
    COUNT(*) AS record_count
FROM normalized
WHERE unsigned_score GLOB '*[^0-9.]*'
   OR unsigned_score NOT GLOB '*[0-9]*'
   OR LENGTH(unsigned_score) -
      LENGTH(REPLACE(unsigned_score, '.', '')) > 1
GROUP BY dataset, score
ORDER BY dataset, record_count DESC;
   
   -- Validate benchmark numeric score formats

WITH benchmark_scores AS (
    SELECT 'Readmissions National' AS dataset,
           TRIM(CAST("National Rate" AS TEXT)) AS score
    FROM raw_readmissions_national

    UNION ALL
    SELECT 'Timely Care National', TRIM(CAST("Score" AS TEXT))
    FROM raw_timely_care_national

    UNION ALL
    SELECT 'Timely Care State', TRIM(CAST("Score" AS TEXT))
    FROM raw_timely_care_state

    UNION ALL
    SELECT 'HCAHPS National',
           TRIM(CAST("HCAHPS Answer Percent" AS TEXT))
    FROM raw_hcahps_national

    UNION ALL
    SELECT 'HCAHPS State',
           TRIM(CAST("HCAHPS Answer Percent" AS TEXT))
    FROM raw_hcahps_state

    UNION ALL
    SELECT 'Infections National', TRIM(CAST("Score" AS TEXT))
    FROM raw_infections_national

    UNION ALL
    SELECT 'Infections State', TRIM(CAST("Score" AS TEXT))
    FROM raw_infections_state

    UNION ALL
    SELECT 'Complications National',
           TRIM(CAST("National Rate" AS TEXT))
    FROM raw_complications_national
),
numeric_candidates AS (
    SELECT *
    FROM benchmark_scores
    WHERE score IS NOT NULL
      AND LOWER(score) NOT IN (
          '', 'not available', 'not applicable'
      )
),
normalized AS (
    SELECT *,
        CASE
            WHEN SUBSTR(score, 1, 1) IN ('-', '+')
            THEN SUBSTR(score, 2)
            ELSE score
        END AS unsigned_score
    FROM numeric_candidates
)
SELECT
    dataset,
    score,
    COUNT(*) AS record_count
FROM normalized
WHERE unsigned_score GLOB '*[^0-9.]*'
   OR unsigned_score NOT GLOB '*[0-9]*'
   OR LENGTH(unsigned_score) -
      LENGTH(REPLACE(unsigned_score, '.', '')) > 1
GROUP BY dataset, score
ORDER BY dataset, record_count DESC;
   
   -- Validate auxiliary numeric fields

WITH auxiliary_fields AS (
    SELECT 'Readmissions' AS dataset,
           'Denominator' AS field,
           CAST("Denominator" AS TEXT) AS value
    FROM raw_readmissions

    UNION ALL
    SELECT 'Readmissions', 'Lower Estimate',
           CAST("Lower Estimate" AS TEXT)
    FROM raw_readmissions

    UNION ALL
    SELECT 'Readmissions', 'Higher Estimate',
           CAST("Higher Estimate" AS TEXT)
    FROM raw_readmissions

    UNION ALL
    SELECT 'Timely Care', 'Sample',
           CAST("Sample" AS TEXT)
    FROM raw_timely_care

    UNION ALL
    SELECT 'HCAHPS', 'Completed Surveys',
           CAST("Number of Completed Surveys" AS TEXT)
    FROM raw_hcahps

    UNION ALL
    SELECT 'HCAHPS', 'Response Rate',
           CAST("Survey Response Rate Percent" AS TEXT)
    FROM raw_hcahps

    UNION ALL
    SELECT 'HCAHPS', 'Star Rating',
           CAST("Patient Survey Star Rating" AS TEXT)
    FROM raw_hcahps

    UNION ALL
    SELECT 'HCAHPS', 'Linear Mean',
           CAST("HCAHPS Linear Mean Value" AS TEXT)
    FROM raw_hcahps

    UNION ALL
    SELECT 'Complications', 'Denominator',
           CAST("Denominator" AS TEXT)
    FROM raw_complications

    UNION ALL
    SELECT 'Complications', 'Lower Estimate',
           CAST("Lower Estimate" AS TEXT)
    FROM raw_complications

    UNION ALL
    SELECT 'Complications', 'Higher Estimate',
           CAST("Higher Estimate" AS TEXT)
    FROM raw_complications
),
normalized AS (
    SELECT dataset, field, TRIM(value) AS value,
        CASE
            WHEN SUBSTR(TRIM(value), 1, 1) IN ('-', '+')
            THEN SUBSTR(TRIM(value), 2)
            ELSE TRIM(value)
        END AS unsigned_value
    FROM auxiliary_fields
)
SELECT
    dataset,
    field,
    value,
    COUNT(*) AS record_count
FROM normalized
WHERE value IS NOT NULL
  AND LOWER(value) NOT IN (
      '', 'not available', 'not applicable'
  )
  AND (
      unsigned_value GLOB '*[^0-9.]*'
      OR unsigned_value NOT GLOB '*[0-9]*'
      OR LENGTH(unsigned_value) -
         LENGTH(REPLACE(unsigned_value, '.', '')) > 1
  )
GROUP BY dataset, field, value
ORDER BY dataset, field, record_count DESC;
   
   
   -- Validate benchmark hospital comparison counts

WITH comparison_counts AS (
    SELECT 'Readmissions State' AS dataset,
           "Number of Hospitals Worse" AS value
    FROM raw_readmissions_state

    UNION ALL
    SELECT 'Readmissions State',
           "Number of Hospitals Same"
    FROM raw_readmissions_state

    UNION ALL
    SELECT 'Readmissions State',
           "Number of Hospitals Better"
    FROM raw_readmissions_state

    UNION ALL
    SELECT 'Readmissions State',
           "Number of Hospitals Too Few"
    FROM raw_readmissions_state

    UNION ALL
    SELECT 'Complications State',
           "Number of Hospitals Worse"
    FROM raw_complications_state

    UNION ALL
    SELECT 'Complications State',
           "Number of Hospitals Same"
    FROM raw_complications_state

    UNION ALL
    SELECT 'Complications State',
           "Number of Hospitals Better"
    FROM raw_complications_state

    UNION ALL
    SELECT 'Complications State',
           "Number of Hospitals Too Few"
    FROM raw_complications_state
)
SELECT
    dataset,
    value,
    COUNT(*) AS record_count
FROM comparison_counts
WHERE value IS NOT NULL
  AND LOWER(TRIM(value)) NOT IN (
      '', 'not available', 'not applicable'
  )
  AND TRIM(value) GLOB '*[^0-9]*'
GROUP BY dataset, value
ORDER BY dataset;
   
   -- Task 2.6: Cross-table referential integrity

WITH all_facilities AS (
    SELECT 'Readmissions' AS dataset,
           "Facility ID" AS facility_id
    FROM raw_readmissions

    UNION ALL

    SELECT 'Timely Care', "Facility ID"
    FROM raw_timely_care

    UNION ALL

    SELECT 'HCAHPS', "Facility ID"
    FROM raw_hcahps

    UNION ALL

    SELECT 'Infections', "Facility ID"
    FROM raw_infections

    UNION ALL

    SELECT 'Complications', "Facility ID"
    FROM raw_complications
)
SELECT
    a.dataset,
    COUNT(*) AS total_records,
    COUNT(DISTINCT a.facility_id) AS unique_facilities,

    SUM(CASE
        WHEN h."Facility ID" IS NULL
        THEN 1 ELSE 0
    END) AS unmatched_records,

    COUNT(DISTINCT CASE
        WHEN h."Facility ID" IS NULL
        THEN a.facility_id
    END) AS unmatched_facilities

FROM all_facilities a
LEFT JOIN raw_hospitals h
    ON a.facility_id = h."Facility ID"
GROUP BY a.dataset
ORDER BY a.dataset;
   
 --------Massachusetts hospital coverage analysis

WITH facility_coverage AS (
    SELECT
        h."Facility ID",
        h."Facility Name",
        h."Hospital Type",

        EXISTS (
            SELECT 1 FROM raw_readmissions r
            WHERE r."Facility ID" = h."Facility ID"
        ) AS has_readmissions,

        EXISTS (
            SELECT 1 FROM raw_timely_care t
            WHERE t."Facility ID" = h."Facility ID"
        ) AS has_timely_care,

        EXISTS (
            SELECT 1 FROM raw_hcahps p
            WHERE p."Facility ID" = h."Facility ID"
        ) AS has_hcahps,

        EXISTS (
            SELECT 1 FROM raw_infections i
            WHERE i."Facility ID" = h."Facility ID"
        ) AS has_infections,

        EXISTS (
            SELECT 1 FROM raw_complications c
            WHERE c."Facility ID" = h."Facility ID"
        ) AS has_complications

    FROM raw_hospitals h
    WHERE h."State" = 'MA'
)
SELECT
    "Hospital Type",
    COUNT(*) AS total_hospitals,
    SUM(has_readmissions) AS readmissions,
    SUM(has_timely_care) AS timely_care,
    SUM(has_hcahps) AS hcahps,
    SUM(has_infections) AS infections,
    SUM(has_complications) AS complications
FROM facility_coverage
GROUP BY "Hospital Type"
ORDER BY total_hospitals DESC;
   
   -- Validate standardized Facility IDs across datasets

WITH all_ids AS (
    SELECT 'Hospitals' AS dataset,
           "Facility ID" AS facility_id
    FROM raw_hospitals

    UNION ALL
    SELECT 'Readmissions', "Facility ID"
    FROM raw_readmissions

    UNION ALL
    SELECT 'Timely Care', "Facility ID"
    FROM raw_timely_care

    UNION ALL
    SELECT 'HCAHPS', "Facility ID"
    FROM raw_hcahps

    UNION ALL
    SELECT 'Infections', "Facility ID"
    FROM raw_infections

    UNION ALL
    SELECT 'Complications', "Facility ID"
    FROM raw_complications
),
standardized AS (
    SELECT
        dataset,
        facility_id,
        CASE
            WHEN CAST(facility_id AS TEXT)
                 GLOB '[0-9][0-9][0-9][0-9][0-9]F'
            THEN CAST(facility_id AS TEXT)

            WHEN LENGTH(CAST(facility_id AS TEXT))
                 IN (5, 6)
                 AND CAST(facility_id AS TEXT)
                     NOT GLOB '*[^0-9]*'
                 AND CAST(facility_id AS INTEGER) > 0
            THEN PRINTF('%06d', facility_id)

            ELSE NULL
        END AS standardized_id
    FROM all_ids
)
SELECT
    dataset,
    COUNT(*) AS total_records,
    COUNT(DISTINCT facility_id) AS original_unique_ids,
    COUNT(DISTINCT standardized_id) AS cleaned_unique_ids,
    SUM(CASE
        WHEN standardized_id IS NULL
        THEN 1 ELSE 0
    END) AS invalid_ids
FROM standardized
GROUP BY dataset
ORDER BY dataset;
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   
   