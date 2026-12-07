
-
-- ============================================================
-- PROJECT: Clinical Data Quality Scorecard
-- SCRIPT: 07_data_quality_validation.sql
-- DATASET: Synthea Synthetic Healthcare Data
-- PURPOSE: Identify and investigate clinical data quality issues
-- TOTAL VALIDATION RULES: 15
-- EXECUTION TYPE: Read-only
-- ============================================================


-- ============================================================
-- DQ01: Missing Birth Dates
-- Table: patients
-- Dimension: Completeness
-- Severity: High
-- Objective: Identify patients with missing birth dates.
-- Clinical Impact: Inaccurate age-based screening and reporting.
-- Suggested Fix: Verify birth dates against registration records.
-- Expected Dirty Database Failures: 20
-- ============================================================

SELECT rowid AS record_id,
       Id,
       FIRST,
       LAST,
       BIRTHDATE
FROM patients
WHERE BIRTHDATE IS NULL
OR TRIM(BIRTHDATE) = '';


-- ============================================================
-- DQ02: Invalid Encounter Chronology
-- Table: encounters
-- Dimension: Consistency
-- Severity: High
-- Objective: Identify encounters ending before they begin.
-- Clinical Impact: Incorrect length of stay and utilization metrics.
-- Suggested Fix: Verify admission and discharge timestamps.
-- Expected Dirty Database Failures: 15
-- ============================================================

SELECT rowid AS record_id,
       Id,
       PATIENT,
       START,
       STOP,
       ROUND(
           JULIANDAY(STOP) - JULIANDAY(START), 2
       ) AS length_of_stay_days
FROM encounters
WHERE JULIANDAY(STOP) < JULIANDAY(START);


-- ============================================================
-- DQ03: Duplicate Patient Identifiers
-- Table: patients
-- Dimension: Uniqueness
-- Severity: High
-- Objective: Identify excess duplicate patient records.
-- Clinical Impact: Inflated patient counts and fragmented histories.
-- Suggested Fix: Investigate and reconcile duplicate identities.
-- Expected Dirty Database Failures: 10
-- ============================================================

WITH ranked_patients AS (
    SELECT rowid AS record_id,
           Id,
           FIRST,
           LAST,
           BIRTHDATE,
           ROW_NUMBER() OVER (
               PARTITION BY Id
               ORDER BY rowid
           ) AS rn
    FROM patients
    WHERE Id IS NOT NULL
    AND TRIM(Id) <> ''
)

SELECT record_id,
       Id,
       FIRST,
       LAST,
       BIRTHDATE,
       rn
FROM ranked_patients
WHERE rn > 1;


-- ============================================================
-- DQ04: Orphan Condition Records
-- Tables: conditions, patients
-- Dimension: Referential Integrity
-- Severity: High
-- Objective: Identify conditions linked to nonexistent patients.
-- Clinical Impact: Inaccurate disease prevalence and histories.
-- Suggested Fix: Verify and restore correct patient identifiers.
-- Expected Dirty Database Failures: 10
-- ============================================================

SELECT c.rowid AS record_id,
       c.PATIENT,
       c.ENCOUNTER,
       c.CODE,
       c.DESCRIPTION,
       c.START
FROM conditions AS c
WHERE c.PATIENT IS NOT NULL
AND TRIM(c.PATIENT) <> ''
AND NOT EXISTS (
    SELECT 1
    FROM patients AS p
    WHERE p.Id = c.PATIENT
);


-- ============================================================
-- DQ05: Missing Patient Identifiers
-- Table: patients
-- Dimension: Completeness
-- Severity: High
-- Objective: Identify patient records without identifiers.
-- Clinical Impact: Patient identification and record linkage errors.
-- Suggested Fix: Reconcile identifiers with registration records.
-- Expected Dirty Database Failures: 0
-- ============================================================

SELECT rowid AS record_id,
       Id,
       FIRST,
       LAST
FROM patients
WHERE Id IS NULL
OR TRIM(Id) = '';


-- ============================================================
-- DQ06: Missing Patient Gender
-- Table: patients
-- Dimension: Completeness
-- Severity: Medium
-- Objective: Identify missing demographic gender values.
-- Clinical Impact: Incomplete demographic reporting.
-- Suggested Fix: Verify the field against the source record.
-- Expected Dirty Database Failures: 0
-- ============================================================

SELECT rowid AS record_id,
       Id,
       GENDER
FROM patients
WHERE GENDER IS NULL
OR TRIM(GENDER) = '';


-- ============================================================
-- DQ07: Missing Encounter Patient Identifiers
-- Table: encounters
-- Dimension: Completeness
-- Severity: High
-- Objective: Identify encounters without patient identifiers.
-- Clinical Impact: Incomplete patient encounter histories.
-- Suggested Fix: Reconcile encounters with patient records.
-- Expected Dirty Database Failures: 0
-- ============================================================

SELECT rowid AS record_id,
       Id,
       PATIENT,
       START,
       ENCOUNTERCLASS
FROM encounters
WHERE PATIENT IS NULL
OR TRIM(PATIENT) = '';


-- ============================================================
-- DQ08: Invalid or Future Birth Dates
-- Table: patients
-- Dimension: Validity
-- Severity: High
-- Objective: Identify invalid or future birth dates.
-- Clinical Impact: Incorrect age calculations and eligibility.
-- Suggested Fix: Verify and standardize birth date values.
-- Expected Format: YYYY-MM-DD
-- Expected Dirty Database Failures: 0
-- ============================================================

SELECT rowid AS record_id,
       Id,
       BIRTHDATE
FROM patients
WHERE BIRTHDATE IS NOT NULL
AND TRIM(BIRTHDATE) <> ''
AND (
    DATE(BIRTHDATE, '+0 days') IS NULL
    OR DATE(BIRTHDATE, '+0 days') <> BIRTHDATE
    OR DATE(BIRTHDATE) > DATE('now')
);


-- ============================================================
-- DQ09: Invalid Encounter Timestamps
-- Table: encounters
-- Dimension: Validity
-- Severity: High
-- Objective: Identify missing or unparseable timestamps.
-- Clinical Impact: Unreliable utilization and duration metrics.
-- Suggested Fix: Retrieve or correct encounter timestamps.
-- Expected Dirty Database Failures: 0
-- ============================================================

SELECT rowid AS record_id,
       Id,
       PATIENT,
       START,
       STOP
FROM encounters
WHERE JULIANDAY(START) IS NULL
OR JULIANDAY(STOP) IS NULL;


-- ============================================================
-- DQ10: Negative Encounter Costs
-- Table: encounters
-- Dimension: Validity
-- Severity: Medium
-- Objective: Identify unexpected negative financial values.
-- Clinical Impact: Potentially inaccurate financial reporting.
-- Suggested Fix: Reconcile amounts with billing records.
-- Limitation: Negative values may represent legitimate
-- adjustments or refunds in real-world billing systems.
-- Expected Dirty Database Failures: 0
-- ============================================================

SELECT rowid AS record_id,
       Id,
       PATIENT,
       BASE_ENCOUNTER_COST,
       TOTAL_CLAIM_COST,
       PAYER_COVERAGE
FROM encounters
WHERE BASE_ENCOUNTER_COST < 0
OR TOTAL_CLAIM_COST < 0
OR PAYER_COVERAGE < 0;


-- ============================================================
-- DQ11: Duplicate Encounter Identifiers
-- Table: encounters
-- Dimension: Uniqueness
-- Severity: High
-- Objective: Identify excess duplicate encounter records.
-- Clinical Impact: Inflated utilization and financial metrics.
-- Suggested Fix: Investigate and reconcile duplicate encounters.
-- Expected Dirty Database Failures: 0
-- ============================================================

WITH ranked_encounters AS (
    SELECT rowid AS record_id,
           Id,
           PATIENT,
           START,
           STOP,
           ROW_NUMBER() OVER (
               PARTITION BY Id
               ORDER BY rowid
           ) AS rn
    FROM encounters
    WHERE Id IS NOT NULL
    AND TRIM(Id) <> ''
)

SELECT record_id,
       Id,
       PATIENT,
       START,
       STOP,
       rn
FROM ranked_encounters
WHERE rn > 1;


-- ============================================================
-- DQ12: Orphan Encounter Records
-- Tables: encounters, patients
-- Dimension: Referential Integrity
-- Severity: High
-- Objective: Identify encounters linked to nonexistent patients.
-- Clinical Impact: Incomplete patient histories and reporting.
-- Suggested Fix: Restore the correct patient relationship.
-- Expected Dirty Database Failures: 0
-- ============================================================

SELECT e.rowid AS record_id,
       e.Id,
       e.PATIENT,
       e.START
FROM encounters AS e
WHERE e.PATIENT IS NOT NULL
AND TRIM(e.PATIENT) <> ''
AND NOT EXISTS (
    SELECT 1
    FROM patients AS p
    WHERE p.Id = e.PATIENT
);


-- ============================================================
-- DQ13: Orphan Observation Records
-- Tables: observations, encounters
-- Dimension: Referential Integrity
-- Severity: High
-- Objective: Identify observations linked to nonexistent encounters.
-- Clinical Impact: Loss of clinical context for observations.
-- Suggested Fix: Verify and restore encounter identifiers.
-- Expected Dirty Database Failures: 0
-- ============================================================

SELECT o.rowid AS record_id,
       o.PATIENT,
       o.ENCOUNTER,
       o.DESCRIPTION,
       o.DATE
FROM observations AS o
WHERE o.ENCOUNTER IS NOT NULL
AND TRIM(o.ENCOUNTER) <> ''
AND NOT EXISTS (
    SELECT 1
    FROM encounters AS e
    WHERE e.Id = o.ENCOUNTER
);


-- ============================================================
-- DQ14: Orphan Medication Records
-- Tables: medications, patients
-- Dimension: Referential Integrity
-- Severity: High
-- Objective: Identify medications linked to nonexistent patients.
-- Clinical Impact: Incomplete medication histories and safety risks.
-- Suggested Fix: Reconcile medications with patient records.
-- Expected Dirty Database Failures: 0
-- ============================================================

SELECT m.rowid AS record_id,
       m.PATIENT,
       m.ENCOUNTER,
       m.DESCRIPTION,
       m.START
FROM medications AS m
WHERE m.PATIENT IS NOT NULL
AND TRIM(m.PATIENT) <> ''
AND NOT EXISTS (
    SELECT 1
    FROM patients AS p
    WHERE p.Id = m.PATIENT
);


-- ============================================================
-- DQ15: Condition-Encounter Patient Mismatch
-- Tables: conditions, encounters
-- Dimension: Consistency
-- Severity: High
-- Objective: Identify conditions with conflicting patient
-- identifiers in their associated encounter records.
-- Clinical Impact: Incorrect attribution of clinical diagnoses.
-- Suggested Fix: Verify patient and encounter relationships.
-- Method: EXISTS prevents duplicate encounter matches from
-- inflating the number of failed condition records.
-- Expected Dirty Database Failures: 10
-- ============================================================

SELECT c.rowid AS record_id,
       c.PATIENT AS condition_patient,
       c.ENCOUNTER,
       c.DESCRIPTION
FROM conditions AS c
WHERE c.PATIENT IS NOT NULL
AND TRIM(c.PATIENT) <> ''
AND EXISTS (
    SELECT 1
    FROM encounters AS e
    WHERE e.Id = c.ENCOUNTER
    AND e.PATIENT IS NOT NULL
    AND TRIM(e.PATIENT) <> ''
    AND e.PATIENT <> c.PATIENT
);


-- ============================================================
-- END OF CLINICAL DATA QUALITY VALIDATION ENGINE
-- ============================================================
--
-- METHODOLOGY NOTES:
--
-- 1. All validation queries are read-only.
--
-- 2. Identical validation rules are applied to both the
--    clean and intentionally corrupted databases.
--
-- 3. Each query returns records that violate its rule.
--
-- 4. Duplicate checks count excess duplicate records.
--
-- 5. Missing identifiers and orphan records are evaluated
--    separately.
--
-- 6. One record may violate multiple validation rules.
--
-- 7. Severity classifications are project-defined.
--
-- 8. Accuracy and timeliness cannot be fully assessed
--    without independent reference data and documentation
--    timestamps.
--
-- 9. Zero detected violations does not guarantee perfect
--    data quality.
--
-- 10. Expected intentional errors: 55.
--     Expected overlapping rule violations: 10.
--     Expected total rule violations: 65.
--
-- ============================================================
