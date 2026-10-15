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

DROP TABLE IF EXISTS research_table;
CREATE TEMP TABLE research_table AS
SELECT 
	t1.household_id,
	t1.state,
	t1.lga,
	t1.sector,
	t1.crop_name,
	t1.crop_id,
	t1.crop_type,
	t1.plot_planted_percentage,
	t1.total_quantity_of_seeds_or_seedlings_planted,
	t1.seed_quantity_unit,
	t2.plot_area_acres,
	t2.plot_area_square_meters,
	t1.total_harvest_quantity_kg,
	t1.harvest_loss_percentage,
	t1.harvest_loss_quantity_kg
FROM seed_use_per_crop as t1
LEFT JOIN plot_and_input as t2
	ON t1.household_id = t2.household_id
WHERE t1.total_harvest_quantity_kg IS NOT NULL;

/*
============================================================
		Rate of Missingness
============================================================
*/

-- Number of rows where crop name is unknown.
SELECT 
	SUM(crop_name IS NULL) as null_count,
	(SUM(crop_name IS NULL) / COUNT(*)) * 100 as null_pcg_crop_name,
	COUNT(*) as total_columns
FROM research_table;

-- Number of missing state values
SELECT 
	SUM(state IS NULL) as state_null_count,
	(SUM(state IS NULL) / COUNT(*)) * 100 as null_pcg_state,
	COUNT(*) as total_columns
FROM research_table;

-- Number of missing state values
SELECT 
	SUM(lga IS NULL) as lga_null_count,
	(SUM(lga IS NULL) / COUNT(*)) * 100 as null_pcg_lga,
	COUNT(*) as total_columns
FROM research_table;

-- Null valuation harvest
SELECT 
	SUM(total_harvest_quantity_kg IS NULL) as harvest_null_count,
	SUM(harvest_loss_percentage IS NULL) AS harvest_loss_pcg_null_count,
	SUM(harvest_loss_quantity_kg IS NULL) AS harvest_loss_qty_null_count,
	COUNT(*) AS row_count
FROM research_table;

/*
=====================================
		ANALYTICS
=====================================
*/ 
-- crops farmed in dry season
SELECT 
	DISTINCT crop_name
FROM research_table;

-- Identify the most commonly farmed crop in each state
SELECT 
	state,
	COUNT(DISTINCT crop_name) as crop_count
FROM research_table
GROUP BY 
	state
ORDER BY 
	COUNT(DISTINCT crop_name) DESC
LIMIT 1;

-- Identify the least commonly farmed crop in each state
SELECT 
	state,
	COUNT(DISTINCT crop_name) as crop_count
FROM research_table
GROUP BY 
	state
ORDER BY 
		COUNT(DISTINCT crop_name) ASC
LIMIT 1;

-- state with the most farm houses
SELECT 
	state,
	COUNT(DISTINCT household_id) as household_farm
FROM research_table
GROUP BY 
	state
ORDER BY
	COUNT(DISTINCT household_id) DESC;

-- crops farmed the most per state
SELECT
	state,
	crop_name,
	COUNT(DISTINCT household_id) household_count
FROM research_table
GROUP BY 
	state, 
	crop_name
ORDER BY 
	state ASC,
	COUNT(DISTINCT household_id) DESC;
	
-- largest producing per state
SELECT 
	state,
	crop_name,
	SUM(total_harvest_quantity_kg) largest_harvest_per_crop_kg
FROM research_table
GROUP BY 
	state,
	crop_name
ORDER BY
	state DESC,
	SUM(total_harvest_quantity_kg);
	
-- Agricultural Activity per state
SELECT 
	state,
	SUM(
		CASE 
			WHEN total_harvest_quantity_kg > 0
				THEN total_harvest_quantity_kg / 1000 
		END
	) as harvest_tonnes,
	SUM(plot_area_square_meters) / 4046.85642 acres_farmed,
	SUM(DISTINCT household_id) farm_households
FROM research_table
GROUP BY 
	state
ORDER BY 
	SUM(total_harvest_quantity_kg) DESC;
	
-- Rank the top 5 most commonly farmed crops
SELECT 
	crop_name,
	COUNT(crop_name) farm_count
FROM research_table
GROUP BY 
	crop_name
ORDER BY
	COUNT(crop_name) DESC
LIMIT 5;

-- Find the least commonly farmed crops
SELECT 
	crop_name,
	COUNT(crop_name) farm_count
FROM research_table
GROUP BY 
	crop_name
ORDER BY
	COUNT(crop_name) ASC
LIMIT 5;

-- Calculate each crop's percentage of farming households
-- what percentage of homes farm a certain produce
SELECT 
	crop_name,
	(COUNT(DISTINCT household_id)  * 100.0 / 
		(
			SELECT 
				COUNT(DISTINCT household_id)
			FROM research_table
		)
	)  pcg_households_that_farm_crop
FROM research_table
GROUP BY 
	crop_name;
	
-- Count the number of distinct crops farmed in each LGA
SELECT 
	state,
	lga,
	COUNT(DISTINCT crop_name) as distinct_crop_count
FROM research_table
GROUP BY
	state,
	lga
ORDER BY 
	COUNT(DISTINCT crop_name) DESC;
	
-- Find the top 5 crops by distinct household count within each state
WITH ranked_crops AS (
	SELECT 
		state,
		crop_name,
		COUNT(DISTINCT household_id) as crop_count,
		ROW_NUMBER() OVER (
			PARTITION BY state
			ORDER BY 
				COUNT(DISTINCT household_id) DESC
		) as crop_rank
	FROM research_table
	GROUP BY 
		crop_name,
		state
) 
SELECT 
	state,
	crop_name,
	crop_count,
	crop_rank
FROM ranked_crops
WHERE crop_rank BETWEEN 1 AND 5;

-- Compare crop distribution least farmed and most farmed
WITH crop_popularity AS (
	SELECT
		state,
		crop_name,
		COUNT(DISTINCT household_id) popularity,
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
	FROM research_table
	GROUP BY 
		state,
		crop_name
)
SELECT 
	state,
	crop_name,
	popularity households_that_farm_crop
FROM crop_popularity
WHERE 
	crop_rank_first = 1 or crop_rank_last = 1;
	
-- Compare crop distribution across states
WITH household_table AS (
	SELECT 
		state,
		COUNT(DISTINCT household_id) household_count
	FROM research_table
	GROUP BY 
		state
), crop_table AS (
	SELECT
		state,
		crop_name,
		COUNT(DISTINCT household_id) household_per_crop_count
	FROM research_table
	GROUP BY
		state,
		crop_name
) 
SELECT 
	t1.state,
	t2.crop_name,
	t2.household_per_crop_count * 100.0 / t1.household_count crop_distribution_pcg_per_state
FROM household_table as t1
LEFT JOIN crop_table as t2
	ON t1.state = t2.state
ORDER BY
	t1.state,
	crop_distribution_pcg_per_state;
	
-- 9. Identify crops recorded in only one state.
SELECT 
	crop_name,
	COUNT(DISTINCT state) total_states_count
FROM research_table
GROUP BY 
	crop_name
HAVING total_states_count = 1;

-- 10. Count distinct farming households per LGA, ranking LGAs from highest to lowest.
SELECT 
	lga,
	RANK() OVER (
		ORDER BY
			COUNT(DISTINCT household_id) DESC
	) as lga_rank,
	COUNT(DISTINCT household_id) as farming_households
FROM research_table
GROUP BY 
	lga;

	
-- 11. Compare the number of distinct crops across LGAs within each state.
SELECT 
	state,
	lga,
	COUNT(DISTINCT crop_name) as disntinct_crop_count
FROM research_table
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
	FROM research_table
	GROUP BY
		state
), state_crop_table AS (
	SELECT 
		state,
		crop_name,
		COUNT(DISTINCT household_id) household_count_state_and_crop
	FROM research_table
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

-- 13. Calculate the share of each state's recorded farming households associated with each crop.
WITH crop_distribution_per_crop AS (
	SELECT 
		crop_name,
		COUNT(DISTINCT household_id) household_count_per_crop
	FROM research_table
	GROUP BY
		crop_name
), crop_distribution_state AS (
	SELECT 
		state,
		crop_name,
		COUNT(DISTINCT household_id) as state_household_count
	FROM research_table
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

-- 14. Compare crop distribution across sectors to see whether the most commonly recorded crops differ by sector.
WITH crop_distribution_per_crop AS (
	SELECT 
		crop_name,
		COUNT(DISTINCT household_id) household_count_per_crop
	FROM research_table
	GROUP BY
		crop_name
), crop_distribution_sector AS (
	SELECT 
		sector,
		crop_name,
		COUNT(DISTINCT household_id) household_crop_count_per_sector
	FROM research_table
	GROUP BY
		crop_name,
		sector
)
SELECT 
	t2.sector,
	t1.crop_name,
	t2.household_crop_count_per_sector * 100.0 / t1.household_count_per_crop sector_crop_contribution_pcg
FROM crop_distribution_per_crop as t1
JOIN crop_distribution_sector as t2
	ON t1.crop_name = t2.crop_name;


-- 15. Identify state–crop combinations with very few recorded farming households, which may warrant further investigation.
WITH crop_distribution_per_crop AS (
	SELECT 
		crop_name,
		COUNT(household_id) household_count_per_crop
	FROM research_table
	GROUP BY
		crop_name
), crop_distribution_state AS (
	SELECT 
		state,
		crop_name,
		COUNT(household_id) as state_household_count
	FROM research_table
	GROUP BY 
		state,
		crop_name
)
SELECT 
	t2.state,
	t1.crop_name,
	t2.state_household_count,
	t1.household_count_per_crop,
	t2.state_household_count * 100.0 / t1.household_count_per_crop state_share_on_crop_farm,
	CASE 
		WHEN 
			(t2.state_household_count * 100.0 / t1.household_count_per_crop) < (10 * 100 / t1.household_count_per_crop)
			AND
			(t2.state_household_count * 100.0 / t1.household_count_per_crop) > (10 * 100 / SUM(t2.state_household_count * 100.0 / t1.household_count_per_crop))
		THEN 'is_sketchy'
		ELSE 'checks_out'
	END as state_crop_impact_per_household
			
FROM crop_distribution_per_crop as t1
JOIN crop_distribution_state as t2
	ON t1.crop_name = t2.crop_name
GROUP BY 
	t2.state,
	t1.crop_name
HAVING state_crop_impact_per_household = 'is_sketchy';
	
	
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
