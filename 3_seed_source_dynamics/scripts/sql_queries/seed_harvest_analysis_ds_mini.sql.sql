DROP TABLE seed_harvest_analysis_ds;

CREATE TABLE seed_harvest_analysis_ds AS
SELECT 
	t1.household_id,
	t1.state_id,
	t1.lga,
	t2.crop_id,
	t5.crop_name,
	t3.crop_type,
	t2.seed_quantity_planted as seed_quantity_planted_kg,
	t3.plot_id as plot_id_m2,
	t4.harvest_qty_kg
FROM households_mini as t1
INNER JOIN seed_use_dryseason_mini as t2
	ON t1.household_id = t2.household_id
LEFT JOIN crops_dryseason_mini as t3
	ON t1.household_id = t3.household_id
	AND t2.crop_id = t3.crop_id
INNER JOIN harvests_dryseason_mini as t4
	ON t1.household_id = t4.household_id
	AND t2.crop_id = t4.harvest_crop_id
LEFT JOIN crop_lookup as t5
	ON t2.crop_id = t5.crop_id;