DROP TABLE IF EXISTS seed_harvest;

CREATE TABLE seed_harvest AS 
SELECT t1.household_id,
	t2.state_id,
	t2.lga,
	t1.crop_id,
	t1.crop_name,
	t3.s03_cropsType_ds as crop_type,
	t1.seed_quantity_planted_kg,
	t1.plot_id_m2,
	t1.harvest_qty_kg
FROM seed_harvest_analysis_ds as t1
INNER JOIN harvest_dryseason as t2
	ON t1.household_id = t2.hhid
LEFT JOIN crops_dryseason as t3
	ON t1.household_id = t3.hhid
	AND t1.crop_id = t3.s03_cropRoster_ds__id;

