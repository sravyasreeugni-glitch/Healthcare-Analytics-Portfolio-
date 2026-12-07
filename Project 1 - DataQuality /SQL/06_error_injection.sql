---Preview 20 eligible patient records

SELECT Id, BIRTHDATE
FROM patients
WHERE BIRTHDATE IS NOT NULL
AND TRIM(BIRTHDATE) <> ''
ORDER BY Id, rowid
LIMIT 20;


----Error injection 1: Introduce 20 missing birth dates

UPDATE patients
SET BIRTHDATE = ''
WHERE rowid IN (
    SELECT rowid
    FROM patients
    WHERE BIRTHDATE IS NOT NULL
    AND TRIM(BIRTHDATE) <> ''
    ORDER BY Id, rowid
    LIMIT 20
);


-- Verify missing birth dates after error injection

SELECT COUNT(*) AS missing_birthdates
FROM patients
WHERE BIRTHDATE IS NULL
OR TRIM(BIRTHDATE) = '';

--Error injection 2 — Introduce 15 invalid encounter dates

-- — Preview 15 valid encounters



SELECT Id, PATIENT, START, STOP
FROM encounters
WHERE JULIANDAY(STOP) >= JULIANDAY(START)
ORDER BY Id, rowid
LIMIT 15;

--Injection 02: Invalid encounter chronology

UPDATE encounters
SET STOP = DATETIME(START, '-1 day')
WHERE rowid IN (
    SELECT rowid
    FROM encounters
    WHERE JULIANDAY(STOP) >= JULIANDAY(START)
    ORDER BY Id, rowid
    LIMIT 15
);

---- Validate injection 02

SELECT COUNT(*) AS invalid_encounter_dates
FROM encounters
WHERE JULIANDAY(STOP) < JULIANDAY(START);

--Preview 10 patients for duplication

SELECT Id, FIRST, LAST, BIRTHDATE
FROM patients
WHERE Id IS NOT NULL
AND TRIM(Id) <> ''
AND BIRTHDATE IS NOT NULL
AND TRIM(BIRTHDATE) <> ''
ORDER BY Id, rowid
LIMIT 10;

---Injection 03: Duplicate 10 patient records

INSERT INTO patients
SELECT *
FROM patients
WHERE Id IS NOT NULL
AND TRIM(Id) <> ''
AND BIRTHDATE IS NOT NULL
AND TRIM(BIRTHDATE) <> ''
ORDER BY Id, rowid
LIMIT 10;


-- Validate injection 03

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


-- Preview conditions for error injection

SELECT *
FROM conditions
WHERE PATIENT IN (
    SELECT Id FROM patients
)
ORDER BY rowid
LIMIT 10;


-- Injection 04: Introduce 10 orphan condition records

INSERT INTO conditions (
    START,
    STOP,
    PATIENT,
    ENCOUNTER,
    SYSTEM,
    CODE,
    DESCRIPTION
)
SELECT
    START,
    STOP,
    'INVALID_PATIENT_' || rowid,
    ENCOUNTER,
    SYSTEM,
    CODE,
    DESCRIPTION
FROM conditions
WHERE PATIENT IN (
    SELECT Id FROM patients
)
ORDER BY rowid
LIMIT 10;


-- Validate injection 04

SELECT COUNT(*) AS orphan_conditions
FROM conditions AS c
WHERE c.PATIENT IS NOT NULL
AND TRIM(c.PATIENT) <> ''
AND NOT EXISTS (
    SELECT 1
    FROM patients AS p
    WHERE p.Id = c.PATIENT
);

----Verify total condition records
SELECT COUNT(*) AS total_conditions
FROM conditions;































