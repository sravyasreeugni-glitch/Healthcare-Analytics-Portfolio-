
-- ============================================================
-- PROJECT: Clinical Data Quality Scorecard
-- SCRIPT: 08_data_quality_scorecard.sql
-- DATASET: Synthea Synthetic Healthcare Data
-- PURPOSE: Automate data quality assessment across 15 rules
-- EXECUTION TYPE: Read-only
-- ============================================================

WITH quality_audit AS (

    -- DQ01: Missing Birth Dates
    -- Dimension: Completeness

    SELECT
        'DQ01' AS rule_id,
        'Missing Birth Dates' AS rule_name,
        'Completeness' AS dimension,
        'patients' AS table_name,
        'High' AS severity,
        COUNT(*) AS total_records,
        SUM(CASE
            WHEN BIRTHDATE IS NULL OR TRIM(BIRTHDATE) = ''
            THEN 1 ELSE 0
        END) AS failed_records
    FROM patients

    UNION ALL

    -- DQ02: Invalid Encounter Chronology
    -- Dimension: Consistency

    SELECT
        'DQ02',
        'Invalid Encounter Chronology',
        'Consistency',
        'encounters',
        'High',
        COUNT(*),
        SUM(CASE
            WHEN JULIANDAY(STOP) < JULIANDAY(START)
            THEN 1 ELSE 0
        END)
    FROM encounters
    WHERE JULIANDAY(START) IS NOT NULL
    AND JULIANDAY(STOP) IS NOT NULL

    UNION ALL

    -- DQ03: Duplicate Patient Identifiers
    -- Dimension: Uniqueness

    SELECT
        'DQ03',
        'Duplicate Patient Identifiers',
        'Uniqueness',
        'patients',
        'High',
        COUNT(*),
        COUNT(*) - COUNT(DISTINCT Id)
    FROM patients
    WHERE Id IS NOT NULL
    AND TRIM(Id) <> ''

    UNION ALL

    -- DQ04: Orphan Condition Records
    -- Dimension: Referential Integrity

    SELECT
        'DQ04',
        'Orphan Condition Records',
        'Referential Integrity',
        'conditions',
        'High',
        COUNT(*),
        SUM(CASE
            WHEN NOT EXISTS (
                SELECT 1
                FROM patients AS p
                WHERE p.Id = c.PATIENT
            )
            THEN 1 ELSE 0
        END)
    FROM conditions AS c
    WHERE c.PATIENT IS NOT NULL
    AND TRIM(c.PATIENT) <> ''

    UNION ALL

    -- DQ05: Missing Patient Identifiers
    -- Dimension: Completeness

    SELECT
        'DQ05',
        'Missing Patient Identifiers',
        'Completeness',
        'patients',
        'High',
        COUNT(*),
        SUM(CASE
            WHEN Id IS NULL OR TRIM(Id) = ''
            THEN 1 ELSE 0
        END)
    FROM patients

    UNION ALL

    -- DQ06: Missing Patient Gender
    -- Dimension: Completeness

    SELECT
        'DQ06',
        'Missing Patient Gender',
        'Completeness',
        'patients',
        'Medium',
        COUNT(*),
        SUM(CASE
            WHEN GENDER IS NULL OR TRIM(GENDER) = ''
            THEN 1 ELSE 0
        END)
    FROM patients

    UNION ALL

    -- DQ07: Missing Encounter Patient Identifiers
    -- Dimension: Completeness

    SELECT
        'DQ07',
        'Missing Encounter Patient Identifiers',
        'Completeness',
        'encounters',
        'High',
        COUNT(*),
        SUM(CASE
            WHEN PATIENT IS NULL OR TRIM(PATIENT) = ''
            THEN 1 ELSE 0
        END)
    FROM encounters

    UNION ALL

    -- DQ08: Invalid or Future Birth Dates
    -- Dimension: Validity

    SELECT
        'DQ08',
        'Invalid Birth Dates',
        'Validity',
        'patients',
        'High',
        COUNT(*),
        SUM(CASE
            WHEN DATE(BIRTHDATE, '+0 days') IS NULL
            OR DATE(BIRTHDATE, '+0 days') <> BIRTHDATE
            OR DATE(BIRTHDATE) > DATE('now')
            THEN 1 ELSE 0
        END)
    FROM patients
    WHERE BIRTHDATE IS NOT NULL
    AND TRIM(BIRTHDATE) <> ''

    UNION ALL

    -- DQ09: Invalid Encounter Timestamps
    -- Dimension: Validity

    SELECT
        'DQ09',
        'Invalid Encounter Timestamps',
        'Validity',
        'encounters',
        'High',
        COUNT(*),
        SUM(CASE
            WHEN JULIANDAY(START) IS NULL
            OR JULIANDAY(STOP) IS NULL
            THEN 1 ELSE 0
        END)
    FROM encounters

    UNION ALL

    -- DQ10: Negative Encounter Costs
    -- Dimension: Validity

    SELECT
        'DQ10',
        'Negative Encounter Costs',
        'Validity',
        'encounters',
        'Medium',
        COUNT(*),
        SUM(CASE
            WHEN BASE_ENCOUNTER_COST < 0
            OR TOTAL_CLAIM_COST < 0
            OR PAYER_COVERAGE < 0
            THEN 1 ELSE 0
        END)
    FROM encounters
    WHERE BASE_ENCOUNTER_COST IS NOT NULL
    OR TOTAL_CLAIM_COST IS NOT NULL
    OR PAYER_COVERAGE IS NOT NULL

    UNION ALL

    -- DQ11: Duplicate Encounter Identifiers
    -- Dimension: Uniqueness

    SELECT
        'DQ11',
        'Duplicate Encounter Identifiers',
        'Uniqueness',
        'encounters',
        'High',
        COUNT(*),
        COUNT(*) - COUNT(DISTINCT Id)
    FROM encounters
    WHERE Id IS NOT NULL
    AND TRIM(Id) <> ''

    UNION ALL

    -- DQ12: Orphan Encounter Records
    -- Dimension: Referential Integrity

    SELECT
        'DQ12',
        'Orphan Encounter Records',
        'Referential Integrity',
        'encounters',
        'High',
        COUNT(*),
        SUM(CASE
            WHEN NOT EXISTS (
                SELECT 1
                FROM patients AS p
                WHERE p.Id = e.PATIENT
            )
            THEN 1 ELSE 0
        END)
    FROM encounters AS e
    WHERE e.PATIENT IS NOT NULL
    AND TRIM(e.PATIENT) <> ''

    UNION ALL

    -- DQ13: Orphan Observation Records
    -- Dimension: Referential Integrity

    SELECT
        'DQ13',
        'Orphan Observation Records',
        'Referential Integrity',
        'observations',
        'High',
        COUNT(*),
        SUM(CASE
            WHEN NOT EXISTS (
                SELECT 1
                FROM encounters AS e
                WHERE e.Id = o.ENCOUNTER
            )
            THEN 1 ELSE 0
        END)
    FROM observations AS o
    WHERE o.ENCOUNTER IS NOT NULL
    AND TRIM(o.ENCOUNTER) <> ''

    UNION ALL

    -- DQ14: Orphan Medication Records
    -- Dimension: Referential Integrity

    SELECT
        'DQ14',
        'Orphan Medication Records',
        'Referential Integrity',
        'medications',
        'High',
        COUNT(*),
        SUM(CASE
            WHEN NOT EXISTS (
                SELECT 1
                FROM patients AS p
                WHERE p.Id = m.PATIENT
            )
            THEN 1 ELSE 0
        END)
    FROM medications AS m
    WHERE m.PATIENT IS NOT NULL
    AND TRIM(m.PATIENT) <> ''

    UNION ALL

    -- DQ15: Condition-Encounter Patient Mismatch
    -- Dimension: Consistency
    -- EXISTS prevents duplicate encounter matches
    -- from inflating the condition record count.

    SELECT
        'DQ15',
        'Condition-Encounter Patient Mismatch',
        'Consistency',
        'conditions',
        'High',
        COUNT(*),
        SUM(CASE
            WHEN EXISTS (
                SELECT 1
                FROM encounters AS e
                WHERE e.Id = c.ENCOUNTER
                AND e.PATIENT IS NOT NULL
                AND TRIM(e.PATIENT) <> ''
                AND e.PATIENT <> c.PATIENT
            )
            THEN 1 ELSE 0
        END)
    FROM conditions AS c
    WHERE c.PATIENT IS NOT NULL
    AND TRIM(c.PATIENT) <> ''
    AND EXISTS (
        SELECT 1
        FROM encounters AS e
        WHERE e.Id = c.ENCOUNTER
        AND e.PATIENT IS NOT NULL
        AND TRIM(e.PATIENT) <> ''
    )
)

-- ============================================================
-- FINAL SCORECARD OUTPUT
-- Purpose: Calculate data quality performance metrics
-- ============================================================

SELECT
    rule_id,
    rule_name,
    dimension,
    table_name,
    severity,
    total_records,

    COALESCE(failed_records, 0) AS failed_records,

    total_records - COALESCE(failed_records, 0)
        AS passed_records,

    ROUND(
        100.0 * COALESCE(failed_records, 0)
        / NULLIF(total_records, 0), 2
    ) AS failure_rate_pct,

    ROUND(
        100.0 * (total_records - COALESCE(failed_records, 0))
        / NULLIF(total_records, 0), 2
    ) AS quality_score_pct,

    CASE
        WHEN total_records = 0 THEN 'NOT ASSESSED'
        WHEN COALESCE(failed_records, 0) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status

FROM quality_audit
ORDER BY rule_id;


-- ============================================================
-- METHODOLOGY NOTES
--
-- 1. All queries are read-only.
-- 2. Total records represent eligible records for each rule.
-- 3. Duplicate checks count excess duplicate records.
-- 4. One record may violate multiple validation rules.
-- 5. NULLIF prevents division by zero.
-- 6. Severity classifications are project-defined.
-- 7. Accuracy and timeliness are not fully assessed.
-- 8. PASS means no violations detected under a specific rule.
-- 9. Quality scores are rule-specific, not official benchmarks.
-- 10. Expected dirty database violations: 65.
--
-- END OF DATA QUALITY SCORECARD SCRIPT
-- ============================================================
