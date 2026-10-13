DROP TABLE IF EXISTS seed_source_research;

CREATE TABLE seed_source_research AS
SELECT 
	t1.hhid household_id,
	t1.zone_id geopolitical_zone_id,
	t1.state_id,
	t1.sector urban_rural_sector,
	t1.final_weight survey_sampling_weight,
	t2.s02_plotRoster_ds__id plot_id,
	t2.s02_q04_ds plot_tenure_modality,
	t3.s04_q03_ds__1 is_modern_variety_used,
	t3.s04_q03_ds__2 is_traditional_variety_used,
	t3.s04_q03a_ds__1 seed_source_self_produced,
	t3.s04_q03a_ds__2 seed_source_community_exchange,
	t3.s04_q03a_ds__3 seed_source_local_market,
	t3.s04_q03a_ds__4 seed_source_seed_company,
	t3.s04_q03a_ds__5 seed_source_donation,
	t3.s04_q04a_ds total_seed_qty_planted_kg
FROM households as t1
LEFT JOIN plots_dryseason as t2
	ON t1.hhid = t2.hhid
LEFT JOIN seed_use_dryseason as t3
	ON t1.hhid = t3.hhid;

	