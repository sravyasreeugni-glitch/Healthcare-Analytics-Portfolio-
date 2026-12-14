# Massachusetts Hospital Quality & Operations Intelligence Dashboard


## Project Overview

An end-to-end healthcare analytics and business intelligence solution designed to evaluate hospital quality, patient safety, operational efficiency and patient experience across Massachusetts hospitals using publicly available CMS Care Compare data.

The project integrates SQL-based data engineering, dimensional modeling, healthcare KPI development, statistical interpretation, data quality validation and interactive Tableau dashboards to support evidence-based healthcare decision-making.


**[View Live Interactive Tableau Dashboard](https://public.tableau.com/app/profile/sravyasree.ugni/viz/MassachusettsHospitalQualityOperationsIntelligenceDashboard/ExecutiveOverview)**


## Project at a Glance

| Metric | Result |
| --- | --- |
| Analytical database records | 1,024,464 |
| Source datasets | 16 |
| Hospitals in Massachusetts analysis cohort | 65 |
| CMS performance measures | 212 |
| Core healthcare KPIs | 11 |
| Interactive dashboards | 3 |
| Final SQL validation rules passed | 10/10 |
| Infection SIR calculations validated | 178/178 |

## Business Objectives

- Identify hospital performance gaps against national and state benchmarks.
- Evaluate clinical quality, healthcare-associated infections and patient safety.
- Assess emergency department efficiency and patient experience.
- Identify reporting limitations and missing-data patterns.
- Translate analytical findings into actionable recommendations for healthcare leadership.

## Technical Stack

| Technology | Application |
| --- | --- |
| SQL | Data extraction, transformation, validation and KPI development |
| SQLite | Relational database and dimensional modeling |
| DB Browser for SQLite | Database development and query execution |
| Tableau | Interactive business intelligence dashboards |
| Microsoft Excel | Data preparation and KPI documentation |
| GitHub | Project documentation and portfolio publication |
| CMS Care Compare | Public healthcare performance data |

## Data Architecture

The analytical database consists of four core tables:

- dim_hospital: 5,435 hospital master records.
- dim_measure: 212 CMS performance measure definitions.
- fact_performance: 1,008,612 hospital-level performance records.
- fact_benchmark: 10,205 national and state benchmark records.
The dimensional model supports hospital-level analysis, measure-level comparisons and reporting-period-aligned benchmark evaluation.


## Data Engineering and SQL

- Integrated six primary hospital datasets and ten benchmark datasets.
- Standardized facility identifiers, ZIP codes and reporting dates.
- Preserved missing values rather than replacing unavailable scores with zero.
- Implemented primary keys, foreign keys, uniqueness constraints and database indexes.
- Developed analytical SQL views using CTEs, joins, CASE expressions, aggregations and window functions.
- Implemented direction-adjusted benchmark gaps, hospital rankings and peer-group comparisons.
- Developed infection surveillance calculations and reporting coverage metrics.

## Interactive Dashboards


### 1. Executive Overview

Provides leadership with a consolidated view of hospital performance.

Features:

- Seven executive KPI indicators.
- Dynamic geographic hospital performance map.
- Readmission versus patient experience analysis.
- Hospital performance heatmap.
- Interactive hospital selection and KPI parameters.
  
 ![Executive Overview](Tableau%20/Screenshots/01_Executive_Overview.png)
 
 

### 2. Clinical Quality & Safety

Evaluates clinical outcomes, healthcare-associated infections and patient safety indicators.

Features:

- Standardized Infection Ratio surveillance.
- Confidence interval visualization.
- Observed versus predicted infection burden.
- Patient Safety Indicator component analysis.
- Sepsis care performance evaluation.

![Clinical Quality and Safety](Tableau%20/Screenshots/02_Clinical_Quality_Safety.png)


### 3. Operations & Patient Experience

Evaluates operational efficiency and patient-centered performance.

Features:

- Emergency department duration and LWBS analysis.
- Emergency department volume-adjusted benchmarking.
- Hospital peer-group comparisons.
- Patient experience rankings.
- Operational improvement priorities.
  
![Operations and Patient Experience](Tableau%20/Screenshots/03_Operations_Patient_Experience.png)


## Key Analytical Findings


### Emergency Department Efficiency

- 48 of 54 reporting hospitals exceeded the national ED duration benchmark.
- 42 of 53 hospitals exceeded their corresponding national ED volume-category benchmark.
- Massachusetts reported an overall ED duration benchmark of 220 minutes compared with 168 minutes nationally.

### Clinical Quality and Patient Safety

- Identified nine statistically elevated infection signals across seven hospitals.
- Identified approximately 143 excess observed-versus-predicted infections across flagged hospital-measure combinations.
- Identified 14 unfavorable CMS patient safety component classifications, excluding the composite PSI 90 measure.

### Patient Experience

- 41 of 56 reporting hospitals performed below the national overall hospital experience benchmark.
- Massachusetts scored below national benchmarks on eight of nine selected patient experience percentage measures.
- Staff responsiveness demonstrated the largest state-to-national gap among those selected measures.

## Data Quality and Validation

Implemented a structured validation framework covering:

- Record uniqueness.
- Benchmark calculation accuracy.
- Performance classification.
- KPI score validity.
- Missing-data handling.
- Reporting-period alignment.
- Reporting coverage reconciliation.
- Missing-data explanation completeness.
All ten final SQL validation rules passed during project testing. Additionally, 178 reported infection SIR calculations were successfully reconciled, and all 152 unavailable KPI records had documented missing-data explanations.


## Healthcare Recommendations

- Evaluate emergency department throughput, staffing alignment and discharge bottlenecks.
- Prioritize infection prevention reviews for statistically elevated infection measures.
- Investigate pressure ulcer prevention and venous thromboembolism prevention opportunities.
- Improve patient experience through staff responsiveness and care coordination initiatives.
- Establish recurring KPI monitoring and data quality review processes.

## Analytical Limitations

- CMS measures have different reporting periods.
- Missing or suppressed scores limit hospital comparability.
- Unweighted hospital averages are not equivalent to official statewide aggregate rates.
- Numerical benchmark differences do not necessarily indicate statistical significance.
- Observational associations do not establish causality.
- Excess observed-versus-predicted infections should not be interpreted as confirmed preventable infections.

## Project Deliverables


- [Healthcare KPI Dictionary](docs/KPI_Dictionary_Updated.xlsx)
- [Database ERD](docs/Hospital_Analytics_ERD.pdf)
- [Reporting Specification](docs/Hospital_Analytics_Reporting_Specification.pdf)

### Analysis Results

- [Data Validation Report](Results/Hospital_Analytics_Data_Validation_Report.pdf)
- [Executive Findings Memo](Results/Hospital_Analytics_Executive_Findings_Memo.pdf)

  ### Tableau Dashboards

- [View Live Interactive Dashboard](https://public.tableau.com/app/profile/sravyasree.ugni/viz/MassachusettsHospitalQualityOperationsIntelligenceDashboard/ExecutiveOverview)
- [Tableau Packaged Workbook (.twbx)](Tableau/MA_Hospital_Quality_Operations_test.twbx)
- [Dashboard Screenshots](Tableau%20/Screenshots/)

  ### Data Engineering & Analytical Datasets

- [SQL Development and Validation Scripts](SQL%20/)
- [Processed CMS Analytical Datasets](data%20/Processed/) 
  

## Data Source

CMS Provider Data Catalog — Hospitals, October 2026 release.

https://data.cms.gov/provider-data/topics/hospitals

This project uses publicly available hospital-level data and contains no patient-level protected health information.


## Skills Demonstrated

Healthcare Analytics | Clinical Informatics | SQL | Data Engineering | Dimensional Modeling | Tableau | Business Intelligence | Clinical Quality Improvement | Patient Safety | Healthcare Operations | KPI Development | Data Governance | Executive Reporting


## Author

Sravyasree Ugni

Master's in Health Informatics | Dentistry Graduate

Focused on leveraging clinical knowledge, healthcare data and technology to improve healthcare quality, operational efficiency and patient outcomes.

