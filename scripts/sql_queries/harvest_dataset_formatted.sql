DROP TABLE IF EXISTS harvest_dryseason_formatted;
CREATE TABLE harvest_dryseason_formatted AS
SELECT 
	household_id,
	zone,
	state,
	lga,
	sector,
	household_sampling_weight,
	crop_id,
	crop_name,
	CASE 
		WHEN LOWER(crop_sold_unprocessed) = 'yes'
			THEN 'unprocessed'
		WHEN LOWER(crop_sold_unprocessed) = 'no'
			THEN 'processed'
		ELSE NULL
	END as crop_sold_state,
	unprocessed_crop_sold_quantity_kg crop_sold_quantity_kg,
	unprocessed_crop_sold_condition crop_sold_condition,
	crop_processed_quantity_kg,
	processed_crop_condition,
	crop_consumed_quantity_kg,
	crop_consumed_condition,
	crop_gifted_quantity_kg,
	crop_gifted_condition,
	crop_given_as_payment_quantity_kg,
	crop_given_as_payment_condition,
	crop_used_as_animal_feed_quantity_kg,
	crop_used_as_animal_feed_condition,
	crop_used_as_seed_quantity_kg,
	crop_used_as_seed_condition,
	crop_used_for_other_purposes_quantity_kg,
	crop_used_for_other_purposes_condition,
	crop_postharvest_loss_reported,
	CASE 
		WHEN harvest_loss_quantity_kg < 0.0
			AND harvest_loss_percentage IS NOT NULL
			AND total_harvest_quantity_kg IS NOT NULL
			THEN 
				1.0 * harvest_loss_percentage * total_harvest_quantity_kg / 100.0
		WHEN harvest_loss_quantity_kg < 0.0
			AND harvest_loss_percentage IS NULL
			THEN NULL
		ELSE harvest_loss_quantity_kg
	END as harvest_loss_quantity_kg,
	CASE
		WHEN LOWER(crop_postharvest_loss_reported) = 'no'
			THEN 0.0
		ELSE harvest_loss_percentage
	END as harvest_loss_percentage,
	CASE
		WHEN LOWER(harvest_loss_reason_spillage) = 'yes'
			THEN 'spillage'
		WHEN LOWER(harvest_loss_reason_pilferage) = 'yes'
			THEN 'pilferage'
		WHEN LOWER(harvest_loss_reason_rodents_birds) = 'yes'
			THEN 'rodents_birds'
		WHEN LOWER(harvest_loss_reason_other_pests) = 'yes'
			THEN 'other_pests'
		WHEN LOWER(harvest_loss_reason_delayed_harvest) = 'yes'
			THEN 'delayed_harvest'
		WHEN LOWER(harvest_loss_reason_other) = 'yes'
			THEN 'other'
		ELSE  NULL
	END as harvest_loss_reason_if_any,
	CASE 
		WHEN storage_loss_quantity_kg < 0.0
			AND storage_loss_percentage IS NOT NULL
			AND total_harvest_quantity_kg IS NOT NULL
			THEN 	
				1.0 * storage_loss_percentage * total_harvest_quantity_kg / 100.0
		WHEN storage_loss_quantity_kg < 0.0
			AND storage_loss_percentage IS NULL
			THEN NULL
		ELSE storage_loss_quantity_kg
	END as storage_loss_quantity_kg,
	storage_loss_percentage,
	storage_loss_crop_condition,
	CASE
		WHEN LOWER(storage_loss_reason_spillage) = 'yes'
			THEN 'spillage'
		WHEN LOWER(storage_loss_reason_rodents_birds) = 'yes'
			THEN 'rodents_birds'
		WHEN LOWER(storage_loss_reason_other_pests) = 'yes'
			THEN 'other_pests'
		WHEN LOWER(storage_loss_reason_moulds) = 'yes'
			THEN 'moulds'
		WHEN LOWER(storage_loss_reason_climatic_conditions) = 'yes'
			THEN 'climatic_conditions'
		WHEN LOWER(storage_loss_reason_other) = 'yes'
			THEN 'other'
		WHEN LOWER(storage_loss_reason_climatic_conditions) = 'yes'
			THEN 'climatic_conditions'
		ELSE NULL
	END as storage_loss_reason_if_any,
	has_unprocessed_crop_in_storage,
	unprocessed_crop_stored_quantity_kg,
	stored_crop_condition,
	stored_crop_food_consumption_percentage,
	stored_crop_sale_percentage,
	stored_crop_seed_percentage,
	stored_crop_payment_in_kind_percentage,
	stored_crop_other_use_percentage,
	total_harvest_quantity_kg
FROM harvest_ds;

SELECT *
FROM harvest_dryseason_formatted
LIMIT 100;

