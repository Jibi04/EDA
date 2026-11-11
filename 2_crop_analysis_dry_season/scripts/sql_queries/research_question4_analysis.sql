CREATE VIEW plot_vs_harvest as
SELECT 
	household_id,
	zone,
	state,
	lga,
	sector,
	plot_sampling_weight,
	crops_sampling_weight,
	crop_id,
	crop_name,
	crop_type,
	plot_id,
	plot_planted_percentage,
	plot_planted_percentage * total_harvest_quantity_kg / 100.0 as plot_area_planted_sq_meters,
	plot_area_square_meters,
	plot_has_irrigation_infrastructure,
	plot_main_irrigation_method,
	plot_main_irrigation_water_source,
	plot_cultivation_type_pure_or_mixed,
	plot_has_greenhouse_or_high_shelter,
	total_harvest_quantity_kg
FROM crop_plot_formatted
WHERE 
	total_harvest_quantity_kg IS NOT NULL
	AND plot_planted_percentage IS NOT NULL;
	
SELECT 
	min(plot_area_square_meters) min_val,
	max(plot_area_square_meters) max_val
FROM plot_vs_harvest;
	
-- PERCENTILES IN SQL
WITH percentiles as (
SELECT 
	household_id,
	state,
	crop_name,
	crop_type,
	plot_area_planted_sq_meters,
	printf('%.2f', percent_rank() OVER(
		ORDER BY plot_area_planted_sq_meters
		)) as percentile_land_used,
	printf('%.2f', percent_rank() OVER(
		ORDER BY total_harvest_quantity_kg
		)) as percentile_harvest_quantity
FROM plot_vs_harvest
)
SELECT *
FROM percentiles;
		