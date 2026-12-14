-- Task 4.1: Profile primary dashboard KPIs

SELECT
    measure_category,
    measure_id,
    measure_name,

    COUNT(DISTINCT facility_id) AS hospitals,

    COUNT(numeric_score) AS reported_scores,

    COUNT(*) - COUNT(numeric_score)
        AS missing_scores,

    ROUND(MIN(numeric_score), 2) AS minimum_score,

    ROUND(AVG(numeric_score), 2) AS average_score,

    ROUND(MAX(numeric_score), 2) AS maximum_score,

    MAX(national_benchmark) AS national_benchmark,

    MAX(state_benchmark) AS state_benchmark,

    start_date,
    end_date

FROM vw_ma_benchmark_comparison

WHERE measure_id IN (
    'Hybrid_HWR',
    'Hybrid_HWM',
    'PSI_90',
    'H_HSP_RATING_9_10',
    'OP_18a',
    'OP_22',
    'SEP_1',
    'HAI_1_SIR',
    'HAI_2_SIR',
    'HAI_5_SIR',
    'HAI_6_SIR'
)

GROUP BY
    measure_category,
    measure_id,
    measure_name,
    start_date,
    end_date

ORDER BY measure_category, measure_id;

-- Task 4.2: Create KPI configuration table

CREATE TABLE dim_kpi (
    kpi_id INTEGER PRIMARY KEY,
    measure_id TEXT NOT NULL UNIQUE,
    kpi_name TEXT NOT NULL,
    measure_category TEXT NOT NULL,
    unit TEXT NOT NULL,

    performance_direction TEXT NOT NULL
        CHECK (
            performance_direction IN (
                'Lower is Better',
                'Higher is Better'
            )
        ),

    executive_kpi INTEGER NOT NULL
        CHECK (executive_kpi IN (0, 1)),

    dashboard_group TEXT NOT NULL,
    interpretation TEXT
);


-- Populate primary KPI configuration

INSERT INTO dim_kpi (
    measure_id,
    kpi_name,
    measure_category,
    unit,
    performance_direction,
    executive_kpi,
    dashboard_group,
    interpretation
)
VALUES (
    'Hybrid_HWR',
    'Hospital-Wide Readmission Rate',
    'Readmissions',
    'Percentage',
    'Lower is Better',
    1,
    'Clinical Quality',
    'Risk-standardized hospital-wide readmission rate'
);

-- Insert remaining 10 KPI definitions

INSERT INTO dim_kpi (
    measure_id,
    kpi_name,
    measure_category,
    unit,
    performance_direction,
    executive_kpi,
    dashboard_group,
    interpretation
)
VALUES
(
    'Hybrid_HWM',
    'Hospital-Wide Mortality Rate',
    'Complications and Mortality',
    'Percentage',
    'Lower is Better',
    1,
    'Clinical Quality',
    'Risk-standardized hospital-wide mortality rate'
),
(
    'PSI_90',
    'Patient Safety Composite',
    'Complications and Mortality',
    'Composite Score',
    'Lower is Better',
    1,
    'Patient Safety',
    'Composite measure of patient safety and adverse events'
),
(
    'HAI_1_SIR',
    'CLABSI',
    'Healthcare-Associated Infections',
    'Ratio',
    'Lower is Better',
    0,
    'Patient Safety',
    'Observed versus predicted central line infections'
),
(
    'HAI_2_SIR',
    'CAUTI',
    'Healthcare-Associated Infections',
    'Ratio',
    'Lower is Better',
    0,
    'Patient Safety',
    'Observed versus predicted catheter-associated urinary infections'
),
(
    'HAI_5_SIR',
    'MRSA Bacteremia',
    'Healthcare-Associated Infections',
    'Ratio',
    'Lower is Better',
    0,
    'Patient Safety',
    'Observed versus predicted MRSA bloodstream infections'
),
(
    'HAI_6_SIR',
    'C. difficile Infection',
    'Healthcare-Associated Infections',
    'Ratio',
    'Lower is Better',
    0,
    'Patient Safety',
    'Observed versus predicted C. difficile infections'
),
(
    'H_HSP_RATING_9_10',
    'Overall Patient Experience',
    'Patient Experience',
    'Percentage',
    'Higher is Better',
    1,
    'Patient Experience',
    'Percentage of patients rating the hospital 9 or 10'
),
(
    'OP_18a',
    'Median ED Visit Duration',
    'Timely Care',
    'Minutes',
    'Lower is Better',
    1,
    'Operations',
    'Median time patients spend in the emergency department'
),
(
    'OP_22',
    'Left Without Being Seen',
    'Timely Care',
    'Percentage',
    'Lower is Better',
    0,
    'Operations',
    'Percentage of ED patients leaving before being seen'
),
(
    'SEP_1',
    'Sepsis Care Compliance',
    'Timely Care',
    'Percentage',
    'Higher is Better',
    0,
    'Clinical Quality',
    'Percentage receiving appropriate severe sepsis and septic shock care'
);

-- Validate KPI configuration

SELECT
    COUNT(*) AS total_kpis,
    COUNT(DISTINCT measure_id) AS unique_kpis,
    SUM(executive_kpi) AS executive_kpis,

    SUM(CASE
        WHEN performance_direction = 'Lower is Better'
        THEN 1 ELSE 0
    END) AS lower_is_better,

    SUM(CASE
        WHEN performance_direction = 'Higher is Better'
        THEN 1 ELSE 0
    END) AS higher_is_better

FROM dim_kpi;


-- Task 4.3: Create primary KPI analytical view

CREATE VIEW vw_ma_kpi_performance AS

SELECT
    p.*,
    k.kpi_id,
    k.kpi_name,
    k.unit,
    k.performance_direction,
    k.executive_kpi,
    k.dashboard_group,
    k.interpretation

FROM vw_ma_benchmark_comparison p

INNER JOIN dim_kpi k
    ON p.measure_id = k.measure_id
    AND p.measure_category = k.measure_category;

-- Validate primary KPI analytical view

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT facility_id) AS total_hospitals,
    COUNT(DISTINCT measure_id) AS total_kpis,
    COUNT(numeric_score) AS reported_scores,
    COUNT(*) - COUNT(numeric_score) AS missing_scores,

    ROUND(
        100.0 * COUNT(numeric_score) / COUNT(*),
        2
    ) AS reporting_completeness_pct

FROM vw_ma_kpi_performance;

-- Calculate direction-adjusted benchmark gaps

CREATE VIEW vw_ma_kpi_gaps AS

SELECT
    *,

    ROUND(
        CASE
            WHEN performance_direction = 'Lower is Better'
            THEN national_benchmark - numeric_score

            WHEN performance_direction = 'Higher is Better'
            THEN numeric_score - national_benchmark
        END, 4
    ) AS adjusted_national_gap,

    ROUND(
        CASE
            WHEN performance_direction = 'Lower is Better'
            THEN state_benchmark - numeric_score

            WHEN performance_direction = 'Higher is Better'
            THEN numeric_score - state_benchmark
        END, 4
    ) AS adjusted_state_gap

FROM vw_ma_kpi_performance;

-- Validate direction-adjusted gaps

SELECT
    kpi_name,
    hospital_name,
    unit,
    numeric_score,
    national_benchmark,
    adjusted_national_gap,
    state_benchmark,
    adjusted_state_gap

FROM vw_ma_kpi_gaps

WHERE numeric_score IS NOT NULL
AND national_benchmark IS NOT NULL

ORDER BY kpi_name, hospital_name

LIMIT 20;

-- Automated KPI performance classification

CREATE VIEW vw_ma_kpi_classification AS

SELECT
    *,

    CASE
        WHEN numeric_score IS NULL
            THEN 'Score Unavailable'
        WHEN national_benchmark IS NULL
            THEN 'Benchmark Unavailable'
        WHEN adjusted_national_gap > 0
            THEN 'Favorable'
        WHEN adjusted_national_gap < 0
            THEN 'Unfavorable'
        ELSE 'At Benchmark'
    END AS national_performance_status,

    CASE
        WHEN numeric_score IS NULL
            THEN 'Score Unavailable'
        WHEN state_benchmark IS NULL
            THEN 'Benchmark Unavailable'
        WHEN adjusted_state_gap > 0
            THEN 'Favorable'
        WHEN adjusted_state_gap < 0
            THEN 'Unfavorable'
        ELSE 'At Benchmark'
    END AS state_performance_status

FROM vw_ma_kpi_gaps;
-- Summarize national performance classifications

SELECT
    kpi_name,

    COUNT(*) AS total_records,

    SUM(CASE
        WHEN national_performance_status = 'Favorable'
        THEN 1 ELSE 0
    END) AS favorable,

    SUM(CASE
        WHEN national_performance_status = 'Unfavorable'
        THEN 1 ELSE 0
    END) AS unfavorable,

    SUM(CASE
        WHEN national_performance_status = 'At Benchmark'
        THEN 1 ELSE 0
    END) AS at_benchmark,

    SUM(CASE
        WHEN national_performance_status = 'Score Unavailable'
        THEN 1 ELSE 0
    END) AS score_unavailable,

    SUM(CASE
        WHEN national_performance_status = 'Benchmark Unavailable'
        THEN 1 ELSE 0
    END) AS benchmark_unavailable

FROM vw_ma_kpi_classification

GROUP BY kpi_name

ORDER BY kpi_name;

-- Task 4.4: Hospital performance rankings

CREATE VIEW vw_ma_kpi_rankings AS

SELECT
    *,

    DENSE_RANK() OVER (
        PARTITION BY
            measure_category,
            measure_id,
            start_date,
            end_date
        ORDER BY adjusted_national_gap DESC
    ) AS performance_rank,

    COUNT(*) OVER (
        PARTITION BY
            measure_category,
            measure_id,
            start_date,
            end_date
    ) AS ranked_hospital_count

FROM vw_ma_kpi_classification

WHERE numeric_score IS NOT NULL
AND national_benchmark IS NOT NULL;


-- Validate ED performance rankings

SELECT
    hospital_name,
    hospital_type,
    kpi_name,
    numeric_score,
    national_benchmark,
    adjusted_national_gap,
    national_performance_status,
    performance_rank,
    ranked_hospital_count

FROM vw_ma_kpi_rankings

WHERE measure_id = 'OP_18a'

ORDER BY performance_rank, hospital_name

LIMIT 10;


-- Create hospital peer-group rankings

CREATE VIEW vw_ma_kpi_peer_rankings AS

SELECT
    *,

    DENSE_RANK() OVER (
        PARTITION BY
            measure_category,
            measure_id,
            hospital_type,
            start_date,
            end_date
        ORDER BY adjusted_national_gap DESC
    ) AS peer_rank,

    COUNT(*) OVER (
        PARTITION BY
            measure_category,
            measure_id,
            hospital_type,
            start_date,
            end_date
    ) AS peer_hospital_count,

    ROUND(
        AVG(numeric_score) OVER (
            PARTITION BY
                measure_category,
                measure_id,
                hospital_type,
                start_date,
                end_date
        ), 4
    ) AS peer_average_score

FROM vw_ma_kpi_rankings;

-- Validate ED peer-group rankings

SELECT
    hospital_name,
    hospital_type,
    numeric_score,
    performance_rank,
    peer_rank,
    peer_hospital_count,
    peer_average_score

FROM vw_ma_kpi_peer_rankings

WHERE measure_id = 'OP_18a'

ORDER BY
    hospital_type,
    peer_rank,
    hospital_name;

-- Profile ED patient volume categories

SELECT
    categorical_score AS ed_volume_category,

    COUNT(DISTINCT facility_id)
        AS hospital_count,

    start_date,
    end_date

FROM vw_ma_hospital_performance

WHERE measure_id = 'EDV'
AND measure_category = 'Timely Care'

GROUP BY
    categorical_score,
    start_date,
    end_date

ORDER BY hospital_count DESC;


-- Profile ED volume-specific benchmarks

SELECT
    measure_id,
    measure_name,
    benchmark_level,
    geography,
    numeric_score AS benchmark_minutes,
    start_date,
    end_date

FROM fact_benchmark

WHERE measure_category = 'Timely Care'

AND measure_id IN (
    'OP_18a_LOW_MIN',
    'OP_18a_MEDIUM_MIN',
    'OP_18a_HIGH_MIN',
    'OP_18a_VERY_HIGH_MIN'
)

AND geography IN ('US', 'MA')

ORDER BY measure_id, benchmark_level;

-- Create ED volume-based benchmark comparison

CREATE VIEW vw_ma_ed_volume_comparison AS

WITH ed_volume AS (
    SELECT
        facility_id,
        categorical_score AS ed_volume_category,
        start_date AS volume_start_date,
        end_date AS volume_end_date,

        CASE categorical_score
            WHEN 'low' THEN 'OP_18a_LOW_MIN'
            WHEN 'medium' THEN 'OP_18a_MEDIUM_MIN'
            WHEN 'high' THEN 'OP_18a_HIGH_MIN'
            WHEN 'very high' THEN 'OP_18a_VERY_HIGH_MIN'
        END AS benchmark_measure_id

    FROM vw_ma_hospital_performance

    WHERE measure_id = 'EDV'
    AND measure_category = 'Timely Care'
    AND start_date = '2024-01-01'
    AND end_date = '2024-12-31'
)

SELECT
    p.*,

    v.ed_volume_category,
    v.volume_start_date,
    v.volume_end_date,

    n.numeric_score AS volume_national_benchmark,
    s.numeric_score AS volume_state_benchmark,

    ROUND(
        n.numeric_score - p.numeric_score, 2
    ) AS volume_national_gap,

    ROUND(
        s.numeric_score - p.numeric_score, 2
    ) AS volume_state_gap,

    CASE
        WHEN p.numeric_score IS NULL
            THEN 'Score Unavailable'
        WHEN v.ed_volume_category IS NULL
            THEN 'Volume Unavailable'
        WHEN n.numeric_score IS NULL
            THEN 'Benchmark Unavailable'
        WHEN p.numeric_score < n.numeric_score
            THEN 'Favorable'
        WHEN p.numeric_score > n.numeric_score
            THEN 'Unfavorable'
        ELSE 'At Benchmark'
    END AS volume_performance_status,

    '2024 volume compared with 2025 duration'
        AS reporting_period_note

FROM vw_ma_kpi_classification p

LEFT JOIN ed_volume v
    ON p.facility_id = v.facility_id

LEFT JOIN fact_benchmark n
    ON n.measure_id = v.benchmark_measure_id
    AND n.measure_category = 'Timely Care'
    AND n.benchmark_level = 'National'
    AND n.geography = 'US'
    AND n.start_date = p.start_date
    AND n.end_date = p.end_date

LEFT JOIN fact_benchmark s
    ON s.measure_id = v.benchmark_measure_id
    AND s.measure_category = 'Timely Care'
    AND s.benchmark_level = 'State'
    AND s.geography = 'MA'
    AND s.start_date = p.start_date
    AND s.end_date = p.end_date

WHERE p.measure_id = 'OP_18a'
AND p.measure_category = 'Timely Care';


-- Validate ED volume comparison

SELECT
    COUNT(*) AS total_records,

    COUNT(DISTINCT facility_id)
        AS unique_hospitals,

    COUNT(numeric_score)
        AS reported_ed_scores,

    COUNT(ed_volume_category)
        AS reported_volume_categories,

    COUNT(volume_national_gap)
        AS valid_national_comparisons,

    COUNT(volume_state_gap)
        AS valid_state_comparisons

FROM vw_ma_ed_volume_comparison;



-- Summarize ED volume-based performance

SELECT
    ed_volume_category,

    COUNT(*) AS total_hospitals,

    COUNT(volume_national_gap)
        AS comparable_hospitals,

    ROUND(AVG(numeric_score), 2)
        AS average_ed_duration,

    MAX(volume_national_benchmark)
        AS national_volume_benchmark,

    MAX(volume_state_benchmark)
        AS state_volume_benchmark,

    ROUND(AVG(volume_national_gap), 2)
        AS average_national_gap,

    SUM(CASE
        WHEN volume_performance_status = 'Favorable'
        THEN 1 ELSE 0
    END) AS favorable,

    SUM(CASE
        WHEN volume_performance_status = 'Unfavorable'
        THEN 1 ELSE 0
    END) AS unfavorable,

    SUM(CASE
        WHEN volume_performance_status = 'At Benchmark'
        THEN 1 ELSE 0
    END) AS at_benchmark,

    ROUND(
        100.0 * SUM(CASE
            WHEN volume_performance_status = 'Unfavorable'
            THEN 1 ELSE 0
        END)
        / NULLIF(COUNT(volume_national_gap), 0),
        2
    ) AS unfavorable_pct

FROM vw_ma_ed_volume_comparison

GROUP BY ed_volume_category

ORDER BY
    CASE ed_volume_category
        WHEN 'low' THEN 1
        WHEN 'medium' THEN 2
        WHEN 'high' THEN 3
        WHEN 'very high' THEN 4
        ELSE 5
    END;

	-- Task 4.5: Profile infection surveillance measures

SELECT
    measure_id,
    measure_name,

    COUNT(*) AS total_records,

    COUNT(numeric_score) AS reported_scores,

    COUNT(*) - COUNT(numeric_score)
        AS unavailable_scores,

    ROUND(MIN(numeric_score), 4)
        AS minimum_score,

    ROUND(MAX(numeric_score), 4)
        AS maximum_score

FROM vw_ma_hospital_performance

WHERE measure_category =
    'Healthcare-Associated Infections'

AND (
    measure_id LIKE 'HAI_1_%'
    OR measure_id LIKE 'HAI_2_%'
    OR measure_id LIKE 'HAI_5_%'
    OR measure_id LIKE 'HAI_6_%'
)

GROUP BY measure_id, measure_name

ORDER BY measure_id;
	
	
	-- Create infection surveillance analytical view

CREATE VIEW vw_ma_infection_surveillance AS

SELECT
    facility_id,
    hospital_name,
    hospital_type,
    state,

    SUBSTR(measure_id, 1, 5) AS infection_id,

    CASE SUBSTR(measure_id, 1, 5)
        WHEN 'HAI_1' THEN 'CLABSI'
        WHEN 'HAI_2' THEN 'CAUTI'
        WHEN 'HAI_5' THEN 'MRSA'
        WHEN 'HAI_6' THEN 'CDI'
    END AS infection_type,

    start_date,
    end_date,

    MAX(CASE
        WHEN measure_id LIKE '%_SIR'
        THEN numeric_score
    END) AS published_sir,

    MAX(CASE
        WHEN measure_id LIKE '%_NUMERATOR'
        THEN numeric_score
    END) AS observed_infections,

    MAX(CASE
        WHEN measure_id LIKE '%_ELIGCASES'
        THEN numeric_score
    END) AS predicted_infections,

    MAX(CASE
        WHEN measure_id LIKE '%_DOPC'
        THEN numeric_score
    END) AS exposure_days,

    MAX(CASE
        WHEN measure_id LIKE '%_CILOWER'
        THEN numeric_score
    END) AS lower_ci,

    MAX(CASE
        WHEN measure_id LIKE '%_CIUPPER'
        THEN numeric_score
    END) AS upper_ci,

    COUNT(*) AS component_records

FROM vw_ma_hospital_performance

WHERE measure_category =
    'Healthcare-Associated Infections'

AND SUBSTR(measure_id, 1, 5) IN (
    'HAI_1',
    'HAI_2',
    'HAI_5',
    'HAI_6'
)

GROUP BY
    facility_id,
    hospital_name,
    hospital_type,
    state,
    SUBSTR(measure_id, 1, 5),
    start_date,
    end_date;
	
	
	
	-- Validate infection surveillance view

SELECT
    infection_type,
    COUNT(*) AS hospital_records,
    COUNT(published_sir) AS reported_sir,
    COUNT(observed_infections) AS observed_available,
    COUNT(predicted_infections) AS predicted_available,
    COUNT(lower_ci) AS lower_ci_available,
    COUNT(upper_ci) AS upper_ci_available,
    MIN(component_records) AS min_components,
    MAX(component_records) AS max_components

FROM vw_ma_infection_surveillance

GROUP BY infection_type

ORDER BY infection_type;


-- Independently calculate and validate SIR

CREATE VIEW vw_ma_infection_validation AS

WITH calculated AS (
    SELECT
        *,

        CASE
            WHEN published_sir IS NOT NULL
            AND observed_infections IS NOT NULL
            AND predicted_infections > 0

            THEN ROUND(
                observed_infections /
                predicted_infections, 6
            )
        END AS calculated_sir

    FROM vw_ma_infection_surveillance
)

SELECT
    *,

    ROUND(
        ABS(published_sir - calculated_sir), 6
    ) AS sir_absolute_difference,

    CASE
        WHEN published_sir IS NULL
            THEN 'Published SIR Unavailable'

        WHEN calculated_sir IS NULL
            THEN 'Calculation Unavailable'

        WHEN ABS(published_sir - calculated_sir)
            <= 0.001
            THEN 'Match Within Tolerance'

        ELSE 'Review Required'

    END AS sir_validation_status

FROM calculated;


-- Summarize SIR validation results

SELECT
    infection_type,
    sir_validation_status,

    COUNT(*) AS hospital_count,

    ROUND(
        MAX(sir_absolute_difference), 6
    ) AS maximum_difference

FROM vw_ma_infection_validation

GROUP BY
    infection_type,
    sir_validation_status

ORDER BY
    infection_type,
    sir_validation_status;
	
-- Investigate missing lower confidence limits

SELECT
    infection_type,

    COUNT(*) AS missing_lower_ci,

    SUM(CASE
        WHEN observed_infections = 0
        THEN 1 ELSE 0
    END) AS zero_observed_infections,

    SUM(CASE
        WHEN published_sir = 0
        THEN 1 ELSE 0
    END) AS zero_sir,

    COUNT(upper_ci) AS upper_ci_available,

    SUM(CASE
        WHEN observed_infections > 0
        THEN 1 ELSE 0
    END) AS positive_observed_infections

FROM vw_ma_infection_validation

WHERE published_sir IS NOT NULL
AND lower_ci IS NULL

GROUP BY infection_type

ORDER BY infection_type;
	
	
	-- Statistical classification of infection performance

CREATE VIEW vw_ma_infection_classification AS

SELECT
    *,

    CASE
        WHEN published_sir IS NULL
            THEN 'SIR Unavailable'

        WHEN upper_ci IS NULL
            THEN 'Insufficient CI Information'

        WHEN upper_ci < published_sir
            OR lower_ci > published_sir
            OR lower_ci > upper_ci
            THEN 'Invalid Confidence Interval'

        WHEN lower_ci IS NULL
            AND NOT (
                published_sir = 0
                AND observed_infections = 0
            )
            THEN 'Insufficient CI Information'

        WHEN upper_ci < 1
            THEN 'Significantly Lower'

        WHEN lower_ci > 1
            THEN 'Significantly Higher'

        WHEN lower_ci <= 1
            AND upper_ci >= 1
            THEN 'Not Statistically Different'

        WHEN published_sir = 0
            AND observed_infections = 0
            AND lower_ci IS NULL
            AND upper_ci >= 1
            THEN 'Not Statistically Different'

        ELSE 'Insufficient CI Information'

    END AS statistical_performance_status

FROM vw_ma_infection_validation;
	
	-- Summarize statistical infection performance

SELECT
    infection_type,

    COUNT(*) AS total_records,

    SUM(CASE
        WHEN statistical_performance_status =
            'Significantly Lower'
        THEN 1 ELSE 0
    END) AS significantly_lower,

    SUM(CASE
        WHEN statistical_performance_status =
            'Not Statistically Different'
        THEN 1 ELSE 0
    END) AS not_statistically_different,

    SUM(CASE
        WHEN statistical_performance_status =
            'Significantly Higher'
        THEN 1 ELSE 0
    END) AS significantly_higher,

    SUM(CASE
        WHEN statistical_performance_status =
            'SIR Unavailable'
        THEN 1 ELSE 0
    END) AS sir_unavailable,

    SUM(CASE
        WHEN statistical_performance_status IN (
            'Insufficient CI Information',
            'Invalid Confidence Interval'
        )
        THEN 1 ELSE 0
    END) AS review_required

FROM vw_ma_infection_classification

GROUP BY infection_type

ORDER BY infection_type;
	
	-- Identify infection surveillance priorities

SELECT
    facility_id,
    hospital_name,
    hospital_type,
    infection_type,

    observed_infections,

    ROUND(predicted_infections, 3)
        AS predicted_infections,

    ROUND(
        observed_infections - predicted_infections,
        2
    ) AS excess_infections,

    published_sir,
    lower_ci,
    upper_ci,
    statistical_performance_status

FROM vw_ma_infection_classification

WHERE statistical_performance_status =
    'Significantly Higher'

ORDER BY excess_infections DESC;
	
	
	-- Calculate pooled SIR among reporting hospitals

SELECT
    infection_type,

    COUNT(*) AS reporting_hospitals,

    SUM(observed_infections)
        AS total_observed_infections,

    ROUND(SUM(predicted_infections), 3)
        AS total_predicted_infections,

    ROUND(
        AVG(published_sir), 4
    ) AS unweighted_average_sir,

    ROUND(
        SUM(observed_infections) /
        NULLIF(SUM(predicted_infections), 0),
        4
    ) AS pooled_sir,

    ROUND(
        SUM(observed_infections) -
        SUM(predicted_infections), 2
    ) AS observed_minus_predicted

FROM vw_ma_infection_classification

WHERE published_sir IS NOT NULL
AND observed_infections IS NOT NULL
AND predicted_infections > 0

GROUP BY infection_type

ORDER BY infection_type;
	
	-- Compare pooled SIR with published state benchmarks

CREATE VIEW vw_ma_infection_aggregate AS

WITH pooled AS (
    SELECT
        infection_id,
        infection_type,
        start_date,
        end_date,

        COUNT(*) AS reporting_hospitals,

        SUM(observed_infections)
            AS total_observed_infections,

        SUM(predicted_infections)
            AS total_predicted_infections,

        AVG(published_sir)
            AS unweighted_average_sir,

        SUM(observed_infections) /
        NULLIF(SUM(predicted_infections), 0)
            AS pooled_sir

    FROM vw_ma_infection_classification

    WHERE published_sir IS NOT NULL
    AND observed_infections IS NOT NULL
    AND predicted_infections > 0

    GROUP BY
        infection_id,
        infection_type,
        start_date,
        end_date
)

SELECT
    p.*,

    b.numeric_score AS published_ma_sir,

    ROUND(
        p.pooled_sir - b.numeric_score, 4
    ) AS difference_from_state_sir,

    ROUND(
        p.total_observed_infections -
        p.total_predicted_infections, 2
    ) AS observed_minus_predicted

FROM pooled p

LEFT JOIN fact_benchmark b
    ON b.measure_id = p.infection_id || '_SIR'
    AND b.measure_category =
        'Healthcare-Associated Infections'
    AND b.benchmark_level = 'State'
    AND b.geography = 'MA'
    AND b.start_date = p.start_date
    AND b.end_date = p.end_date;
	
	-- Validate aggregate infection comparisons

SELECT
    infection_type,
    reporting_hospitals,

    ROUND(unweighted_average_sir, 4)
        AS average_sir,

    ROUND(pooled_sir, 4)
        AS calculated_pooled_sir,

    published_ma_sir,

    difference_from_state_sir,

    observed_minus_predicted

FROM vw_ma_infection_aggregate

ORDER BY infection_type;


-- Profile Patient Safety Indicators

SELECT
    measure_id,
    measure_name,

    COUNT(*) AS total_records,

    COUNT(numeric_score) AS reported_scores,

    COUNT(*) - COUNT(numeric_score)
        AS unavailable_scores,

    ROUND(
        COUNT(numeric_score) * 100.0 /
        COUNT(*), 2
    ) AS reporting_coverage_pct,

    ROUND(MIN(numeric_score), 4)
        AS minimum_score,

    ROUND(AVG(numeric_score), 4)
        AS average_score,

    ROUND(MAX(numeric_score), 4)
        AS maximum_score,

    MAX(national_benchmark)
        AS national_benchmark,

    COUNT(lower_estimate)
        AS lower_ci_available,

    COUNT(higher_estimate)
        AS upper_ci_available

FROM vw_ma_benchmark_comparison

WHERE measure_category =
    'Complications and Mortality'

AND measure_id LIKE 'PSI_%'

GROUP BY
    measure_id,
    measure_name

ORDER BY measure_id;

-- Create Patient Safety Indicator analytical view

CREATE VIEW vw_ma_psi_performance AS

SELECT
    facility_id,
    hospital_name,
    hospital_type,
    measure_id,
    measure_name,
    start_date,
    end_date,

    numeric_score AS psi_score,
    denominator,
    national_benchmark,
    lower_estimate AS lower_ci,
    higher_estimate AS upper_ci,
    compared_to_national,
    data_status,
    footnote,

    ROUND(
        national_benchmark - numeric_score,
        4
    ) AS adjusted_national_gap,

    ROUND(
        (numeric_score - national_benchmark)
        * 100.0 /
        NULLIF(national_benchmark, 0),
        2
    ) AS relative_difference_pct,

    CASE
        WHEN numeric_score IS NULL
            THEN 'Score Unavailable'

        WHEN national_benchmark IS NULL
            THEN 'Benchmark Unavailable'

        WHEN numeric_score < national_benchmark
            THEN 'Favorable'

        WHEN numeric_score > national_benchmark
            THEN 'Unfavorable'

        ELSE 'At Benchmark'

    END AS descriptive_performance_status,

    CASE
        WHEN measure_id = 'PSI_90'
            THEN 'Composite'
        ELSE 'Component'
    END AS indicator_type

FROM vw_ma_benchmark_comparison

WHERE measure_category =
    'Complications and Mortality'

AND measure_id LIKE 'PSI_%';


-- Validate PSI performance classifications

SELECT
    measure_id,

    COUNT(*) AS total_records,

    COUNT(psi_score) AS reported_scores,

    SUM(CASE
        WHEN descriptive_performance_status =
            'Favorable'
        THEN 1 ELSE 0
    END) AS favorable,

    SUM(CASE
        WHEN descriptive_performance_status =
            'Unfavorable'
        THEN 1 ELSE 0
    END) AS unfavorable,

    SUM(CASE
        WHEN descriptive_performance_status =
            'At Benchmark'
        THEN 1 ELSE 0
    END) AS at_benchmark,

    SUM(CASE
        WHEN descriptive_performance_status =
            'Score Unavailable'
        THEN 1 ELSE 0
    END) AS unavailable,

    SUM(CASE
        WHEN descriptive_performance_status =
            'Benchmark Unavailable'
        THEN 1 ELSE 0
    END) AS benchmark_unavailable

FROM vw_ma_psi_performance

GROUP BY measure_id

ORDER BY measure_id;

-- Profile official CMS PSI comparison classifications

SELECT
    compared_to_national AS cms_classification,

    COUNT(*) AS total_records,

    COUNT(psi_score) AS reported_scores,

    SUM(CASE
        WHEN descriptive_performance_status =
            'Favorable'
        THEN 1 ELSE 0
    END) AS numerically_favorable,

    SUM(CASE
        WHEN descriptive_performance_status =
            'Unfavorable'
        THEN 1 ELSE 0
    END) AS numerically_unfavorable,

    SUM(CASE
        WHEN descriptive_performance_status =
            'At Benchmark'
        THEN 1 ELSE 0
    END) AS at_benchmark,

    SUM(CASE
        WHEN descriptive_performance_status =
            'Score Unavailable'
        THEN 1 ELSE 0
    END) AS score_unavailable

FROM vw_ma_psi_performance

GROUP BY compared_to_national

ORDER BY compared_to_national;

-- Standardize CMS patient safety classifications

CREATE VIEW vw_ma_psi_classification AS

SELECT
    *,

    CASE
        WHEN compared_to_national IN (
            'Better Than the National Rate',
            'Better Than the National Value'
        )
            THEN 'Better Than National'

        WHEN compared_to_national IN (
            'No Different Than the National Rate',
            'No Different Than the National Value'
        )
            THEN 'No Different Than National'

        WHEN compared_to_national IN (
            'Worse Than the National Rate',
            'Worse Than the National Value'
        )
            THEN 'Worse Than National'

        WHEN compared_to_national =
            'Number of Cases Too Small'
            THEN 'Insufficient Cases'

        WHEN compared_to_national =
            'Not Available'
            THEN 'Unavailable'

        ELSE 'Review Required'

    END AS cms_performance_status,

    CASE
        WHEN compared_to_national IN (
            'Worse Than the National Rate',
            'Worse Than the National Value'
        )
            THEN 1

        WHEN psi_score IS NULL
            THEN NULL

        ELSE 0

    END AS patient_safety_priority_flag

FROM vw_ma_psi_performance;


-- Validate standardized PSI classifications

SELECT
    measure_id,

    COUNT(*) AS total_records,

    COUNT(psi_score) AS reported_scores,

    SUM(CASE
        WHEN cms_performance_status =
            'Better Than National'
        THEN 1 ELSE 0
    END) AS better,

    SUM(CASE
        WHEN cms_performance_status =
            'No Different Than National'
        THEN 1 ELSE 0
    END) AS no_different,

    SUM(patient_safety_priority_flag)
        AS worse,

    SUM(CASE
        WHEN cms_performance_status =
            'Insufficient Cases'
        THEN 1 ELSE 0
    END) AS insufficient_cases,

    SUM(CASE
        WHEN cms_performance_status =
            'Unavailable'
        THEN 1 ELSE 0
    END) AS unavailable,

    SUM(CASE
        WHEN cms_performance_status =
            'Review Required'
        THEN 1 ELSE 0
    END) AS review_required

FROM vw_ma_psi_classification

GROUP BY measure_id

ORDER BY measure_id;


-- Create hospital-level patient safety summary

CREATE VIEW vw_ma_psi_hospital_summary AS

SELECT
    facility_id,
    hospital_name,
    hospital_type,
    start_date,
    end_date,

    COUNT(*) AS total_psi_measures,

    COUNT(psi_score) AS reported_measures,

    ROUND(
        COUNT(psi_score) * 100.0 /
        COUNT(*), 2
    ) AS reporting_coverage_pct,

    SUM(CASE
        WHEN indicator_type = 'Component'
        AND patient_safety_priority_flag = 1
        THEN 1 ELSE 0
    END) AS flagged_component_count,

    MAX(CASE
        WHEN measure_id = 'PSI_90'
        THEN psi_score
    END) AS psi_90_score,

    MAX(CASE
        WHEN measure_id = 'PSI_90'
        THEN cms_performance_status
    END) AS psi_90_status,

    GROUP_CONCAT(
        CASE
            WHEN indicator_type = 'Component'
            AND patient_safety_priority_flag = 1
            THEN measure_name
        END, '; '
    ) AS flagged_indicators

FROM vw_ma_psi_classification

GROUP BY
    facility_id,
    hospital_name,
    hospital_type,
    start_date,
    end_date;

-- Identify hospitals requiring patient safety review

SELECT
    facility_id,
    hospital_name,
    reported_measures,
    reporting_coverage_pct,
    flagged_component_count,
    psi_90_score,
    psi_90_status,
    flagged_indicators

FROM vw_ma_psi_hospital_summary

WHERE flagged_component_count > 0
OR psi_90_status = 'Worse Than National'

ORDER BY
    flagged_component_count DESC,
    psi_90_score DESC;

	-- Profile hospital-level KPI reporting coverage

SELECT
    facility_id,
    hospital_name,
    hospital_type,

    COUNT(*) AS total_kpi_records,

    COUNT(numeric_score) AS reported_kpis,

    COUNT(*) - COUNT(numeric_score)
        AS unavailable_kpis,

    ROUND(
        COUNT(numeric_score) * 100.0 /
        COUNT(*), 2
    ) AS reporting_coverage_pct,

    SUM(CASE
        WHEN national_performance_status =
            'Favorable'
        THEN 1 ELSE 0
    END) AS favorable_kpis,

    SUM(CASE
        WHEN national_performance_status =
            'Unfavorable'
        THEN 1 ELSE 0
    END) AS unfavorable_kpis

FROM vw_ma_kpi_classification

GROUP BY
    facility_id,
    hospital_name,
    hospital_type

ORDER BY
    reporting_coverage_pct ASC,
    hospital_name;
	
	
	-- Create hospital-level KPI reporting summary

CREATE VIEW vw_ma_hospital_kpi_summary AS

WITH coverage AS (

    SELECT
        facility_id,
        hospital_name,
        hospital_type,

        COUNT(*) AS existing_kpi_records,

        (SELECT COUNT(*) FROM dim_kpi)
            AS selected_kpi_count,

        COUNT(numeric_score) AS reported_kpis,

        COUNT(*) - COUNT(numeric_score)
            AS unavailable_kpis,

        SUM(CASE
            WHEN national_performance_status =
                'Favorable'
            THEN 1 ELSE 0
        END) AS favorable_kpis,

        SUM(CASE
            WHEN national_performance_status =
                'Unfavorable'
            THEN 1 ELSE 0
        END) AS unfavorable_kpis,

        SUM(CASE
            WHEN national_performance_status =
                'At Benchmark'
            THEN 1 ELSE 0
        END) AS at_benchmark_kpis

    FROM vw_ma_kpi_classification

    GROUP BY
        facility_id,
        hospital_name,
        hospital_type
)

SELECT
    *,

    selected_kpi_count - existing_kpi_records
        AS absent_kpi_records,

    ROUND(
        reported_kpis * 100.0 /
        NULLIF(existing_kpi_records, 0), 2
    ) AS reporting_coverage_pct,

    ROUND(
        reported_kpis * 100.0 /
        NULLIF(selected_kpi_count, 0), 2
    ) AS portfolio_coverage_pct,

    CASE
        WHEN reported_kpis = 0
            THEN 'No Reporting'

        WHEN reported_kpis = existing_kpi_records
            THEN 'Complete Coverage'

        WHEN reported_kpis * 1.0 /
            existing_kpi_records >= 0.80
            THEN 'High Coverage'

        WHEN reported_kpis * 1.0 /
            existing_kpi_records >= 0.50
            THEN 'Moderate Coverage'

        ELSE 'Low Coverage'

    END AS reporting_coverage_status

FROM coverage;
	
	
	
	-- Validate hospital reporting coverage summary

SELECT
    COUNT(*) AS total_hospitals,

    SUM(selected_kpi_count)
        AS selected_kpi_combinations,

    SUM(existing_kpi_records)
        AS existing_records,

    SUM(absent_kpi_records)
        AS absent_records,

    SUM(reported_kpis)
        AS reported_scores,

    SUM(unavailable_kpis)
        AS unavailable_scores,

    ROUND(
        SUM(reported_kpis) * 100.0 /
        SUM(existing_kpi_records), 2
    ) AS reporting_coverage_pct,

    ROUND(
        SUM(reported_kpis) * 100.0 /
        SUM(selected_kpi_count), 2
    ) AS portfolio_coverage_pct

FROM vw_ma_hospital_kpi_summary;

-- Analyze KPI reporting coverage by hospital type

SELECT
    hospital_type,

    COUNT(*) AS total_hospitals,

    SUM(selected_kpi_count)
        AS selected_kpi_combinations,

    SUM(existing_kpi_records)
        AS existing_records,

    SUM(reported_kpis)
        AS reported_scores,

    SUM(unavailable_kpis)
        AS unavailable_scores,

    SUM(absent_kpi_records)
        AS absent_records,

    ROUND(
        SUM(reported_kpis) * 100.0 /
        NULLIF(SUM(existing_kpi_records), 0),
        2
    ) AS reporting_coverage_pct,

    ROUND(
        SUM(reported_kpis) * 100.0 /
        NULLIF(SUM(selected_kpi_count), 0),
        2
    ) AS portfolio_coverage_pct,

    SUM(CASE
        WHEN reporting_coverage_status =
            'Complete Coverage'
        THEN 1 ELSE 0
    END) AS complete_reporting_hospitals,

    SUM(CASE
        WHEN reported_kpis = 0
        THEN 1 ELSE 0
    END) AS no_reporting_hospitals

FROM vw_ma_hospital_kpi_summary

GROUP BY hospital_type

ORDER BY reporting_coverage_pct DESC;


-- Create measure-level reporting coverage view

CREATE VIEW vw_ma_kpi_reporting_coverage AS

SELECT
    measure_id,
    kpi_name,
    measure_category,
    dashboard_group,

    COUNT(DISTINCT facility_id)
        AS hospitals_with_records,

    (SELECT COUNT(DISTINCT facility_id)
     FROM vw_ma_kpi_classification)
        AS portfolio_hospitals,

    COUNT(numeric_score)
        AS reported_scores,

    COUNT(*) - COUNT(numeric_score)
        AS unavailable_scores,

    (SELECT COUNT(DISTINCT facility_id)
     FROM vw_ma_kpi_classification)
        - COUNT(DISTINCT facility_id)
        AS absent_records,

    ROUND(
        COUNT(numeric_score) * 100.0 /
        COUNT(*), 2
    ) AS reporting_coverage_pct,

    ROUND(
        COUNT(numeric_score) * 100.0 /
        (SELECT COUNT(DISTINCT facility_id)
         FROM vw_ma_kpi_classification), 2
    ) AS portfolio_coverage_pct

FROM vw_ma_kpi_classification

GROUP BY
    measure_id,
    kpi_name,
    measure_category,
    dashboard_group;

-- Validate measure-level reporting coverage

SELECT
    kpi_name,
    hospitals_with_records,
    portfolio_hospitals,
    reported_scores,
    unavailable_scores,
    absent_records,
    reporting_coverage_pct,
    portfolio_coverage_pct

FROM vw_ma_kpi_reporting_coverage

ORDER BY reporting_coverage_pct DESC;

-- Investigate unavailable KPI scores and CMS footnotes

SELECT
    kpi_name,
    data_status,
    raw_score,
    compared_to_national,
    footnote,

    COUNT(*) AS affected_records

FROM vw_ma_kpi_classification

WHERE numeric_score IS NULL

GROUP BY
    kpi_name,
    data_status,
    raw_score,
    compared_to_national,
    footnote

ORDER BY
    kpi_name,
    affected_records DESC;

SELECT *
FROM raw_footnotes;

-- Inspect CMS footnote crosswalk structure

PRAGMA table_info(raw_footnotes);
	
	-- Create missing-data explanation view

CREATE VIEW vw_ma_kpi_missing_explanations AS

SELECT
    p.facility_id,
    p.hospital_name,
    p.hospital_type,
    p.measure_id,
    p.kpi_name,
    p.measure_category,
    p.start_date,
    p.end_date,
    p.raw_score,
    p.data_status,
    p.footnote AS footnote_code,
    f."Footnote Text" AS footnote_description,

    CASE
        WHEN f."Footnote Text" IS NOT NULL
            THEN 'Reason Documented'
        ELSE 'Reason Unknown'
    END AS missing_reason_status

FROM vw_ma_kpi_classification p

LEFT JOIN raw_footnotes f
    ON TRIM(CAST(p.footnote AS TEXT)) =
       TRIM(CAST(f."Footnote" AS TEXT))

WHERE p.numeric_score IS NULL;
	
	-- Validate missing-data explanation mapping

SELECT
    COUNT(*) AS unavailable_records,

    COUNT(DISTINCT facility_id)
        AS affected_hospitals,

    COUNT(DISTINCT measure_id)
        AS affected_kpis,

    COUNT(footnote_description)
        AS documented_reasons,

    SUM(CASE
        WHEN footnote_description IS NULL
        THEN 1 ELSE 0
    END) AS unknown_reasons,

    ROUND(
        COUNT(footnote_description) * 100.0 /
        COUNT(*), 2
    ) AS explanation_coverage_pct

FROM vw_ma_kpi_missing_explanations;
	
	
	
	
	
	
	
	
