-- National readmission benchmarks
SELECT COUNT(*) AS total_records
FROM raw_readmissions_national;

PRAGMA table_info(raw_readmissions_national);

SELECT *
FROM raw_readmissions_national
LIMIT 5;

-- National readmission benchmark inventory

SELECT
    "Measure ID",
    "Measure Name",
    "National Rate",
    "Start Date",
    "End Date"
FROM raw_readmissions_national
ORDER BY "Measure ID";

-- Check for duplicate benchmark records

SELECT
    "Measure ID",
    "Start Date",
    "End Date",
    COUNT(*) AS record_count
FROM raw_readmissions_national
GROUP BY
    "Measure ID",
    "Start Date",
    "End Date"
HAVING COUNT(*) > 1;

-- Benchmark 2: State readmissions

-- Total record count
SELECT COUNT(*) AS total_records
FROM raw_readmissions_state;

-- Table structure
PRAGMA table_info(raw_readmissions_state);

-- Sample records
SELECT *
FROM raw_readmissions_state
LIMIT 5;

-- Massachusetts readmission performance distribution

SELECT *
FROM raw_readmissions_state
WHERE "State" = 'MA'
ORDER BY "Measure ID";

-- Check for duplicate state benchmark records

SELECT
    "State",
    "Measure ID",
    "Start Date",
    "End Date",
    COUNT(*) AS record_count
FROM raw_readmissions_state
GROUP BY
    "State",
    "Measure ID",
    "Start Date",
    "End Date"
HAVING COUNT(*) > 1;

-- Benchmark 3: National timely and effective care

-- Total record count
SELECT COUNT(*) AS total_records
FROM raw_timely_care_national;

-- Table structure
PRAGMA table_info(raw_timely_care_national);

-- Sample records
SELECT *
FROM raw_timely_care_national
LIMIT 5;

-- National timely care benchmark inventory

SELECT
    "Measure ID",
    "Measure Name",
    "Category",
    "Score",
    "Start Date",
    "End Date"
FROM raw_timely_care_national
ORDER BY "Measure ID";

-- Check for duplicate national timely care benchmarks

SELECT
    "Measure ID",
    "Start Date",
    "End Date",
    COUNT(*) AS record_count
FROM raw_timely_care_national
GROUP BY
    "Measure ID",
    "Start Date",
    "End Date"
HAVING COUNT(*) > 1;

-- Benchmark 4: State timely and effective care

-- Total record count
SELECT COUNT(*) AS total_records
FROM raw_timely_care_state;

-- Table structure
PRAGMA table_info(raw_timely_care_state);

-- Sample records
SELECT *
FROM raw_timely_care_state
LIMIT 5;


-- Massachusetts timely care benchmark inventory

SELECT
    "Measure ID",
    "Measure Name",
    "Score",
    "Start Date",
    "End Date"
FROM raw_timely_care_state
WHERE "State" = 'MA'
ORDER BY "Measure ID";

-- Check for duplicate state timely care benchmarks

SELECT
    "State",
    "Measure ID",
    "Start Date",
    "End Date",
    COUNT(*) AS record_count
FROM raw_timely_care_state
GROUP BY
    "State",
    "Measure ID",
    "Start Date",
    "End Date"
HAVING COUNT(*) > 1;

-- Benchmark 5: National HCAHPS

-- Total record count
SELECT COUNT(*) AS total_records
FROM raw_hcahps_national;

-- Table structure
PRAGMA table_info(raw_hcahps_national);

-- Sample records
SELECT *
FROM raw_hcahps_national
LIMIT 5;

-- National HCAHPS selected benchmark inventory

SELECT
    "HCAHPS Measure ID",
    "HCAHPS Question",
    "HCAHPS Answer Percent" AS national_benchmark,
    "Start Date",
    "End Date"
FROM raw_hcahps_national
WHERE "HCAHPS Measure ID" IN (
    'H_HSP_RATING_9_10',
    'H_RECMND_DY',
    'H_COMP_1_A_P',
    'H_COMP_2_A_P',
    'H_COMP_3_A_P',
    'H_COMP_5_A_P',
    'H_COMP_6_Y_P',
    'H_COMP_9_A_P',
    'H_CLEAN_HSP_A_P',
    'H_STAR_RATING'
)
ORDER BY "HCAHPS Measure ID";

-- Check for duplicate national HCAHPS benchmarks

SELECT
    "HCAHPS Measure ID",
    "Start Date",
    "End Date",
    COUNT(*) AS record_count
FROM raw_hcahps_national
GROUP BY
    "HCAHPS Measure ID",
    "Start Date",
    "End Date"
HAVING COUNT(*) > 1;

-- Benchmark 6: State HCAHPS

-- Total record count
SELECT COUNT(*) AS total_records
FROM raw_hcahps_state;

-- Table structure
PRAGMA table_info(raw_hcahps_state);

-- Sample records
SELECT *
FROM raw_hcahps_state
LIMIT 5;


-- Massachusetts HCAHPS selected benchmarks

SELECT
    "HCAHPS Measure ID",
    "HCAHPS Question",
    "HCAHPS Answer Percent" AS state_benchmark,
    "Start Date",
    "End Date"
FROM raw_hcahps_state
WHERE "State" = 'MA'
AND "HCAHPS Measure ID" IN (
    'H_HSP_RATING_9_10',
    'H_RECMND_DY',
    'H_COMP_1_A_P',
    'H_COMP_2_A_P',
    'H_COMP_3_A_P',
    'H_COMP_5_A_P',
    'H_COMP_6_Y_P',
    'H_COMP_9_A_P',
    'H_CLEAN_HSP_A_P'
)
ORDER BY "HCAHPS Measure ID";

-- Check for duplicate state HCAHPS benchmarks

SELECT
    "State",
    "HCAHPS Measure ID",
    "Start Date",
    "End Date",
    COUNT(*) AS record_count
FROM raw_hcahps_state
GROUP BY
    "State",
    "HCAHPS Measure ID",
    "Start Date",
    "End Date"
HAVING COUNT(*) > 1;

-- Benchmark 7: National healthcare-associated infections

-- Total record count
SELECT COUNT(*) AS total_records
FROM raw_infections_national;

-- Table structure
PRAGMA table_info(raw_infections_national);

-- Sample records
SELECT *
FROM raw_infections_national
LIMIT 5;

-- National infection benchmark inventory

SELECT
    "Measure ID",
    "Measure Name",
    "Score" AS national_benchmark,
    "Start Date",
    "End Date"
FROM raw_infections_national
ORDER BY "Measure ID";

-- Check for duplicate national infection benchmarks

SELECT
    "Measure ID",
    "Start Date",
    "End Date",
    COUNT(*) AS record_count
FROM raw_infections_national
GROUP BY
    "Measure ID",
    "Start Date",
    "End Date"
HAVING COUNT(*) > 1;

-- Benchmark 8: State healthcare-associated infections

-- Total record count
SELECT COUNT(*) AS total_records
FROM raw_infections_state;

-- Table structure
PRAGMA table_info(raw_infections_state);

-- Sample records
SELECT *
FROM raw_infections_state
LIMIT 5;

-- Massachusetts infection benchmark inventory

SELECT
    "Measure ID",
    "Measure Name",
    "Score" AS state_benchmark,
    "Start Date",
    "End Date"
FROM raw_infections_state
WHERE "State" = 'MA'
ORDER BY "Measure ID";

-- Check for duplicate state infection benchmarks

SELECT
    "State",
    "Measure ID",
    "Start Date",
    "End Date",
    COUNT(*) AS record_count
FROM raw_infections_state
GROUP BY
    "State",
    "Measure ID",
    "Start Date",
    "End Date"
HAVING COUNT(*) > 1;

-- Benchmark 9: National complications and deaths

-- Total record count
SELECT COUNT(*) AS total_records
FROM raw_complications_national;

-- Table structure
PRAGMA table_info(raw_complications_national);

-- Sample records
SELECT *
FROM raw_complications_national
LIMIT 5;

-- National complications and deaths benchmark inventory

SELECT
    "Measure ID",
    "Measure Name",
    "National Rate" AS national_benchmark,
    "Start Date",
    "End Date"
FROM raw_complications_national
ORDER BY "Measure ID";


-- Check for duplicate national complications benchmarks

SELECT
    "Measure ID",
    "Start Date",
    "End Date",
    COUNT(*) AS record_count
FROM raw_complications_national
GROUP BY
    "Measure ID",
    "Start Date",
    "End Date"
HAVING COUNT(*) > 1;

-- Benchmark 10: State complications and deaths

-- Total record count
SELECT COUNT(*) AS total_records
FROM raw_complications_state;

-- Table structure
PRAGMA table_info(raw_complications_state);

-- Sample records
SELECT *
FROM raw_complications_state
LIMIT 5;

-- Massachusetts complications and deaths benchmark inventory

SELECT
    "Measure ID",
    "Measure Name",
    "Number of Hospitals Worse",
    "Number of Hospitals Same",
    "Number of Hospitals Better",
    "Number of Hospitals Too Few",
    "Start Date",
    "End Date"
FROM raw_complications_state
WHERE "State" = 'MA'
ORDER BY "Measure ID";

-- Check for duplicate state complications benchmarks

SELECT
    "State",
    "Measure ID",
    "Start Date",
    "End Date",
    COUNT(*) AS record_count
FROM raw_complications_state
GROUP BY
    "State",
    "Measure ID",
    "Start Date",
    "End Date"
HAVING COUNT(*) > 1;



















































































































































