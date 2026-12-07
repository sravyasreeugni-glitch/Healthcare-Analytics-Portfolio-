--Query 41 — Encounters costing more than average
-- Identify above-average encounter costs
SELECT Id, PATIENT, TOTAL_CLAIM_COST
FROM encounters
WHERE TOTAL_CLAIM_COST > (
    SELECT AVG(TOTAL_CLAIM_COST)
    FROM encounters
);

--Query 42 — Patients with above-average healthcare expenses
-- Identify patients with above-average expenses
SELECT Id, HEALTHCARE_EXPENSES
FROM patients
WHERE HEALTHCARE_EXPENSES > (
    SELECT AVG(HEALTHCARE_EXPENSES)
    FROM patients
);

--Query 43 — Patients with emergency encounters
-- Identify patients with emergency visit history
SELECT Id, FIRST, LAST
FROM patients
WHERE Id IN (
    SELECT PATIENT
    FROM encounters
    WHERE ENCOUNTERCLASS = 'emergency'
);

--Query 44 — Patients without medication records
-- Identify patients without medication records
SELECT p.Id, p.FIRST, p.LAST
FROM patients AS p
WHERE NOT EXISTS (
    SELECT 1
    FROM medications AS m
    WHERE m.PATIENT = p.Id
);

---Query 46 — Average encounters per patient identifier
-- Calculate average encounter utilization
WITH patient_visits AS (
    SELECT PATIENT,
           COUNT(*) AS visit_count
    FROM encounters
    WHERE PATIENT IS NOT NULL
    GROUP BY PATIENT
)
SELECT ROUND(AVG(visit_count), 2)
       AS avg_visits_per_patient
FROM patient_visits;

--Query 47 — Emergency department utilization percentage
-- Calculate emergency encounter percentage
WITH encounter_summary AS (
    SELECT COUNT(*) AS total_encounters,
           SUM(
               CASE
                   WHEN ENCOUNTERCLASS = 'emergency'
                   THEN 1 ELSE 0
               END
           ) AS emergency_encounters
    FROM encounters
)
SELECT *,
       ROUND(
           100.0 * emergency_encounters
           / NULLIF(total_encounters, 0), 2
       ) AS emergency_percentage
FROM encounter_summary;

--Query 48 — Multiple CTEs: HbA1c testing coverage
-- Calculate exploratory HbA1c testing coverage
WITH diabetes_patients AS (
    SELECT DISTINCT PATIENT
    FROM conditions
    WHERE DESCRIPTION LIKE '%diabetes%'
    AND PATIENT IS NOT NULL
),
tested_patients AS (
    SELECT DISTINCT PATIENT
    FROM observations
    WHERE CODE = '4548-4'
)
SELECT
    COUNT(*) AS diabetes_patients,
    COUNT(t.PATIENT) AS tested_patients,
    COUNT(*) - COUNT(t.PATIENT) AS untested_patients,
    ROUND(
        100.0 * COUNT(t.PATIENT)
        / NULLIF(COUNT(*), 0), 2
    ) AS testing_percentage
FROM diabetes_patients AS d
LEFT JOIN tested_patients AS t
ON d.PATIENT = t.PATIENT;

--Query 49 — Total encounter cost per patient
-- Preserve encounter rows while calculating patient totals
SELECT Id,
       PATIENT,
       TOTAL_CLAIM_COST,
       SUM(TOTAL_CLAIM_COST) OVER (
           PARTITION BY PATIENT
       ) AS patient_total_cost
FROM encounters;

--Query 50 — Average encounter cost per patient
-- Compare individual encounter costs with patient averages
SELECT Id,
       PATIENT,
       TOTAL_CLAIM_COST,
       ROUND(
           AVG(TOTAL_CLAIM_COST) OVER (
               PARTITION BY PATIENT
           ), 2
       ) AS patient_avg_cost
FROM encounters;

--Query 51 — Number encounters for each patient
-- Assign sequential encounter numbers
SELECT Id,
       PATIENT,
       START,
       ROW_NUMBER() OVER (
           PARTITION BY PATIENT
           ORDER BY START, Id
       ) AS visit_number
FROM encounters;

--Query 52 — Latest encounter per patient
-- Retrieve the most recent encounter for each patient
WITH ranked_encounters AS (
    SELECT Id,
           PATIENT,
           START,
           ENCOUNTERCLASS,
           ROW_NUMBER() OVER (
               PARTITION BY PATIENT
               ORDER BY START DESC, Id
           ) AS rn
    FROM encounters
    WHERE START IS NOT NULL
    AND TRIM(START) <> ''
)
SELECT *
FROM ranked_encounters
WHERE rn = 1;

--Query 53 — Latest HbA1c result per patient
-- Retrieve the most recent HbA1c observation
WITH ranked_labs AS (
    SELECT PATIENT,
           DATE,
           VALUE,
           UNITS,
           ROW_NUMBER() OVER (
               PARTITION BY PATIENT
               ORDER BY DATE DESC, rowid DESC
           ) AS rn
    FROM observations
    WHERE CODE = '4548-4'
    AND DATE IS NOT NULL
)
SELECT PATIENT, DATE, VALUE, UNITS
FROM ranked_labs
WHERE rn = 1;

---Query 54 — Rank patients by healthcare expenses
 -- Rank patients based on healthcare expenses
SELECT Id,
       HEALTHCARE_EXPENSES,
       RANK() OVER (
           ORDER BY HEALTHCARE_EXPENSES DESC
       ) AS expense_rank
FROM patients;

--Query 55 — Compare ranking functions
-- Compare ranking methods for encounter costs
SELECT Id,
       TOTAL_CLAIM_COST,
       ROW_NUMBER() OVER (
           ORDER BY TOTAL_CLAIM_COST DESC, Id
       ) AS row_num,
       RANK() OVER (
           ORDER BY TOTAL_CLAIM_COST DESC
       ) AS cost_rank,
       DENSE_RANK() OVER (
           ORDER BY TOTAL_CLAIM_COST DESC
       ) AS dense_cost_rank
FROM encounters
ORDER BY TOTAL_CLAIM_COST DESC, Id
LIMIT 30;

--Query 56 — Previous encounter date
-- Retrieve previous encounter date for each patient
SELECT PATIENT,
       START,
       LAG(START) OVER (
           PARTITION BY PATIENT
           ORDER BY START, Id
       ) AS previous_visit
FROM encounters;

--Query 57 — Next encounter date
-- Retrieve subsequent encounter date
SELECT PATIENT,
       START,
       LEAD(START) OVER (
           PARTITION BY PATIENT
           ORDER BY START, Id
       ) AS next_visit
FROM encounters;

--Query 58 — Days between patient encounters

-- Calculate time between consecutive visits
WITH visit_history AS (
    SELECT PATIENT,
           START,
           LAG(START) OVER (
               PARTITION BY PATIENT
               ORDER BY START, Id
           ) AS previous_visit
    FROM encounters
)
SELECT *,
       ROUND(
           JULIANDAY(START)
           - JULIANDAY(previous_visit), 2
       ) AS days_between_visits
FROM visit_history;

--Query 59 — Running healthcare expenditure
-- Calculate cumulative encounter cost per patient
SELECT PATIENT,
       START,
       TOTAL_CLAIM_COST,
       ROUND(
           SUM(TOTAL_CLAIM_COST) OVER (
               PARTITION BY PATIENT
               ORDER BY START, Id
               ROWS BETWEEN UNBOUNDED PRECEDING
               AND CURRENT ROW
           ), 2
       ) AS cumulative_cost
FROM encounters;

---Query 60: 30-day hospital readmission rate
-- Calculate simplified 30-day inpatient readmission rate

WITH inpatient_encounters AS (
    SELECT Id,
           PATIENT,
           START,
           STOP
    FROM encounters
    WHERE ENCOUNTERCLASS = 'inpatient'
    AND JULIANDAY(STOP) >= JULIANDAY(START)
    AND PATIENT IS NOT NULL
    AND TRIM(PATIENT) <> ''
),

previous_discharge AS (
    SELECT *,
           LAG(STOP) OVER (
               PARTITION BY PATIENT
               ORDER BY START, Id
           ) AS previous_discharge_date
    FROM inpatient_encounters
),

readmission_flags AS (
    SELECT *,
           JULIANDAY(START)
           - JULIANDAY(previous_discharge_date)
           AS days_since_discharge,

           CASE
               WHEN JULIANDAY(START)
                    - JULIANDAY(previous_discharge_date)
                    BETWEEN 0 AND 30
               THEN 1
               ELSE 0
           END AS readmission_flag
    FROM previous_discharge
)

SELECT COUNT(*) AS inpatient_discharges,
       SUM(readmission_flag) AS readmissions,
       ROUND(
           100.0 * SUM(readmission_flag)
           / NULLIF(COUNT(*), 0), 2
       ) AS readmission_rate
FROM readmission_flags;






























































