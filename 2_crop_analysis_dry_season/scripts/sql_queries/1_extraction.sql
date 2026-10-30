SELECT *
FROM seed_use_dryseason_formatted
LIMIT 10;

SELECT *
FROM harvest_dryseason_formatted
LIMIT 10;

-- is household_id-crop_id DISTINCT 
SELECT 
	COUNT(*) total_rows,
	COUNT(DISTINCT household_id || "-" || crop_name) house_crop_count
FROM seed_use_dryseason_formatted;

SELECT 
	COUNT(*) total_rows,
	COUNT(DISTINCT household_id || "-" || crop_name) house_crop_count
FROM harvest_dryseason_formatted;

-- a household_id and crop_name doesn't occur more than once in both data sets.

CREATE VIEW seed_harvest_counted as
SELECT 
	a.household_id,
	a.household_sampling_weight harvest_sampling_weight,
	b.household_sampling_weight seed_use_sampling_weight,
	a.crop_id,
	a.crop_name,
	b.total_number_of_seedlings_planted seed_qty,
	b.measurement_type unit,
	a.total_harvest_quantity_kg harvest_qty
FROM harvest_dryseason_formatted as a
JOIN seed_use_dryseason_formatted as b
	ON a.household_id = b.household_id AND
	a.crop_name = b.crop_name;

CREATE VIEW seed_harvest_quantity as
SELECT 
	a.household_id,
	a.household_sampling_weight harvest_sampling_weight,
	b.household_sampling_weight seed_use_sampling_weight,
	a.crop_id,
	a.crop_name,
	b.total_quantity_of_seeds_or_seedlings_planted seed_qty,
	b.seed_quantity_unit unit,
	a.total_harvest_quantity_kg harvest_qty
FROM harvest_dryseason_formatted as a
JOIN seed_use_dryseason_formatted as b
	ON a.household_id = b.household_id AND
	a.crop_name = b.crop_name;
	
SELECT *
FROM crops_dryseason_formatted
LIMIT 10;

SELECT 
	COUNT(plot_planted_percentage) plot_planted_size,
	COUNT(*) total_rows,
	COUNT(plot_planted_percentage) * 100.0 / COUNT(*) valid_rows_percentage
FROM crops_dryseason_formatted;

SELECT 
	COUNT(total_harvest_quantity_kg) available_harvest_count,
	COUNT(*) total_rows,
	COUNT(total_harvest_quantity_kg) * 100.0 / COUNT(*) available_harvest_pcg
FROM crops_dryseason_formatted
WHERE plot_planted_percentage IS NOT NULL;

-- Each household planted a crop on a plot no double entries of a single crop on a plot.
SELECT 
	COUNT(*) total_rows,
	COUNT(DISTINCT household_id || "-" || crop_name || "-" || plot_id) house_crop_count
FROM crops_dryseason_formatted
WHERE total_harvest_quantity_kg  IS NOT NULL;

-- a specific number of households farmed a crop on more than one piece of land. 
-- because we cannot say exactly how much was planted per plot we assume an equal amount was farmed  in both farms and put it in our report
SELECT 
	COUNT(*) total_rows,
	COUNT(DISTINCT household_id || "-" || crop_name) house_crop_count
FROM crops_dryseason_formatted
WHERE total_harvest_quantity_kg  IS NOT NULL;

-- This is not an accurate analysis, this is an analysis based on the assumption that equal amounts of seeds were planted in both fields.
-- No point: no join.
SELECT 
	a.household_id,
	a.zone,
	a.state,
	a.lga,
	a.sector,
	a.sampling_weight crop_sampling_weight,
	a.plot_id,
	a.crop_id,
	a.crop_name,
	a.crop_type,
	a.crop_plant_count,
	b.total_number_of_seedlings_planted,
	a.plot_planted_percentage,
	a.is_irrigated,
	a.expected_harvest_area_percentage,
	a.harvested_area_percentage,
	a.total_harvest_quantity_kg
FROM crops_dryseason_formatted as a
JOIN seed_use_dryseason_formatted as b
	ON a.household_id = b.household_id AND 
	a.crop_name = b.crop_name;
	

	
	
	
	
	
	
SELECT 
	COUNT(DISTINCT household_id || "-" || plot_id || "-" || plot_area_square_meters) distinct_count
FROM plots_ds_formatted
LIMIT 10;
	
SELECT 
	*
FROM crops_dryseason_formatted
LIMIT 10;



CREATE VIEW crop_plot_formatted as 
SELECT 
	a.household_id,
	a.zone,
	a.state,
	a.lga,
	a.sector,
	a.household_sampling_weight plot_sampling_weight,
	b.sampling_weight crops_sampling_weight,
	b.crop_id,
	b.crop_name,
	b.crop_type,
	b.plot_planted_percentage,
	b.total_harvest_quantity_kg,
	a.plot_id,
	a.plot_has_irrigation_infrastructure,
	a.plot_main_irrigation_method,
	a.plot_main_irrigation_water_source,
	a.plot_has_greenhouse_or_high_shelter,
	a.plot_area_square_meters,
	a.plot_cultivation_type_pure_or_mixed
FROM crops_dryseason_formatted as b
JOIN plots_ds_formatted as a
	ON b.plot_id = a.plot_id AND 
	b.household_id = a.household_id;
	