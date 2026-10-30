/*
**RQ1 — Crop distribution and geographical variation**

RATIONALE: What is cultivated, and where?
Establishes the composition and geographical distribution of recorded cultivation.

Which crops are most frequently cultivated in the recorded dry-season sample, and how does their distribution vary across states and Local Government Areas (LGAs)?

Analytics and visualizations
- Count records by crop.
- Count distinct households per crop, where the data supports that interpretation.
- Compare crop composition across states and selected LGAs using proportions.
- Plot a horizontal bar chart for the most frequent crops.
- Use a state-by-crop heatmap or a 100% stacked bar chart for geographical composition.

COLUMNS:
	total_harvest_quantity_kg
	harvest_loss_percentage
	harvest_loss_quantity_kg
	plot_has_irrigation_infrastructure
	plot_has_greenhouse_or_high_shelter
	plot_area_acres
	plot_area_square_meters
	input_type (fertilizer, insecticides and herbicides)
	input_qty_kg
	crop_name
	crop_type
	plot_planted_percentage
	total_quantity_of_seeds_or_seedlings_planted
	seed_quantity_unit
	household_id
	state
	lga
	sector
	crop_name
	crop_id
*/

SELECT *
FROM crops_dryseason_formatted
LIMIT 10;

/*
============================================================
		Rate of Missingness
============================================================
*/

-- Number of rows where crop name is unknown.
SELECT 
	SUM(crop_name IS NULL) as null_count,
	SUM(crop_name IS NULL) * 100.0 / COUNT(*)  null_pcg_crop_name,
	COUNT(*) as total_rows
FROM crops_dryseason_formatted;

-- Number of missing state values
SELECT 
	SUM(state IS NULL) as state_null_count,
	SUM(state IS NULL) * 100.0 / COUNT(*) null_pcg_state,
	COUNT(*) as total_rows
FROM crops_dryseason_formatted;

-- Number of missing lga values
SELECT 
	SUM(lga IS NULL) as lga_null_count,
	SUM(lga IS NULL) * 100.0 / COUNT(*) null_pcg_lga,
	COUNT(*) as total_rows
FROM crops_dryseason_formatted;

-- Null valuation harvest
SELECT 
	SUM(total_harvest_quantity_kg IS NULL) as missing_harvest_quantity_entries,
	SUM(total_harvest_quantity_kg is Null) * 100.0 / COUNT(*) missing_quantity_entries_pcg,
	COUNT(*) total_entries
FROM crops_dryseason_formatted;

/*
*******************************************************************
						PROFILING.
********************************************************************
		Empty strings or whitespace in text fields.
		Duplicate records.
		Negative harvest quantities.
		Inconsistent spellings of crop names or states.
		Implausible harvest values.
		Incorrect household-to-crop relationships.

*/
-- empty string check crop name
SELECT 
	DISTINCT state
FROM crops_dryseason_formatted;

/*
=====================================
		ANALYTICS
=====================================
*/ 
-- crops farmed in dry season
SELECT 
	DISTINCT crop_name crops_farmed_in_dryseason
FROM crops_dryseason_formatted;

-- Identify the most commonly farmed crop in each state
WITH state_crop_data AS (
	SELECT 
		state,
		crop_name,
		COUNT(DISTINCT household_id) as crop_farmers_count,
		RANK() OVER ( 
				PARTITION BY
					state
				ORDER BY
					COUNT(DISTINCT household_id) DESC
			) crop_rank_by_state
	FROM crops_dryseason_formatted
	GROUP BY 
		state,
		crop_name
)	SELECT 
		state,
		crop_name,
		crop_farmers_count most_farmed_crop_by_families
	FROM state_crop_data
	WHERE crop_rank_by_state = 1
	ORDER BY
		state ASC;


-- Identify the least commonly farmed crop in each state
WITH state_crop_data AS (
	SELECT 
		state,
		crop_name,
		COUNT(DISTINCT household_id) as crop_farmers_count,
		ROW_NUMBER() OVER ( 
				PARTITION BY
					state
				ORDER BY
					COUNT(DISTINCT household_id) ASC
			) crop_rank_by_state
	FROM crops_dryseason_formatted
	GROUP BY 
		state,
		crop_name
)	SELECT 
		state,
		crop_name,
		crop_farmers_count least_farmed_crop_by_families
	FROM state_crop_data
	WHERE crop_rank_by_state = 1
	ORDER BY 
		state ASC;

-- state with the most farm houses
SELECT 
	state,
	COUNT(DISTINCT household_id) as household_farms_count
FROM crops_dryseason_formatted
GROUP BY 
	state
ORDER BY
	household_farms_count DESC;
	
-- largest producing state
SELECT 
	state,
	SUM(
		CASE 
			WHEN total_harvest_quantity_kg > 0
				THEN total_harvest_quantity_kg
			ELSE 0.0
		END
	) / 1000.0 as total_production_by_state_tonne
FROM crops_dryseason_formatted
GROUP BY
	state
ORDER BY
	total_production_by_state_tonne DESC;
	
-- Agricultural Activity per state
SELECT 
	state,
	SUM(
		CASE 
			WHEN total_harvest_quantity_kg > 0
				THEN total_harvest_quantity_kg
		END
	) / 1000.0 as harvest_quantity_tonnes,
	COUNT(DISTINCT household_id) no_of_farming_households
FROM crops_dryseason_formatted
GROUP BY 
	state
ORDER BY 
	state ASC;
	


-- Calculate each crop's percentage of farming households
-- what percentage of homes farm a certain produce
SELECT 
	crop_name,
	COUNT(DISTINCT household_id)  * 100.0 / 
		(
			SELECT 
				COUNT(DISTINCT household_id)
			FROM crops_dryseason_formatted
		)
	as pcg_households_that_farm_crop
FROM crops_dryseason_formatted
GROUP BY 
	crop_name
ORDER BY
	pcg_households_that_farm_crop DESC;
	
-- Count the number of distinct crops farmed in each LGA
SELECT 
	lga,
	COUNT(DISTINCT crop_name) as distinct_crop_count
FROM crops_dryseason_formatted
GROUP BY
	lga,
	state
ORDER BY 
	distinct_crop_count DESC;
	


-- Compare crop distribution least farmed and most farmed - I grouped per state.
WITH crop_popularity_per_state AS (
	SELECT
		state,
		COUNT(DISTINCT household_id) farmer_count_per_state
	FROM crops_dryseason_formatted
	GROUP BY 
		state
), crop_count_per_crop_per_state AS (
	SELECT 
		state,
		crop_name,
		COUNT(DISTINCT household_id) farmer_count_state_per_crop,
		ROW_NUMBER() OVER(
			PARTITION BY state
			ORDER BY
				COUNT(DISTINCT household_id) DESC
		) as crop_rank_first,
		ROW_NUMBER() OVER (
			PARTITION BY state
			ORDER BY
				COUNT(DISTINCT household_id) ASC
		) as crop_rank_last
	FROM crops_dryseason_formatted
	GROUP BY 
		state,
		crop_name
)
SELECT 
	t1.state,
	t2.crop_name,
	t2.farmer_count_state_per_crop,
	t2.farmer_count_state_per_crop * 100.0 / t1.farmer_count_per_state crop_distribution_in_state
FROM crop_popularity_per_state as t1
JOIN crop_count_per_crop_per_state as t2
	ON t1.state = t2.state
WHERE 
	t2.crop_rank_first = 1 or t2.crop_rank_last = 1;
	
-- Compare crop distribution across states
WITH crop_count_table AS (
	SELECT 
		crop_name,
		COUNT(DISTINCT household_id) crop_count_total
	FROM crops_dryseason_formatted
	GROUP BY 
		crop_name
), state_contribution_per_crop_table AS (
	SELECT
		state,
		crop_name,
		COUNT(DISTINCT household_id) crop_contribution_per_state
	FROM crops_dryseason_formatted
	GROUP BY
		state,
		crop_name
) 
SELECT 
	t2.crop_name,
	t2.state,
	t2.crop_contribution_per_state * 100.0 / t1.crop_count_total state_contribution_per_crop
FROM crop_count_table as t1
LEFT JOIN state_contribution_per_crop_table as t2
	ON t1.crop_name = t2.crop_name
ORDER BY
	t2.crop_name,
	state_contribution_per_crop DESC;


-- 10. Count distinct farming households per LGA, ranking LGAs from highest to lowest.
SELECT 
	lga,
	RANK() OVER (
		ORDER BY
			COUNT(DISTINCT household_id) DESC
	) as lga_rank,
	COUNT(DISTINCT household_id) as farming_households
FROM crops_dryseason_formatted
GROUP BY 
	lga;

	
-- 11. Compare the number of distinct crops across LGAs within each state.
SELECT 
	state,
	lga,
	COUNT(DISTINCT crop_name) as disntinct_crop_count
FROM crops_dryseason_formatted
GROUP BY
	state,
	lga
ORDER BY
	state ASC;
	
-- 12. Determine which states have the most concentrated crop distribution by comparing household counts across their recorded crops.
WITH state_table AS (
	SELECT 
		state,
		COUNT(DISTINCT household_id) household_count_per_state
	FROM crops_dryseason_formatted
	GROUP BY
		state
), state_crop_table AS (
	SELECT 
		state,
		crop_name,
		COUNT(DISTINCT household_id) household_count_state_and_crop
	FROM crops_dryseason_formatted
	GROUP BY
		state,
		crop_name
)
SELECT 
	t1.state as state,
	t2.crop_name crop_name,
	SUM(t2.household_count_state_and_crop * 100.0 / t1.household_count_per_state) distribution_conc_pcg
FROM state_table as t1
JOIN state_crop_table as t2
	ON t1.state = t2.state
GROUP BY
	t1.state
LIMIT 5;

/*
*********************************************************************************************
					Crop participation Nationwide
*********************************************************************************************
*/
-- Rank the top 5 most commonly farmed crops
SELECT 
	crop_name,
	COUNT(DISTINCT household_id) farm_count
FROM crops_dryseason_formatted
GROUP BY 
	crop_name
ORDER BY
	farm_count DESC
LIMIT 5;

-- Find the least commonly farmed crops
SELECT 
	crop_name,
	COUNT(DISTINCT household_id) farm_count
FROM crops_dryseason_formatted
GROUP BY 
	crop_name
ORDER BY
	farm_count ASC;

/*
*********************************************************************************************
					Crop participation by state
*********************************************************************************************
*/
-- Find the top 5 most farmed in crops each state
WITH ranked_crops AS (
	SELECT 
		state,
		crop_name,
		COUNT(DISTINCT household_id) as farm_count,
		ROW_NUMBER() OVER (
			PARTITION BY state
			ORDER BY 
				COUNT(DISTINCT household_id) DESC
		) as crop_rank
	FROM crops_dryseason_formatted
	GROUP BY 
		crop_name,
		state
)
SELECT 
	state,
	crop_name,
	farm_count,
	crop_rank
FROM ranked_crops
WHERE crop_rank <= 5;

/*
*********************************************************************************************
			Crop diversity and concentration by state
*********************************************************************************************
*/
-- Of all households recorded as farming a particular crop nationwide, what percentage are associated with each state?
WITH crop_distribution_per_crop AS (
	SELECT 
		crop_name,
		COUNT(DISTINCT household_id) household_count_per_crop
	FROM crops_dryseason_formatted
	GROUP BY
		crop_name
), crop_distribution_state AS (
	SELECT 
		state,
		crop_name,
		COUNT(DISTINCT household_id) as state_household_count
	FROM crops_dryseason_formatted
	GROUP BY 
		state,
		crop_name
)
SELECT 
	t2.state,
	t1.crop_name,
	t2.state_household_count * 100.0 / t1.household_count_per_crop state_share_on_crop_farm
FROM crop_distribution_per_crop as t1
JOIN crop_distribution_state as t2
	ON t1.crop_name = t2.crop_name
ORDER BY 
	t2.state ASC;

-- 13b. Crop concentration within each state using Harfindhal-Hirshman Index
-- How concentrated is crop farming within each state? using HHI (Harfindhal-Hirshman Index)
-- total distinct families farming in the state
-- total distinct families farming a crop in the state
-- average of both total and squared
-- sum averages to get states HHI.

WITH state_totals as (
	SELECT 
		state,
		COUNT(DISTINCT household_id) total_households
	FROM crops_dryseason_formatted
	GROUP BY state
), state_crop_counts as (
	SELECT 
		state,
		crop_name,
		COUNT(DISTINCT household_id) crop_households
	FROM crops_dryseason_formatted
	GROUP BY 
		state,
		crop_name
)
SELECT 
	t1.state,
	SUM(
		(1.0 * t2.crop_households / t1.total_households) *
		(1.0 * t2.crop_households / t1.total_households)
	) as hhi
FROM state_totals as t1
JOIN state_crop_counts as t2
	ON t1.state = t2.state
GROUP BY t1.state;

-- 13c. Of all households recorded as farming a particular crop nationwide, what percentage are associated with each sector?
WITH crop_distribution_per_crop AS (
	SELECT 
		crop_name,
		COUNT(DISTINCT household_id) household_count_per_crop
	FROM crops_dryseason_formatted
	GROUP BY
		crop_name
), crop_distribution_sector AS (
	SELECT 
		sector,
		crop_name,
		COUNT(DISTINCT household_id) household_crop_count_per_sector
	FROM crops_dryseason_formatted
	GROUP BY
		crop_name,
		sector
)
SELECT 
	t2.sector,
	t1.crop_name,
	t2.household_crop_count_per_sector * 100.0 / t1.household_count_per_crop crop_distribution_by_sector_pcg
FROM crop_distribution_per_crop as t1
JOIN crop_distribution_sector as t2
	ON t1.crop_name = t2.crop_name;
	
-- 13d. No of Distinct Crops Farmed per State
SELECT 
	state,
	COUNT(DISTINCT crop_name) no_of_crops_farmed
FROM crops_dryseason_formatted
GROUP BY 
	state
ORDER BY 
	no_of_crops_farmed DESC;

/*
*********************************************************************************************
			Geographic Specialization
*********************************************************************************************
*/
-- Identify crops recorded in only one state
with single_state_crops AS (
	select 
		crop_id
	FROM crops_dryseason_formatted
	GROUP BY crop_id
	HAVING COUNT(DISTINCT state) = 1
)
SELECT 
	t1.state,
	t1.crop_name
FROM crops_dryseason_formatted as t1
JOIN single_state_crops as t2
	ON t1.crop_id = t2.crop_id
GROUP BY t1.state;

-- Crops whose household participation is concentrated in a few states.
-- Least farmed


-- 15. Identify state–crop combinations with very few recorded farming households, which may warrant further investigation.
-- does the same household-crop-plot combination appear multiple times?

SELECT *
FROM crops_dryseason_formatted
LIMIT 1;

SELECT
    household_id,
    crop_id,
    plot_id,
    COUNT(*) AS row_count
FROM crops_dryseason_formatted
GROUP BY
    household_id,
    crop_id,
    plot_id
HAVING COUNT(*) > 1
ORDER BY
    row_count DESC;

	
/*
**RQ2 — Harvest patterns by crop and location**

RATIONALE: What harvest quantities are recorded?
Explores differences in recorded harvest quantities by crop and location.

How do reported dry-season harvest quantities vary across crops and geographical locations, and which crops contribute the largest share of the recorded harvest quantities?

Analytics and visualizations
- Calculate total and median harvest quantities by crop.
- Calculate means and other distributional summaries where appropriate.
- Compare harvest quantities across selected locations.
- Use bar charts for comparable totals and box plots for distributions.
- Inspect skewness and extreme values before deciding how to present the data.
*/
-- HARVEST DATASET PROFILING
--  table name: harvest_dryseason_formatted

-- no OF NULL crop_name entries
SELECT 
	SUM(crop_name IS NULL) as null_count,
	SUM(crop_name IS NULL) * 100.0 / COUNT(*)  null_pcg_crop_name,
	COUNT(*) as total_rows
FROM harvest_dryseason_formatted;

-- Number of missing state values
SELECT 
	SUM(state IS NULL) as state_null_count,
	SUM(state IS NULL) * 100.0 / COUNT(*) null_pcg_state,
	COUNT(*) as total_rows
FROM harvest_dryseason_formatted;

-- Number of missing lga values
SELECT 
	SUM(lga IS NULL) as lga_null_count,
	SUM(lga IS NULL) * 100.0 / COUNT(*) null_pcg_lga,
	COUNT(*) as total_rows
FROM harvest_dryseason_formatted;

-- Null valuation harvest
SELECT 
	SUM(total_harvest_quantity_kg IS NULL) as missing_harvest_quantity_entries,
	SUM(total_
	harvest_quantity_kg is Null) * 100.0 / COUNT(*) missing_quantity_entries_pcg,
	COUNT(*) total_entries
FROM harvest_dryseason_formatted;

/*
*************************************************************************************
					Research Question 2 — Harvest patterns by crop and location
*************************************************************************************
*/
DROP VIEW IF EXISTS crop_totals;
CREATE VIEW crop_totals AS
SELECT 
	crop_id,
	crop_name,
	SUM(
	CASE 
		WHEN total_harvest_quantity_kg IS NOT NULL
			AND total_harvest_quantity_kg > 0.0
			THEN total_harvest_quantity_kg
		ELSE 0.0
	END) total_harvest_per_crop_kg
FROM harvest_dryseason_formatted
GROUP BY
	crop_id, crop_name;
	
CREATE VIEW state_crop_totals as 
SELECT 
	state,
	crop_id,
	crop_name,
	SUM(
	CASE 
		WHEN total_harvest_quantity_kg IS NOT NULL
			AND total_harvest_quantity_kg > 0.0
			THEN total_harvest_quantity_kg
		ELSE 0.0
	END) total_harvest_per_state
FROM harvest_dryseason_formatted
GROUP BY
	state,
	crop_id,
	crop_name;
		
-- Which states contribute the most to each crop's recorded production?
WITH percentage_and_ranking as (
	SELECT 
		t2.state state,
		t2.crop_name crop_name ,
		t2.total_harvest_per_state * 100.0 
		/ NULLIF(t1.total_harvest_per_crop_kg, 0) 
		state_contribution_pcg,
		RANK() OVER(
			PARTITION BY t2.crop_id
			ORDER BY t2.total_harvest_per_state DESC
		) as rnk
	FROM crop_totals as t1
	JOIN state_crop_totals as t2
		ON t1.crop_id = t2.crop_id
) SELECT 
	state,
	crop_name,
	state_contribution_pcg,
	rnk ranking
FROM percentage_and_ranking;
	
-- Which crops have the highest recorded harvest quantities?
-- Calculate total harvest by crop plus the number of contributing households 
SELECT 
	t2.crop_id,
	t1.crop_name,
	t2.total_harvest_per_crop_kg,
	COUNT(DISTINCT CASE
		WHEN t1.total_harvest_quantity_kg > 0
		THEN t1.household_id
	END) AS number_of_contributing_households
FROM harvest_dryseason_formatted as t1
JOIN crop_totals as t2
	ON t1.crop_id = t2.crop_id
GROUP BY 
	t2.crop_id,
	t1.crop_name,
	t2.total_harvest_per_crop_kg
ORDER BY 
	t2.total_harvest_per_crop_kg DESC;
	
-- Visualize: a ranked bar chart for total production and a box plot for household-level harvest distributions.
-- Total production measures scale; the median helps describe a typical observation without being as sensitive to extreme values as the mean.


-- Do states with more farming households also produce more?
-- Compare the number of farming households against total recorded harvest quantity per state.
SELECT
    state,
    SUM(
        CASE
            WHEN total_harvest_quantity_kg > 0
				THEN total_harvest_quantity_kg
            ELSE 0.0
        END
    ) AS total_harvest_state_kg,
    COUNT(DISTINCT 
		CASE
			WHEN total_harvest_quantity_kg > 0
				THEN household_id
		END) AS number_of_contributing_households
FROM harvest_dryseason_formatted
GROUP BY 
	state
ORDER BY 
	state;
-- Visualize: a scatter plot with one point per state.

-- Data quality requirement.
-- resolve the special negative harvest codes you encountered during profiling before 
-- calculating production totals, means, medians or percentages. 
-- Don't automatically interpret those codes as real negative harvests or as zero.


/*
**RQ3 — Relationship between seed quantity and harvest quantity**

RATIONALE: How are seed inputs related to harvest?
Explores the relationship between two quantitative variables at the appropriate observation level.

What relationship exists between the reported quantity of seed planted and the reported harvest quantity for the same crop and plot, and how does this relationship vary across crops?

Analytics and visualizations
- Examine the distributions and units of both quantities.
- Use scatter plots to explore their relationship.
- Check for extreme values, missingness and possible recording errors.
- Calculate Pearson and Spearman correlations where appropriate.
- Compare crop-specific relationships only where there are sufficient observations.
*/

/*
*************************************************************************************
					Research Question 3 — Seed quantity and harvest relationship
*************************************************************************************
*/
-- TABLE 1. seed_use_dryseason_formatted
-- TABLE 2. harvest_dryseason_formatted.

SELECT 
	COUNT(DISTINCT crop_name)
FROM seed_use_dryseason;

SELECT *
FROM seed_use_dryseason
LIMIT 100;

SELECT 
	COUNT(*) total_rows,
	COUNT(total_quantity_of_seeds_or_seedlings_planted) rows_with_quantity,
	COUNT(seed_quantity_unit) rows_with_unit,
	COUNT(total_number_of_seedlings_planted) rows_with_seedlings_count,
	SUM(
		CASE 
			WHEN total_quantity_of_seeds_or_seedlings_planted IS NOT NULL
			AND seed_quantity_unit IS NOT NULL
				THEN 1
			ELSE 0
		END) as quantity_and_unit_only,
	SUM(
		CASE 
			WHEN total_number_of_seedlings_planted IS NOT NULL
				THEN 1
			ELSE 0
		END) as number_of_seedlings_only,
	SUM (
		CASE
			WHEN total_number_of_seedlings_planted IS NOT NULL
			AND total_quantity_of_seeds_or_seedlings_planted IS NOT NULL
			AND seed_quantity_unit IS NOT NULL
				THEN 1
			ELSE 0
		END) as both_methods_present,
	SUM (
		CASE
			WHEN total_number_of_seedlings_planted IS NULL
			AND total_quantity_of_seeds_or_seedlings_planted IS NULL
			AND seed_quantity_unit IS NULL
				THEN 1
			ELSE 0
		END) as both_methods_not_present
FROM seed_use_dryseason;

SELECT 
	crop_name,
	CASE
		WHEN total_quantity_of_seeds_or_seedlings_planted IS NOT NULL
			AND seed_quantity_unit IS NOT NULL
				THEN 'quantity-based'
		WHEN total_number_of_seedlings_planted IS NOT NULL
			THEN 'count-based'
		ELSE 'missing-method'
	END as measurement_type
FROM seed_use_dryseason
GROUP BY
	crop_name,
	measurement_type
ORDER BY
	crop_name,
	measurement_type;
/*
********************************************************************************************
		PROFILING: seed_use_quantity_based_harvest.
********************************************************************************************
*/
SELECT * 
FROM seed_use_quantity_based_harvest
LIMIT 100;

SELECT 
	COUNT(DISTINCT household_id) distinct_households,
	COUNT(household_id) total_households,
	COUNT(*) total_rows
FROM seed_use_quantity_based_harvest;

SELECT 
	COUNT(total_quantity_of_seeds_or_seedlings_planted) non_null_seeds_planted_entries,
	COUNT(*) total_entries
FROM seed_use_quantity_based_harvest;

SELECT * 
FROM seed_use_quantity_based_harvest
LIMIT 100;

SELECT 
	COUNT(DISTINCT household_id) distinct_households,
	COUNT(household_id) total_households,
	COUNT(*) total_rows
FROM seed_use_quantity_based_harvest;

SELECT 
	COUNT(total_quantity_of_seeds_or_seedlings_planted) non_null_seeds_planted_entries,
	COUNT(*) total_entries
FROM seed_use_quantity_based_harvest;

DROP VIEW IF EXISTS seed_use_harvest_dryseason_formatted;
CREATE VIEW seed_use_harvest_dryseason_formatted as
SELECT *
FROM seed_use_quantity_based_harvest
WHERE 
	household_id NOT IN (
		SELECT
			household_id
		FROM seed_use_quantity_based_harvest
		WHERE
			(
				crop_sold_quantity_unprocessed_kg +
				crop_consumed_quantity_kg +
				crop_gifted_quantity_kg +
				crop_given_as_payment_quantity_kg +
				crop_used_as_animal_feed_quantity_kg +
				crop_used_as_seed_quantity_kg +
				crop_used_for_other_purposes_quantity_kg +
				storage_loss_quantity_kg
			) > total_harvest_quantity_kg
	);
	
SELECT 
	COUNT(*)
FROM seed_use_harvest_dryseason_formatted
LIMIT 10;

-- Is seed quantity associated with harvest quantity?
SELECT 
	crop_name,
	computed_total_quantity_of_seeds_planted_kg,
	total_harvest_quantity_kg
FROM seed_use_harvest_dryseason_formatted
GROUP BY 
	crop_name,
	computed_total_quantity_of_seeds_planted_kg,
	total_harvest_quantity_kg;

SELECT 
	COUNT(*) total_rows
FROM seed_use_harvest_dryseason_formatted;

SELECT 
	COUNT(*) total_rows
FROM harvest_dryseason_formatted;

/*
********************************************************************************************
		ANALYSIS: seed_use_harvest_dryseason_formatted.
********************************************************************************************
*/
SELECT 
	DISTINCT storage_loss_quantity_kg
FROM seed_use_mudu_based_harvest;
/*
*********************************** Analysis Structure **************************
	1. validate the data 
	2. Explore the distributions (calculate the counts, means, medians, ranges and create scatter plots and boxplots).
	3. Calculate correlations
	4. fit regression models
	5. investigate unusual observations.
*/
SELECT 
	*
FROM seed_use_kg_based_harvest
WHERE 
total_harvest_quantity_kg IS NULL OR
computed_total_quantity_of_seeds_planted_kg IS NULL;

SELECT COUNT(*) total_rows
FROM seed_use_kg_based_harvest;

-- Variable Distributions.
SELECT 
	COUNT(computed_total_quantity_of_seeds_planted_kg) no_observations_seeds_planted,
	COUNT(total_harvest_quantity_kg) no_observations_harvest,
	AVG(computed_total_quantity_of_seeds_planted_kg) mean_seeds_quantity,
	AVG(total_harvest_quantity_kg) mean_harvest_quantity,
	MAX(computed_total_quantity_of_seeds_planted_kg) max_seeds_quantity,
	MAX(total_harvest_quantity_kg) max_harvest_quantity,
	MIN(computed_total_quantity_of_seeds_planted_kg) min_seeds_quantity,
	MIN(total_harvest_quantity_kg) min_harvest_quantity
FROM seed_use_kg_based_harvest
WHERE 
	total_harvest_quantity_kg > 0.0 AND
	computed_total_quantity_of_seeds_planted_kg > 0.0;

/*
RQ3.1 — Is seed quantity associated with harvest quantity?
- Examine whether observations with larger seed quantities tend to have larger harvest quantities.
- Primary analysis: seed quantity in kg against harvest quantity in kg.
- Visualization: scatter plot, seed quantity on the X-axis and harvest quantity on the Y-axis.

a. correlation coefficient (pearson correlation coefficient)
b. fit a simple linear regression model
c. compare descriptive statistics
	i. number of valid observations
	ii. mean and median seed quantity
	iii. mean and median harvest quantity
	iv. minimum and maximum values.
*/

/*
RQ3.2 — Does the relationship between seed quantity and harvest quantity differ across crops?
- Compare the direction and strength of the relationship across crops.
- Restrict the primary comparison to observations with interpretable, comparable seed measurements.
- Visualization: separate scatter-plot panels for each crop.

same statistics just across crops.
CROP	OBSERVATIONS	PEARSON		REGRESSION		SLOPE
*/

/*
RQ3.3 — Are there unusual observations in the seed–harvest relationship?
- Identify observations with unusually large or small harvest quantities relative to their seed quantities.
- Investigate potential data-quality issues, extreme values, and possible agricultural explanations.
- Visualization: scatter plots with unusual observations highlighted, or a residual plot if you later fit a regression model.
a. scatter plot inspection for unusually large harvests for very small reported seed quantities
b. IQR flag outliers for inspection.
c. Regression residuals
	- once you've fitted a regression model calculate the difference between observed and predicted harvest.
*/