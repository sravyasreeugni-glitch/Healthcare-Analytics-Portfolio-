-- Verify total hospital records
SELECT COUNT(*) AS total_hospitals
FROM raw_hospitals;

-- Count Massachusetts hospitals
SELECT COUNT(*) AS ma_hospitals
FROM raw_hospitals
WHERE "State" = 'MA';

-- Check unique facility identifiers
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT "Facility ID") AS unique_facilities
FROM raw_hospitals;

-- Verify Massachusetts identifiers and ZIP codes
SELECT
    "Facility ID",
    "Facility Name",
    "ZIP Code"
FROM raw_hospitals
WHERE "State" = 'MA'
LIMIT 10;


-- Dataset 2: Unplanned Hospital Visits

-- Total records
SELECT COUNT(*) AS total_records
FROM raw_readmissions;

-- Inspect column names and data types
PRAGMA table_info(raw_readmissions);

-- Preview records
SELECT *
FROM raw_readmissions
LIMIT 5;



-- Identify available measures and reporting periods

SELECT
    "Measure ID",
    "Measure Name",
    "Start Date",
    "End Date",
    COUNT(*) AS record_count
FROM raw_readmissions
GROUP BY
    "Measure ID",
    "Measure Name",
    "Start Date",
    "End Date"
ORDER BY "Measure ID";



-- Massachusetts readmission measure availability

SELECT
    "Measure ID",
    COUNT(*) AS total_records,
    COUNT(DISTINCT "Facility ID") AS unique_hospitals,
    SUM(
        CASE
            WHEN "Score" IS NULL
              OR TRIM("Score") IN
                 ('Not Available', 'Not Applicable', '')
            THEN 1
            ELSE 0
        END
    ) AS missing_scores,
    SUM(
        CASE
            WHEN "Score" IS NOT NULL
              AND TRIM("Score") NOT IN
                  ('Not Available', 'Not Applicable', '')
            THEN 1
            ELSE 0
        END
    ) AS reported_scores
FROM raw_readmissions
WHERE "State" = 'MA'
  AND (
      "Measure ID" = 'Hybrid_HWR'
      OR "Measure ID" LIKE 'READM_30_%'
  )
GROUP BY "Measure ID"
ORDER BY "Measure ID";

-- Dataset 3: Timely and Effective Care

SELECT COUNT(*) AS total_records
FROM raw_timely_care;

PRAGMA table_info(raw_timely_care);

SELECT *
FROM raw_timely_care
LIMIT 5;





-- Total records
SELECT COUNT(*) AS total_records
FROM raw_timely_care;

-- Inspect table structure
PRAGMA table_info(raw_timely_care);

-- Dataset 3: Measure inventory

SELECT
    "Condition",
    "Measure ID",
    "Measure Name",
    "Start Date",
    "End Date",
    COUNT(*) AS record_count
FROM raw_timely_care
GROUP BY
    "Condition",
    "Measure ID",
    "Measure Name",
    "Start Date",
    "End Date"
ORDER BY
    "Condition",
    "Measure ID";

-- Dataset 3: Massachusetts measure availability

SELECT
    "Measure ID",
    "Measure Name",
    COUNT(*) AS total_records,
    COUNT(DISTINCT "Facility ID") AS unique_hospitals,
    SUM(
        CASE
            WHEN "Score" IS NULL
              OR TRIM("Score") IN
                 ('Not Available', 'Not Applicable', '')
            THEN 1
            ELSE 0
        END
    ) AS missing_scores,
    SUM(
        CASE
            WHEN "Score" IS NOT NULL
              AND TRIM("Score") NOT IN
                  ('Not Available', 'Not Applicable', '')
            THEN 1
            ELSE 0
        END
    ) AS reported_scores
FROM raw_timely_care
WHERE "State" = 'MA'
AND "Measure ID" IN (
    'OP_18a',
    'OP_18b',
    'OP_18c',
    'OP_18d',
    'OP_22',
    'EDV',
    'HH_AKI',
    'HH_HYPER',
    'HH_HYPO',
    'HH_ORAE',
    'HH_PI',
    'SEP_1'
)
GROUP BY "Measure ID", "Measure Name"
ORDER BY "Measure ID";

-- Dataset 4: HCAHPS Patient Experience

-- Total records
SELECT COUNT(*) AS total_records
FROM raw_hcahps;

-- Table structure
PRAGMA table_info(raw_hcahps);

-- Preview records
SELECT *
FROM raw_hcahps
LIMIT 5;

-- Dataset 4: HCAHPS measure inventory

SELECT
    "HCAHPS Measure ID",
    "HCAHPS Question",
    "HCAHPS Answer Description",
    "Start Date",
    "End Date",
    COUNT(*) AS record_count
FROM raw_hcahps
GROUP BY
    "HCAHPS Measure ID",
    "HCAHPS Question",
    "HCAHPS Answer Description",
    "Start Date",
    "End Date"
ORDER BY "HCAHPS Measure ID";

-- Dataset 4: Massachusetts HCAHPS reporting coverage

WITH selected_measures AS (
    SELECT
        "Facility ID",
        "HCAHPS Measure ID" AS measure_id,
        CASE
            WHEN "HCAHPS Measure ID" = 'H_STAR_RATING'
            THEN "Patient Survey Star Rating"
            ELSE "HCAHPS Answer Percent"
        END AS score
    FROM raw_hcahps
    WHERE "State" = 'MA'
      AND "HCAHPS Measure ID" IN (
          'H_HSP_RATING_9_10',
          'H_RECMND_DY',
          'H_STAR_RATING',
          'H_COMP_1_A_P',
          'H_COMP_2_A_P',
          'H_COMP_3_A_P',
          'H_COMP_5_A_P',
          'H_COMP_6_Y_P',
          'H_COMP_9_A_P',
          'H_CLEAN_HSP_A_P'
      )
)

SELECT
    measure_id,
    COUNT(*) AS total_records,
    COUNT(DISTINCT "Facility ID") AS unique_hospitals,
    SUM(
        CASE
            WHEN score IS NULL
              OR TRIM(score) IN
                 ('Not Available', 'Not Applicable', '')
            THEN 1 ELSE 0
        END
    ) AS missing_scores,
    SUM(
        CASE
            WHEN score IS NOT NULL
              AND TRIM(score) NOT IN
                  ('Not Available', 'Not Applicable', '')
            THEN 1 ELSE 0
        END
    ) AS reported_scores
FROM selected_measures
GROUP BY measure_id
ORDER BY measure_id;

-- Dataset 5: Healthcare Associated Infections

-- Total records
SELECT COUNT(*) AS total_records
FROM raw_infections;

-- Table structure
PRAGMA table_info(raw_infections);

-- Preview records
SELECT *
FROM raw_infections
LIMIT 5;

-- Dataset 5: Infection measure inventory

SELECT
    "Measure ID",
    "Measure Name",
    "Start Date",
    "End Date",
    COUNT(*) AS record_count
FROM raw_infections
GROUP BY
    "Measure ID",
    "Measure Name",
    "Start Date",
    "End Date"
ORDER BY "Measure ID";


-- Dataset 5: Massachusetts infection reporting coverage

SELECT
    "Measure ID",
    "Measure Name",
    COUNT(*) AS total_records,
    COUNT(DISTINCT "Facility ID") AS unique_hospitals,
    SUM(
        CASE
            WHEN "Score" IS NULL
              OR TRIM("Score") IN
                 ('Not Available', 'Not Applicable', '')
            THEN 1 ELSE 0
        END
    ) AS missing_scores,
    SUM(
        CASE
            WHEN "Score" IS NOT NULL
              AND TRIM("Score") NOT IN
                  ('Not Available', 'Not Applicable', '')
              THEN 1 ELSE 0
        END
    ) AS reported_scores
FROM raw_infections
WHERE "State" = 'MA'
AND "Measure ID" IN (
    'HAI_1_SIR',
    'HAI_2_SIR',
    'HAI_3_SIR',
    'HAI_4_SIR',
    'HAI_5_SIR',
    'HAI_6_SIR'
)
GROUP BY "Measure ID", "Measure Name"
ORDER BY "Measure ID";  

-- Dataset 6: Inspect table structure
SELECT COUNT(*) AS total_records
FROM raw_complications;


PRAGMA table_info(raw_complications);

-- Preview sample records
SELECT *
FROM raw_complications
LIMIT 5;

-- Dataset 6: Complications and mortality measure inventory

SELECT
    "Measure ID",
    "Measure Name",
    "Start Date",
    "End Date",
    COUNT(*) AS record_count
FROM raw_complications
GROUP BY
    "Measure ID",
    "Measure Name",
    "Start Date",
    "End Date"
ORDER BY "Measure ID";

-- Dataset 6: Massachusetts reporting coverage

SELECT
    "Measure ID",
    "Measure Name",
    COUNT(*) AS total_records,
    COUNT(DISTINCT "Facility ID") AS unique_hospitals,
    SUM(
        CASE
            WHEN "Score" IS NULL
              OR TRIM("Score") IN
                 ('Not Available', 'Not Applicable', '')
            THEN 1 ELSE 0
        END
    ) AS missing_scores,
    SUM(
        CASE
            WHEN "Score" IS NOT NULL
              AND TRIM("Score") NOT IN
                  ('Not Available', 'Not Applicable', '')
            THEN 1 ELSE 0
        END
    ) AS reported_scores
FROM raw_complications
WHERE "State" = 'MA'
GROUP BY "Measure ID", "Measure Name"
ORDER BY "Measure ID";



















