Clinical Data Quality Validation & Scorecard
Project Overview
A SQL-based clinical data quality validation framework designed to identify, quantify and report data integrity issues within synthetic Electronic Health Record (EHR) data.
This project simulates a healthcare organization's data quality monitoring process by comparing a clean baseline database against an experimental database containing intentionally introduced errors.
Business Problem
Healthcare organizations depend on accurate, complete and consistent clinical data for quality reporting, patient safety, operational analytics and clinical decision-making.
Missing demographic information, duplicate patient records, invalid encounter timestamps and broken relationships between clinical tables can compromise reporting accuracy and healthcare decisions.
Project Objectives
	•	Develop automated SQL-based data quality validation checks.
	•	Identify completeness, consistency, validity, uniqueness and referential integrity issues.
	•	Evaluate validation effectiveness through controlled error injection.
	•	Develop an executive-level Excel data quality scorecard.
	•	Recommend corrective actions and data governance practices.
Tools and Technologies
	•	SQL and SQLite
	•	DB Browser for SQLite
	•	Microsoft Excel
	•	Power Query
	•	PivotTables and PivotCharts
	•	Conditional Formatting
	•	Synthea Synthetic EHR Data
	•	GitHub
Dataset
The project uses publicly available synthetic healthcare data generated using Synthea. No real patient information was used.
The database contains 12 imported tables, with validation focused on five core clinical tables.
Clinical Table
Baseline Records
Patients
112
Encounters
7,548
Conditions
4,017
Observations
86,168
Medications
6,468
Total
104,313
Project Methodology
	1	Imported synthetic healthcare data into SQLite.
	2	Conducted database schema analysis and baseline data profiling.
	3	Developed a clinical data dictionary.
	4	Created separate original, clean and experimental database copies.
	5	Introduced 55 controlled data quality errors.
	6	Developed 15 SQL validation rules.
	7	Executed validation checks against both clean and dirty databases.
	8	Calculated rule-level failure rates and quality scores.
	9	Built Excel dashboards and visualizations.
	10	Developed remediation recommendations and a proposed data governance framework.
Data Quality Validation Framework
Dimension
Number of Rules
Completeness
4
Consistency
2
Uniqueness
2
Referential Integrity
4
Validity
3
Total
15
Each validation rule includes a rule identifier, quality dimension, severity classification, SQL logic and recommended corrective action.
Key Results
Performance Metric
Result
SQL validation rules
15
Intentionally introduced errors
55
Targeted errors detected
55
Targeted error detection rate
100%
Total rule violations
65
Clean database quality score
100%
Dirty database quality score
98.31%
Dirty database rules passed
10
Dirty database rules failed
5
The 65 rule violations include 10 secondary violations caused by overlapping validation rules.
Clinical Data Quality Dashboard
View the Executive Data Quality Scorecard (PDF)
Download the Excel Scorecard
The dashboard presents:
	•	Executive data quality KPIs
	•	Clean versus dirty database comparison
	•	Quality performance by dimension
	•	Rule violation distribution
	•	Severity-based findings
	•	Clinical and operational recommendations
Major Findings
	•	Missing birth dates affected 20 patient records, potentially compromising age-based reporting and risk stratification.
	•	Invalid encounter chronology affected 15 encounters, potentially distorting length-of-stay and utilization metrics.
	•	Duplicate patient identifiers introduced 10 excess patient records.
	•	Orphan condition records compromised relationships between clinical tables.
	•	Despite a 98.31% average quality score, five high-severity validation rules failed.
These findings demonstrate why aggregate data quality scores should be evaluated alongside rule-level failures and clinical severity.
Recommendations
	•	Implement required-field validation for critical patient demographics.
	•	Enforce unique patient identifiers and patient identity reconciliation procedures.
	•	Validate encounter timestamps during data entry and ingestion.
	•	Strengthen referential integrity controls across clinical tables.
	•	Implement automated data quality monitoring and severity-based escalation.
	•	Assign clear data ownership and stewardship responsibilities.
Additional Healthcare Analytics
A supplementary Excel encounter analysis workbook demonstrates:
	•	Power Query data transformation
	•	Analysis of 5,000 encounter records
	•	Healthcare utilization trends
	•	Encounter distribution analysis
	•	Total claim cost analysis
	•	Interactive PivotCharts and slicers
View the Healthcare Encounter Analysis Workbook
Project Structure
project1-data-quality/
├── README.md
├── docs/
│   ├── data_dictionary.xlsx
│   ├── error_injection_log.docx
│   └── error_injection_log.pdf
├── sql/
│   ├── 01_baseline_profiling.sql
│   ├── 02_sql_fundamentals.sql
│   ├── 03_aggregation_and_joins.sql
│   ├── 04_advanced_sql.sql
│   ├── 05_baseline_quality_audit.sql
│   ├── 06_error_injection.sql
│   ├── 07_data_quality_validation.sql
│   ├── 08_data_quality_scorecard.sql
│   └── 09_excel_data_extraction.sql
└── results/
    ├── baseline_record_counts.csv
    ├── encounter_data.csv
    ├── healthcare_encounter_analysis.xlsx
    ├── scorecard.xlsx
    └── scorecard.pdf
Reproducibility
	1	Obtain the corresponding Synthea synthetic dataset.
	2	Import the CSV tables into SQLite.
	3	Execute baseline profiling and validation scripts.
	4	Create a separate experimental database copy.
	5	Introduce controlled errors using the documented injection methodology.
	6	Execute the validation and scorecard scripts against both databases.
	7	Compare the resulting validation metrics.
Error injection scripts must only be executed against experimental database copies.
Limitations
	•	Synthetic healthcare data may not represent the complexity of real clinical environments.
	•	Only selected data quality error categories were tested.
	•	Accuracy and timeliness were not independently assessed.
	•	Validation denominators differ according to rule-specific eligibility criteria.
	•	Overall quality scores represent unweighted averages of rule-level pass rates.
	•	The targeted error detection rate does not establish universal error detection capability.
	•	The proposed governance framework has not been implemented in a production healthcare environment.
Skills Demonstrated
Clinical Data Analytics | Healthcare Informatics | SQL | Data Quality Management | Data Validation | EHR Data Analysis | Data Governance | Healthcare Reporting | Excel Dashboard Development | Power Query | Root Cause Analysis Planning
Conclusion
This project demonstrates how SQL-based validation, clinical data profiling and executive-level reporting can support healthcare data quality monitoring. It highlights the importance of combining quantitative quality metrics with clinical context, severity assessment and actionable remediation strategies.
