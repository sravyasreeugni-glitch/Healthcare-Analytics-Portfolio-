-- =====================================================
-- PROJECT 1: CLINICAL DATA QUALITY SCORECARD
-- STEP 9: EXCEL FOR HEALTHCARE DATA ANALYSIS
-- PURPOSE: Extract encounter-level data for Excel
-- SOURCE: Clean Synthea healthcare database
-- =====================================================

SELECT
    e.Id AS encounter_id,
    e.PATIENT AS patient_id,
    p.GENDER AS gender,
    p.BIRTHDATE AS birth_date,

    CAST(strftime('%Y', e.START) AS INTEGER)
    - CAST(strftime('%Y', p.BIRTHDATE) AS INTEGER)
    - (strftime('%m-%d', e.START) <
       strftime('%m-%d', p.BIRTHDATE))
    AS patient_age,

    e.START AS encounter_start,
    e.STOP AS encounter_stop,
    strftime('%Y-%m', e.START) AS encounter_month,
    e.ENCOUNTERCLASS AS encounter_class,
    e.DESCRIPTION AS encounter_description,
    e.BASE_ENCOUNTER_COST AS base_cost,
    e.TOTAL_CLAIM_COST AS total_claim_cost,
    e.PAYER_COVERAGE AS payer_coverage

FROM encounters e

INNER JOIN patients p
    ON e.PATIENT = p.Id

ORDER BY e.START DESC, e.Id

LIMIT 5000;