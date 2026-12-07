----Query1_--Retrieve basic patient demographics

Select id, first, last, Birthdate, Gender 
from Patients ;

--- Quaery 2-Establish total patient record count

Select 
count (*) as Total_patients 
from patients ;

--Query-3- Identify female patient population

Select count(*) as Female_patients 
from patients 
where gender= 'F';

----Query4 - Identify Unique Encounter types 

Select distinct encounterclass 
from encounters ; 

---Query5 - identify unique clinical conditions 

select distinct code, description
from conditions ; 

--Query 6 — Patients born before 1960

SELECT Id, FIRST, LAST, BIRTHDATE
FROM patients
WHERE BIRTHDATE < '1960-01-01';

--Query 7 — Female patients born before 1960

SELECT Id, FIRST, LAST, BIRTHDATE
FROM patients
WHERE BIRTHDATE < '1960-01-01' and gender = 'F' ; 

---Query 8 - Emergency or inpatient encounters

SELECT Id, PATIENT, ENCOUNTERCLASS
FROM encounters
WHERE ENCOUNTERCLASS = 'emergency'
OR ENCOUNTERCLASS = 'inpatient';

--Query 9 — Filter multiple encounter categories using IN

SELECT Id, PATIENT, ENCOUNTERCLASS
FROM encounters
WHERE ENCOUNTERCLASS IN
('ambulatory', 'emergency', 'inpatient');

--Query 10 — Exclude wellness encounters

SELECT Id, PATIENT, ENCOUNTERCLASS
FROM encounters
WHERE ENCOUNTERCLASS <> 'wellness';

--Query 11 — Identify diabetes-related conditions

SELECT PATIENT, CODE, DESCRIPTION
FROM conditions
WHERE DESCRIPTION LIKE '%diabetes%';

--Query 12 — Identify hypertension-related conditions

SELECT PATIENT, CODE, DESCRIPTION
FROM conditions
WHERE DESCRIPTION LIKE '%hypertension%';

--Query 13 — Retrieve HbA1c laboratory results

SELECT PATIENT, DATE, DESCRIPTION, VALUE, UNITS
FROM observations
WHERE DESCRIPTION LIKE '%A1c%'
OR CODE = '4548-4';

--Query 14- Identify metformin medication records

SELECT PATIENT, DESCRIPTION, DISPENSES, TOTALCOST
FROM medications
WHERE DESCRIPTION LIKE '%metformin%';

--Query 15 — Top 10 patients by healthcare expenses
SELECT Id, HEALTHCARE_EXPENSES
FROM patients
ORDER BY HEALTHCARE_EXPENSES DESC
LIMIT 10;

--Query 16 — Top 10 most expensive encounters

SELECT Id, PATIENT, ENCOUNTERCLASS,
       TOTAL_CLAIM_COST
FROM encounters
ORDER BY TOTAL_CLAIM_COST DESC
LIMIT 10;

--Query 17 — Most recent 10 encounters

SELECT Id, PATIENT, START, ENCOUNTERCLASS
FROM encounters
ORDER BY START DESC
LIMIT 10;

--Query 18 — Encounters during 2020
SELECT Id, PATIENT, START, ENCOUNTERCLASS
FROM encounters
WHERE START >= '2020-01-01'
AND START < '2021-01-01';

--Query 19 — Count encounters by encounter class
SELECT ENCOUNTERCLASS,
       COUNT(*) AS encounter_count
FROM encounters
GROUP BY ENCOUNTERCLASS
ORDER BY encounter_count DESC;

--Query 20 — Top 10 most frequently recorded conditions

SELECT DESCRIPTION,
       COUNT(*) AS condition_count
FROM conditions
GROUP BY DESCRIPTION
ORDER BY condition_count DESC
LIMIT 10;

















