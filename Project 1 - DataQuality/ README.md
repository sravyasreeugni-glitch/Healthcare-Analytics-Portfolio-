# Clinical Data Quality Validation & Scorecard

## Project Overview

A SQL-based clinical data quality validation framework designed to identify, quantify and report data integrity issues within synthetic Electronic Health Record (EHR) data.

## Business Problem

Healthcare organizations rely on complete, accurate and consistent clinical data for patient safety, quality reporting, operational analytics and clinical decision-making.

This project simulates a healthcare data quality monitoring process by comparing a clean baseline database against a database containing intentionally introduced errors.

## Key Results

| Performance Metric | Result |
|---|---:|
| Baseline clinical records | 104,313 |
| SQL validation rules | 15 |
| Intentionally introduced errors | 55 |
| Targeted errors detected | 55 |
| Targeted error detection rate | 100% |
| Total rule violations | 65 |
| Clean database quality score | 100% |
| Dirty database quality score | 98.31% |
| Dirty database rules passed | 10 |
| Dirty database rules failed | 5 |

## Project Deliverables

- [Executive Data Quality Dashboard (PDF)](results/scorecard.pdf)
- [Excel Data Quality Scorecard](results/scorecard.xlsx)
- [Clinical Data Dictionary](docs/data_dictionary.xlsx)
- [Error Injection Documentation](docs/error_injection_log.pdf)
- [SQL Validation Rules](sql/checks.sql)
- [Healthcare Encounter Analysis](results/healthcare_encounter_analysis.xlsx)

## Tools and Technologies

- SQL and SQLite
- DB Browser for SQLite
- Microsoft Excel
- Power Query
- PivotTables and PivotCharts
- Synthea Synthetic EHR Data
- GitHub

## Dataset

The project uses Synthea synthetic healthcare data. No real patient information was used.

| Clinical Table | Baseline Records |
|---|---:|
| Patients | 112 |
| Encounters | 7,548 |
| Conditions | 4,017 |
| Observations | 86,168 |
| Medications | 6,468 |
| Total | 104,313 |

## Project Methodology

1. Imported 12 synthetic healthcare tables into SQLite.
2. Conducted schema analysis and baseline data profiling.
3. Developed a clinical data dictionary.
4. Created original, clean and experimental database copies.
5. Introduced 55 controlled data quality errors.
6. Developed 15 SQL validation rules.
7. Compared clean and dirty database results.
8. Developed an executive Excel scorecard.
9. Proposed corrective actions and data governance policies.
10. Revalidated results against both saved databases.

## Data Quality Dimensions

| Dimension | Validation Rules |
|---|---:|
| Completeness | 4 |
| Consistency | 2 |
| Uniqueness | 2 |
| Referential Integrity | 4 |
| Validity | 3 |

## Major Findings

| Data Quality Issue | Violations |
|---|---:|
| Missing Birth Dates | 20 |
| Invalid Encounter Chronology | 15 |
| Duplicate Patient Identifiers | 10 |
| Orphan Condition Records | 10 |
| Condition-Encounter Patient Mismatch | 10 |
| Total | 65 |

All five failed rules were classified as high severity.

Despite an average quality score of 98.31%, the dirty database contained significant data quality issues. This demonstrates the importance of evaluating rule-level failures alongside aggregate quality scores.

The 65 violations include 10 overlapping secondary violations.

## Clinical and Operational Impact

- Missing birth dates can compromise age-based quality reporting.
- Invalid encounter timestamps can distort length-of-stay metrics.
- Duplicate patient records can inflate patient counts.
- Orphan clinical records can compromise reporting integrity.
- Inconsistent patient relationships can affect clinical data reliability.

## Recommendations

- Implement required-field validation.
- Enforce unique patient identifiers.
- Validate encounter timestamps.
- Strengthen referential integrity controls.
- Establish automated data quality monitoring.
- Assign data ownership and stewardship responsibilities.
- Implement severity-based escalation and remediation.

## Additional Healthcare Analytics

A supplementary Excel workbook analyzes 5,000 encounter records through:

- Power Query data transformation
- Monthly healthcare utilization trends
- Encounter distribution analysis
- Total claim cost analysis
- Interactive PivotCharts and slicers

## Project Structure

    project1-data-quality/
    |-- README.md
    |-- docs/
    |   |-- data_dictionary.xlsx
    |   |-- error_injection_log.docx
    |   |-- error_injection_log.pdf
    |-- sql/
    |   |-- 01_baseline_profiling.sql
    |   |-- 02_sql_fundamentals.sql
    |   |-- 03_aggregation_and_joins.sql
    |   |-- 04_advanced_sql.sql
    |   |-- 05_baseline_quality_audit.sql
    |   |-- 06_error_injection.sql
    |   |-- 07_data_quality_validation.sql
    |   |-- 08_data_quality_scorecard.sql
    |   |-- 09_excel_data_extraction.sql
    |   |-- checks.sql
    |-- results/
        |-- baseline_record_counts.csv
        |-- encounter_data.csv
        |-- healthcare_encounter_analysis.xlsx
        |-- scorecard.xlsx
        |-- scorecard.pdf

## Reproducibility

1. Obtain the corresponding Synthea synthetic dataset.
2. Import the CSV files into SQLite.
3. Execute baseline profiling scripts.
4. Create an experimental database copy.
5. Introduce errors using the documented injection methodology.
6. Execute the validation and scorecard scripts.
7. Compare clean and dirty database results.

Error injection scripts must only be executed against experimental database copies.

Validation results were reproduced against both saved databases. A complete rebuild from the original CSV files remains untested.

## Limitations

- Synthetic data may not reflect real-world clinical complexity.
- Accuracy and timeliness were not independently assessed.
- Only selected error categories were tested.
- Quality scores are unweighted averages of rule-level pass rates.
- Validation denominators vary by rule eligibility.
- Targeted error detection does not establish universal detection capability.
- Governance recommendations have not been implemented in a production environment.

## Skills Demonstrated

Clinical Data Analytics | Healthcare Informatics | SQL |
Data Quality Management | EHR Data Analysis |
Data Validation | Data Governance | Healthcare Reporting |
Excel Dashboards | Power Query

## Conclusion

This project demonstrates how SQL-based clinical data validation, executive reporting and actionable remediation strategies can support reliable healthcare analytics and data quality monitoring.
