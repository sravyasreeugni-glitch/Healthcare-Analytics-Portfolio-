-- Inspect hospital dimension columns before export

PRAGMA table_info(dim_hospital);


-- Create enriched Tableau KPI dataset

CREATE VIEW vw_tableau_kpi_performance AS

SELECT
    p.*,

    h.address,
    h.city,
    h.zip_code,
    h.county,
    h.hospital_ownership,
    h.emergency_services,
    h.overall_rating,
    h.overall_rating_footnote,

    r.performance_rank,
    r.ranked_hospital_count,

    r.peer_rank,
    r.peer_hospital_count,
    r.peer_average_score,

    m.footnote_description AS missing_score_reason

FROM vw_ma_kpi_classification p

LEFT JOIN dim_hospital h
    ON p.facility_id = h.facility_id

LEFT JOIN vw_ma_kpi_peer_rankings r
    ON p.facility_id = r.facility_id
    AND p.measure_id = r.measure_id
    AND p.measure_category = r.measure_category
    AND p.start_date = r.start_date
    AND p.end_date = r.end_date

LEFT JOIN vw_ma_kpi_missing_explanations m
    ON p.facility_id = m.facility_id
    AND p.measure_id = m.measure_id
    AND p.start_date = m.start_date
    AND p.end_date = m.end_date;
	
	
	-- Validate enriched Tableau dataset

SELECT
    COUNT(*) AS total_records,

    COUNT(DISTINCT facility_id)
        AS total_hospitals,

    COUNT(DISTINCT measure_id)
        AS total_kpis,

    COUNT(numeric_score)
        AS reported_scores,

    COUNT(performance_rank)
        AS ranked_records,

    COUNT(missing_score_reason)
        AS documented_missing_scores,

    COUNT(city)
        AS records_with_city,

    COUNT(zip_code)
        AS records_with_zip

FROM vw_tableau_kpi_performance;
	
	
	-- Export hospital-level KPI summary

SELECT *
FROM vw_ma_hospital_kpi_summary;
	
	

-- Create hospital rankings export table

CREATE TABLE export_kpi_rankings AS
SELECT *
FROM vw_ma_kpi_peer_rankings;

SELECT COUNT(*)
FROM export_kpi_rankings;


-- Create ED volume comparison export table

CREATE TABLE export_ed_volume_comparison AS
SELECT *
FROM vw_ma_ed_volume_comparison;

SELECT COUNT(*)
FROM export_ed_volume_comparison;

-- Create infection surveillance export table

CREATE TABLE export_infection_surveillance AS
SELECT *
FROM vw_ma_infection_classification;


SELECT COUNT(*)
FROM export_infection_surveillance;

-- Create infection aggregate export table

CREATE TABLE export_infection_aggregate AS
SELECT *
FROM vw_ma_infection_aggregate;

SELECT COUNT(*)
FROM export_infection_aggregate;


-- Create patient safety export table

CREATE TABLE export_psi_performance AS
SELECT *
FROM vw_ma_psi_classification;

SELECT COUNT(*)
FROM export_psi_performance;

-- Create missing-data explanations export table

CREATE TABLE export_kpi_missing_explanations AS
SELECT *
FROM vw_ma_kpi_missing_explanations;


	SELECT COUNT(*)
FROM export_kpi_missing_explanations;
	
	
	
	
	
	
	
	