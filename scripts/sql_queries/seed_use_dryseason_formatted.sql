CREATE TABLE seed_use_dryseason_formatted as
SELECT
	household_id,
	zone,
	state,
	lga,
	sector,
	household_sampling_weight,
	crop_name,
	modern_varieties_seed_use,
	traditional_varieties_seed_use,
	CASE
		WHEN LOWER(seed_source_community_exchange) = 'yes'
			THEN 'community_exchange'
		WHEN LOWER(seed_source_produced_on_holding) = 'yes'
			THEN 'produced_on_holding'
		WHEN LOWER(seed_source_local_market_purchase) = 'yes'
			THEN 'local_market_purchase'
		WHEN LOWER(seed_source_seed_company_purchase) = 'yes'
			THEN 'seed_company_purchase'
		WHEN LOWER(seed_source_donation) = 'yes'
			THEN 'donation'
		ELSE NULL
	END as seed_source,
	total_quantity_of_seeds_or_seedlings_planted,
	total_number_of_seedlings_planted,
	CASE 
		WHEN total_quantity_of_seeds_or_seedlings_planted IS NOT NULL
			AND seed_quantity_unit IS NOT NULL
			THEN 'quantity_based'
		WHEN total_number_of_seedlings_planted IS NOT NULL
			THEN 'count_based'
		ELSE 'missing_measurement'
	END as measurement_type,
	seed_quantity_unit
FROM seed_use_dryseason;

SELECT *
FROM seed_use_dryseason_formatted;

CREATE VIEW seed_use_kg_based_harvest as
SELECT 
	t1.household_id,
	t1.zone,
	t1.state,
	t1.lga,
	t1.sector,
	t1.household_sampling_weight,
	t1.crop_id,
	t2.crop_name,
	t2.seed_source,
	CASE 
		WHEN t2.seed_quantity_unit = 'KILOGRAMS (KG)'
			THEN t2.total_quantity_of_seeds_or_seedlings_planted
		WHEN t2.seed_quantity_unit = 'GRAMS (GR)'
			THEN t2.total_quantity_of_seeds_or_seedlings_planted * 1.0 / 1000
		ELSE 0.0
	END as computed_total_quantity_of_seeds_planted_kg,
	t2.measurement_type,
	t1.crop_sold_state,
	t1.crop_sold_quantity_kg crop_sold_quantity_unprocessed_kg,
	t1.crop_sold_condition crop_sold_condition_unprocessed,
	t1.crop_processed_quantity_kg,
	t1.processed_crop_condition,
	t1.crop_consumed_quantity_kg,
	t1.crop_consumed_condition,
	t1.crop_gifted_quantity_kg,
	t1.crop_gifted_condition,
	t1.crop_given_as_payment_quantity_kg,
	t1.crop_given_as_payment_condition,
	t1.crop_used_as_animal_feed_quantity_kg,
	t1.crop_used_as_animal_feed_condition,
	t1.crop_used_as_seed_quantity_kg,
	t1.crop_used_as_seed_condition,
	t1.crop_used_for_other_purposes_quantity_kg,
	t1.crop_used_for_other_purposes_condition,
	t1.crop_postharvest_loss_reported,
	t1.harvest_loss_percentage,
	t1.harvest_loss_reason_if_any,
	t1.storage_loss_quantity_kg,
	t1.storage_loss_percentage,
	t1.storage_loss_crop_condition,
	t1.storage_loss_reason_if_any,
	t1.has_unprocessed_crop_in_storage,
	t1.unprocessed_crop_stored_quantity_kg,
	t1.stored_crop_condition,
	t1.stored_crop_food_consumption_percentage,
	t1.stored_crop_sale_percentage,
	t1.stored_crop_seed_percentage,
	t1.stored_crop_payment_in_kind_percentage,
	t1.stored_crop_other_use_percentage,
	t1.total_harvest_quantity_kg
FROM seed_use_dryseason_formatted as t2
JOIN harvest_dryseason_formatted as t1
	ON t2.crop_name = t1.crop_name
	AND t2.household_id = t1.household_id
WHERE 
	t1.total_harvest_quantity_kg > 0.0 AND
	LOWER(t2.measurement_type) = 'quantity_based' AND
	t2.seed_quantity_unit = 'KILOGRAMS (KG)' OR
	t2.seed_quantity_unit = 'GRAMS (GR)';

SELECT 
	*
FROM seed_use_kg_based_harvest;

DROP VIEW IF EXISTS seed_use_mudu_based_harvest;
CREATE VIEW seed_use_mudu_based_harvest as
SELECT 
	t1.household_id,
	t1.zone,
	t1.state,
	t1.lga,
	t1.sector,
	t1.household_sampling_weight,
	t1.crop_id,
	t2.crop_name,
	t2.seed_source,
	t2.total_quantity_of_seeds_or_seedlings_planted quantity_of_seeds_planted_mudu,
	t1.crop_sold_state,
	t1.crop_sold_quantity_kg crop_sold_quantity_unprocessed_kg,
	t1.crop_sold_condition crop_sold_condition_unprocessed,
	t1.crop_processed_quantity_kg,
	t1.processed_crop_condition,
	t1.crop_consumed_quantity_kg,
	t1.crop_consumed_condition,
	t1.crop_gifted_quantity_kg,
	t1.crop_gifted_condition,
	t1.crop_given_as_payment_quantity_kg,
	t1.crop_given_as_payment_condition,
	t1.crop_used_as_animal_feed_quantity_kg,
	t1.crop_used_as_animal_feed_condition,
	t1.crop_used_as_seed_quantity_kg,
	t1.crop_used_as_seed_condition,
	t1.crop_used_for_other_purposes_quantity_kg,
	t1.crop_used_for_other_purposes_condition,
	t1.crop_postharvest_loss_reported,
	t1.harvest_loss_percentage,
	t1.harvest_loss_reason_if_any,
	t1.storage_loss_quantity_kg,
	t1.storage_loss_percentage,
	t1.storage_loss_crop_condition,
	t1.storage_loss_reason_if_any,
	t1.has_unprocessed_crop_in_storage,
	t1.unprocessed_crop_stored_quantity_kg,
	t1.stored_crop_condition,
	t1.stored_crop_food_consumption_percentage,
	t1.stored_crop_sale_percentage,
	t1.stored_crop_seed_percentage,
	t1.stored_crop_payment_in_kind_percentage,
	t1.stored_crop_other_use_percentage,
	t1.total_harvest_quantity_kg
FROM seed_use_dryseason_formatted as t2
JOIN harvest_dryseason_formatted as t1
	ON t2.crop_name = t1.crop_name
	AND t2.household_id = t1.household_id
WHERE 
	t1.total_harvest_quantity_kg > 0.0 AND
	LOWER(t2.measurement_type) = 'quantity_based' AND
	t2.seed_quantity_unit = 'MUDU';

SELECT 
	COUNT(*) total_rows
FROM seed_use_mudu_based_harvest;

SELECT 
	COUNT(*) joined_rows,
	COUNT(DISTINCT household_id || '-' || crop_name) as unique_household_crop_pairs
FROM seed_use_kg_based_harvest;

/*
	SEED USE COUNT BASED IS NOT USED BECAUSE THE ROWS WHERE THE MEASUREMENT TYPE IS COUNT BASED THOSE FAMILIES DO NOT CORRELATE 
	WITH ANY FAMILY IN THE SEEDUSE DATASET SO IT IS IGNORED.
*/ 
DROP VIEW IF EXISTS seed_use_count_based_harvest;
CREATE VIEW seed_use_count_based_harvest as
SELECT 
	t1.household_id,
	t1.zone,
	t1.state,
	t1.lga,
	t1.sector,
	t1.household_sampling_weight,
	t1.crop_id,
	t2.crop_name,
	t2.seed_source,
	t2.measurement_type,
	t2.total_number_of_seedlings_planted as seedling_count,
	t1.crop_sold_state,
	t1.crop_sold_quantity_kg crop_sold_quantity_unprocessed_kg,
	t1.crop_sold_condition crop_sold_condition_unprocessed,
	t1.crop_processed_quantity_kg,
	t1.processed_crop_condition,
	t1.crop_consumed_quantity_kg,
	t1.crop_consumed_condition,
	t1.crop_gifted_quantity_kg,
	t1.crop_gifted_condition,
	t1.crop_given_as_payment_quantity_kg,
	t1.crop_given_as_payment_condition,
	t1.crop_used_as_animal_feed_quantity_kg,
	t1.crop_used_as_animal_feed_condition,
	t1.crop_used_as_seed_quantity_kg,
	t1.crop_used_as_seed_condition,
	t1.crop_used_for_other_purposes_quantity_kg,
	t1.crop_used_for_other_purposes_condition,
	t1.crop_postharvest_loss_reported,
	t1.harvest_loss_percentage,
	t1.harvest_loss_reason_if_any,
	t1.postharvest_loss_quantity_kg,
	t1.postharvest_loss_crop_condition,
	t1.postharvest_loss_reason_if_any,
	t1.storage_loss_quantity_kg,
	t1.storage_loss_percentage,
	t1.storage_loss_crop_condition,
	t1.storage_loss_reason_if_any,
	t1.has_unprocessed_crop_in_storage,
	t1.unprocessed_crop_stored_quantity_kg,
	t1.stored_crop_condition,
	t1.stored_crop_food_consumption_percentage,
	t1.stored_crop_sale_percentage,
	t1.stored_crop_seed_percentage,
	t1.stored_crop_payment_in_kind_percentage,
	t1.stored_crop_other_use_percentage,
	t1.total_harvest_quantity_kg
FROM seed_use_dryseason_formatted as t2
LEFT JOIN harvest_dryseason_formatted as t1
	ON t2.crop_name = t1.crop_name
	AND t2.household_id = t1.household_id
WHERE t1.household_id IS NOT NULL
AND LOWER(t2.measurement_type) = 'count_based';

SELECT 
	COUNT(*) total_rows
FROM seed_use_harvest_dryseason_formatted;

SELECT 
	COUNT(*) total_rows
FROM harvest_dryseason_formatted;

SELECT
    t2.crop_name,
    t2.seed_quantity_unit,
    COUNT(*) AS observations
FROM seed_use_dryseason_formatted AS t2
JOIN harvest_dryseason_formatted AS t1
    ON t1.household_id = t2.household_id
   AND t1.crop_name = t2.crop_name
WHERE t1.total_harvest_quantity_kg > 0
  AND LOWER(t2.measurement_type) = 'quantity_based'
  AND t2.total_quantity_of_seeds_or_seedlings_planted
      IS NOT NULL
GROUP BY
    t2.crop_name,
    t2.seed_quantity_unit
ORDER BY observations DESC;