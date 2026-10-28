-- ============================================= Research and Analytics =============================================

/*
*************************************************************************************
					Research Question 1 — Crop distribution and geographical variation
*************************************************************************************
*/

-- ***************************************** Crop participation Nationwide ***************************************** 

-- Rank the top 5 most commonly farmed crops
SELECT 
	crop_name,
	COUNT(DISTINCT household_id) farm_count
FROM research_table
GROUP BY 
	crop_name
ORDER BY
	farm_count DESC
LIMIT 5;

-- Find the least commonly farmed crops
SELECT 
	crop_name,
	COUNT(DISTINCT household_id) farm_count
FROM research_table
GROUP BY 
	crop_name
ORDER BY
	farm_count ASC;

-- *********************************************** Crop participation by state ***********************************************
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
	FROM research_table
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


-- *********************************************** Crop diversity and concentration by state ***********************************************
-- Of all households recorded as farming a particular crop nationwide, what percentage are associated with each state?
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
	FROM research_table
	GROUP BY state
), state_crop_counts as (
	SELECT 
		state,
		crop_name,
		COUNT(DISTINCT household_id) crop_households
	FROM research_table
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
	t2.household_crop_count_per_sector * 100.0 / t1.household_count_per_crop crop_distribution_by_sector_pcg
FROM crop_distribution_per_crop as t1
JOIN crop_distribution_sector as t2
	ON t1.crop_name = t2.crop_name;
	
-- 13d. No of Distinct Crops Farmed per State
SELECT 
	state,
	COUNT(DISTINCT crop_name) no_of_crops_farmed
FROM research_table
GROUP BY 
	state
ORDER BY 
	no_of_crops_farmed DESC;

-- *********************************************** Geographic Specialization ***********************************************
-- Identify crops recorded in only one state
with single_state_crops AS (
	select 
		crop_id
	FROM research_table
	GROUP BY crop_id
	HAVING COUNT(DISTINCT state) = 1
)
SELECT 
	t1.state,
	t1.crop_name
FROM research_table as t1
JOIN single_state_crops as t2
	ON t1.crop_id = t2.crop_id
GROUP BY t1.state;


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
*************************************************************************************
					Research Question 3 — Seed quantity and harvest relationship
*************************************************************************************
*/
-- VIEW name: seed_use_harvest_dryseason_formatted
/*
********************************************************************************************
		ANALYSIS: seed_use_harvest_dryseason_formatted.
********************************************************************************************
*/

/*
*********************************** Analysis Structure **************************
	1. validate the data (*)
	2. Explore the distributions (*)
	3. Calculate correlations
	4. fit regression models
	5. investigate unusual observations.
*/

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
