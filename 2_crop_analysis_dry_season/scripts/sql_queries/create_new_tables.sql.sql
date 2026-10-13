CREATE TABLE households_mini AS
SELECT 
	hhid as household_id, 
	state_id, 
	lga
FROM households;

CREATE TABLE crops_dryseason_mini AS 
SELECT 
	hhid as household_id, 
	s02_plotRoster_ds__id as plot_id,
	s03_cropRoster_ds__id as crop_id,
	s03_cropsType_ds as crop_type
FROM crops_dryseason;

CREATE TABLE harvests_dryseason_mini AS
SELECT 
	hhid as household_id,
	s01b_harvestedCrops_ds__id as harvest_crop_id,
	harvest_QTY as harvest_qty_kg
FROM harvest_dryseason;

CREATE TABLE seed_use_dryseason_mini AS 
SELECT 
	hhid as household_id,
	s04_cropRoster_ds__id as crop_id,
	s04_q04a_ds as seed_quantity_planted
FROM seed_use_dryseason;

CREATE TABLE input_use_dryseason_mini AS 
SELECT 
	hhid as household_id,
	s03c_inputType_ds__id as input_type_id,
	s03c_q01_ds as input_quantity_kg
FROM input_use_dryseason;
	
