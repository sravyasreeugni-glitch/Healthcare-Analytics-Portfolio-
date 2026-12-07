-- Calculate total and average patient healthcare expenses
SELECT
    ROUND(SUM(HEALTHCARE_EXPENSES), 2) AS total_expenses,
    ROUND(AVG(HEALTHCARE_EXPENSES), 2) AS avg_expenses
FROM patients;


--Query 22 — Average encounter cost by encounter class
-
SELECT ENCOUNTERCLASS,
       COUNT(*) AS encounter_count,
       ROUND(AVG(TOTAL_CLAIM_COST), 2) AS avg_cost
FROM encounters
GROUP BY ENCOUNTERCLASS
ORDER BY avg_cost DESC;

--Query 23 — Patients with three or more emergency visits
SELECT PATIENT,
       COUNT(*) AS emergency_visits
FROM encounters
WHERE ENCOUNTERCLASS = 'emergency'
GROUP BY PATIENT
HAVING COUNT(*) >= 3
ORDER BY emergency_visits DESC;

--Query 24 — Monthly encounter volume
SELECT STRFTIME('%Y-%m', START) AS encounter_month,
       COUNT(*) AS total_encounters
FROM encounters
GROUP BY encounter_month
ORDER BY encounter_month;

--Query 25 — Most common conditions by unique patient count
-- Count distinct patients for each condition
-
SELECT CODE,
       DESCRIPTION,
       COUNT(DISTINCT PATIENT) AS patient_count
FROM conditions
GROUP BY CODE, DESCRIPTION
ORDER BY patient_count DESC
LIMIT 10;

--Query 26 — Average encounter duration by encounter class
SELECT ENCOUNTERCLASS,
       ROUND(
           AVG(
               (JULIANDAY(STOP) - JULIANDAY(START)) * 24
           ), 2
       ) AS avg_duration_hours
FROM encounters
WHERE JULIANDAY(STOP) >= JULIANDAY(START)
GROUP BY ENCOUNTERCLASS;

--Query 27 — Average inpatient length of stay

-- Calculate inpatient ALOS in days
SELECT
    COUNT(*) AS inpatient_encounters,
    ROUND(
        AVG(JULIANDAY(STOP) - JULIANDAY(START)),
        2
    ) AS average_los_days
FROM encounters
WHERE ENCOUNTERCLASS = 'inpatient'
AND JULIANDAY(STOP) >= JULIANDAY(START);

---Query 28 — Categorize encounters by cost
-- Classify encounters into cost categories
SELECT Id,
       TOTAL_CLAIM_COST,
       CASE
           WHEN TOTAL_CLAIM_COST IS NULL THEN 'Missing'
           WHEN TOTAL_CLAIM_COST < 0 THEN 'Invalid'
           WHEN TOTAL_CLAIM_COST < 500 THEN 'Low'
           WHEN TOTAL_CLAIM_COST < 5000 THEN 'Medium'
           ELSE 'High'
       END AS cost_category
FROM encounters;

 --Query 29 — Patient age groups
 -- Calculate age groups as of the latest encounter date
SELECT
    CASE
        WHEN age IS NULL OR age < 0 THEN 'Unknown'
        WHEN age < 18 THEN '0-17'
        WHEN age < 40 THEN '18-39'
        WHEN age < 65 THEN '40-64'
        ELSE '65+'
    END AS age_group,
    COUNT(*) AS patient_count
FROM (
    SELECT
        CAST(STRFTIME('%Y', ref_date) AS INTEGER)
        - CAST(STRFTIME('%Y', BIRTHDATE) AS INTEGER)
        - (
            STRFTIME('%m-%d', ref_date)
            < STRFTIME('%m-%d', BIRTHDATE)
        ) AS age
    FROM patients
    CROSS JOIN (
        SELECT DATE(MAX(START)) AS ref_date
        FROM encounters
    )
)
GROUP BY age_group;

--Query 30 — Count missing birth dates
---Measure birth date completeness
SELECT COUNT(*) AS total_records,
       SUM(
           CASE
               WHEN BIRTHDATE IS NULL
               OR TRIM(BIRTHDATE) = ''
               THEN 1
               ELSE 0
           END
       ) AS missing_birthdates
FROM patients;

--Query 31 — Calculate birth date completeness percentage
------Calculate percentage of populated birth dates
SELECT
    ROUND(
        100.0 * SUM(
            CASE
                WHEN BIRTHDATE IS NOT NULL
                AND TRIM(BIRTHDATE) <> ''
                THEN 1
                ELSE 0
            END
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS completeness_percentage
FROM patients;

--Query 32 — Combine patient demographics and encounters
-- Connect patients with their healthcare encounters
SELECT p.Id AS patient_id,
       p.FIRST,
       p.LAST,
       p.GENDER,
       e.Id AS encounter_id,
       e.ENCOUNTERCLASS,
       e.START
FROM patients AS p
INNER JOIN encounters AS e
    ON p.Id = e.PATIENT;

---Query 33 — Encounter count by gender
-- Analyze healthcare utilization by gender
SELECT p.GENDER,
       COUNT(*) AS encounter_count
FROM patients AS p
INNER JOIN encounters AS e
    ON p.Id = e.PATIENT
GROUP BY p.GENDER;

--Query 34 — Combine conditions with encounter details
-- Analyze conditions documented during encounters
SELECT e.Id AS encounter_id,
       e.ENCOUNTERCLASS,
       c.CODE,
       c.DESCRIPTION
FROM encounters AS e
INNER JOIN conditions AS c
    ON e.Id = c.ENCOUNTER;

	
--Query 35 — Identify patients with diabetes
-- Retrieve unique patients with diabetes-related records
SELECT DISTINCT
       p.Id,
       p.FIRST,
       p.LAST,
       p.GENDER
FROM patients AS p
INNER JOIN conditions AS c
    ON p.Id = c.PATIENT
WHERE c.DESCRIPTION LIKE '%diabetes%';

--Query 36 — Combine patient information and HbA1c results
-- Retrieve patient-level HbA1c observations
SELECT p.Id,
       p.GENDER,
       o.DATE,
       o.DESCRIPTION,
       o.VALUE,
       o.UNITS
FROM patients AS p
INNER JOIN observations AS o
    ON p.Id = o.PATIENT
WHERE o.CODE = '4548-4'
ORDER BY p.Id, o.DATE;

--Query 37 — Encounter counts for every patient
-- Include patients even if they have no encounters
SELECT p.Id,
       COUNT(e.Id) AS encounter_count
FROM patients AS p
LEFT JOIN encounters AS e
    ON p.Id = e.PATIENT
GROUP BY p.Id
ORDER BY encounter_count DESC;

--Query 38 — Patients with no encounters
-- Identify patients without matching encounter records
SELECT p.Id,
       p.FIRST,
       p.LAST
FROM patients AS p
LEFT JOIN encounters AS e
    ON p.Id = e.PATIENT
WHERE e.PATIENT IS NULL;

--Query 39 — Patients with diabetes but no HbA1c result
-- Identify potential HbA1c testing gaps
SELECT DISTINCT
       c.PATIENT AS patient_id
FROM conditions AS c
LEFT JOIN observations AS o
    ON c.PATIENT = o.PATIENT
    AND o.CODE = '4548-4'
WHERE c.DESCRIPTION LIKE '%diabetes%'
AND o.PATIENT IS NULL;

----Query 40 — Identify orphan condition records
SELECT c.PATIENT,
       c.CODE,
       c.DESCRIPTION
FROM conditions AS c
LEFT JOIN patients AS p
    ON c.PATIENT = p.Id
WHERE p.Id IS NULL
AND c.PATIENT IS NOT NULL
AND TRIM(c.PATIENT) <> '';


















