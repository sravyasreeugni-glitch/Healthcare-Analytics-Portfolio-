---Query 1 — Count records across five core tables


SELECT 'patients' AS table_name,
       COUNT(*) AS total_records
FROM patients

UNION ALL

SELECT 'encounters', COUNT(*)
FROM encounters

UNION ALL

SELECT 'conditions', COUNT(*)
FROM conditions

UNION ALL

SELECT 'observations', COUNT(*)
FROM observations

UNION ALL

SELECT 'medications', COUNT(*)
FROM medications;

---Query 2 — Patient demographics

SELECT GENDER,
       COUNT(*) AS patient_count
FROM patients
GROUP BY GENDER;

---Query 3 — Encounter distribution

SELECT ENCOUNTERCLASS,
       COUNT(*) AS encounter_count
FROM encounters
GROUP BY ENCOUNTERCLASS
ORDER BY encounter_count DESC;

---Query 4 — Dataset date range

SELECT
    MIN(START) AS earliest_encounter,
    MAX(START) AS latest_encounter
FROM encounters;

---Query 5 — Patient identifier profiling

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT Id) AS unique_ids,
    SUM(
        CASE
            WHEN Id IS NULL OR TRIM(Id) = ''
            THEN 1
            ELSE 0
        END
    ) AS missing_ids
FROM patients;


--Query 6 — Healthcare cost profiling

SELECT
    ROUND(SUM(TOTAL_CLAIM_COST), 2)
        AS total_claim_cost,
    ROUND(AVG(TOTAL_CLAIM_COST), 2)
        AS average_claim_cost,
    MIN(TOTAL_CLAIM_COST)
        AS minimum_claim_cost,
    MAX(TOTAL_CLAIM_COST)
        AS maximum_claim_cost
FROM encounters;

























