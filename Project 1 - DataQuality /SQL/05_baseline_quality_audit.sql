--DQ01 — Completeness: Missing birth dates


SELECT COUNT(*) AS missing_birthdates
FROM patients
WHERE BIRTHDATE IS NULL
OR TRIM(BIRTHDATE) = '';

--DQ02 — Consistency: Invalid encounter dates


SELECT COUNT(*) AS invalid_encounter_dates
FROM encounters
WHERE JULIANDAY(STOP) < JULIANDAY(START);

--DQ03 — Uniqueness: Duplicate patient records


SELECT COALESCE(SUM(record_count - 1), 0)
       AS duplicate_patient_records
FROM (
    SELECT Id, COUNT(*) AS record_count
    FROM patients
    WHERE Id IS NOT NULL
    AND TRIM(Id) <> ''
    GROUP BY Id
    HAVING COUNT(*) > 1
);

--DQ04 — Referential Integrity: Orphan condition records


SELECT COUNT(*) AS orphan_conditions
FROM conditions AS c
WHERE c.PATIENT IS NOT NULL
AND TRIM(c.PATIENT) <> ''
AND NOT EXISTS (
    SELECT 1
    FROM patients AS p
    WHERE p.Id = c.PATIENT
);
