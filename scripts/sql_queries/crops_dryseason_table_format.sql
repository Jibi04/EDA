CREATE TABLE crops_dryseason_formatted AS
SELECT
    -- =====================================================
    -- 1. PROFILE: HOUSEHOLD, LOCATION AND CROP
    -- =====================================================
    a.household_id,
    a.zone,
    a.state,
    a.lga,
    a.sector,
    a.sampling_weight,
    a.plot_id,
    a.crop_id,
    b.crop_name,
    a.crop_type,
    a.is_main_crop,
    a.crop_plant_count,
    a.plot_planted_percentage,

    -- =====================================================
    -- 3. PLOT CONDITIONS AND INFRASTRUCTURE
    -- =====================================================
    a.is_greenhouse_or_high_shelter,
    a.is_irrigated,
    a.is_plantation_cultivation,
    a.plot_has_irrigation_infrastructure,
    a.plot_has_greenhouse_or_high_shelter,
    a.holding_has_greenhouse_or_high_shelter,

    -- =====================================================
    -- 4. FERTILIZER USE
    -- =====================================================
    CASE
        WHEN LOWER(a.organic_fertilizer_solid_manure) = 'yes'
            THEN 'solid_manure'
        WHEN LOWER(a.organic_fertilizer_liquid_manure) = 'yes'
            THEN 'liquid_manure'
        WHEN LOWER(a.organic_fertilizer_vegetable_material_compost) = 'yes'
            THEN 'vegetable_material_compost'
        WHEN LOWER(a.organic_fertilizer_stabilized_sewage_sludge) = 'yes'
            THEN 'stabilized_sewage_sludge'
        WHEN LOWER(a.organic_fertilizer_biostimulant) = 'yes'
            THEN 'biostimulant'
        WHEN LOWER(a.organic_fertilizer_other) = 'yes'
            THEN 'other'
        WHEN LOWER(a.organic_fertilizer_none) = 'yes'
            THEN 'none'
        ELSE NULL
    END AS organic_fertilizer_type,

    CASE
        WHEN LOWER(a.inorganic_fertilizer_urea) = 'yes'
            THEN 'urea'
        WHEN LOWER(a.inorganic_fertilizer_other_nitrogenous) = 'yes'
            THEN 'nitrogenous'
        WHEN LOWER(a.inorganic_fertilizer_other_phosphatic) = 'yes'
            THEN 'phosphatic'
        WHEN LOWER(a.inorganic_fertilizer_potassium_chloride) = 'yes'
            THEN 'pottasium_chloride'
        WHEN LOWER(a.inorganic_fertilizer_other_potassic) = 'yes'
            THEN 'potassic'
        WHEN LOWER(a.inorganic_fertilizer_npk) = 'yes'
            THEN 'npk'
        WHEN LOWER(a.inorganic_fertilizer_dap) = 'yes'
            THEN 'dap'
        WHEN LOWER(a.inorganic_fertilizer_other) = 'yes'
            THEN 'other'
        WHEN LOWER(a.inorganic_fertilizer_none) = 'yes'
            THEN 'none'
        ELSE NULL
    END AS inorganic_fertilizer,

    -- =====================================================
    -- 5. PESTICIDE USE
    -- =====================================================
    a.pesticide_insecticide,
    a.pesticide_fungicide,
    a.pesticide_rodenticide,

    CASE
        WHEN LOWER(a.pesticide_solid_herbicide) = 'yes'
            THEN 'solid_herbicide'
        WHEN LOWER(a.pesticide_liquid_herbicide) = 'yes'
            THEN 'liquid_herbicide'
        WHEN LOWER(a.pesticide_other) = 'yes'
            THEN 'other'
        WHEN LOWER(a.pesticide_none) = 'yes'
            THEN 'none'
        ELSE NULL
    END AS pesticide_type,

    -- =====================================================
    -- 6. HARVEST STATUS AND NO-HARVEST REASON
    -- =====================================================
    a.was_crop_harvested,

    CASE
        WHEN LOWER(a.no_harvest_reason_drought) = 'yes'
            THEN 'drought'
        WHEN LOWER(a.no_harvest_reason_flood) = 'yes'
            THEN 'flood'
        WHEN LOWER(a.no_harvest_reason_early_rain) = 'yes'
            THEN 'early_rain'
        WHEN LOWER(a.no_harvest_reason_late_rain) = 'yes'
            THEN 'late_rain'
        WHEN LOWER(a.no_harvest_reason_irregular_rainfall) = 'yes'
            THEN 'irregular_rainfall'
        WHEN LOWER(a.no_harvest_reason_hail) = 'yes'
            THEN 'hail'
        WHEN LOWER(a.no_harvest_reason_frost) = 'yes'
            THEN 'frost'
        WHEN LOWER(a.no_harvest_reason_strong_wind) = 'yes'
            THEN 'strong_wind'
        WHEN LOWER(a.no_harvest_reason_pest_disease) = 'yes'
            THEN 'pest_disease'
        WHEN LOWER(a.no_harvest_reason_fire) = 'yes'
            THEN 'fire'
        WHEN LOWER(a.no_harvest_reason_land_ownership_dispute) = 'yes'
            THEN 'land_ownership_dispute'
        WHEN LOWER(a.no_harvest_reason_crop_theft) = 'yes'
            THEN 'crop_theft'
        WHEN LOWER(a.no_harvest_reason_farmer_illness) = 'yes'
            THEN 'farmer_illness'
        WHEN LOWER(a.no_harvest_reason_labor_shortage) = 'yes'
            THEN 'labor_shortage'
        WHEN LOWER(a.no_harvest_reason_not_harvest_season) = 'yes'
            THEN 'not_harvest_season'
        WHEN LOWER(a.no_harvest_reason_deferred_harvest) = 'yes'
            THEN 'deffered_harvest'
        WHEN LOWER(a.no_harvest_reason_other) = 'yes'
            THEN 'other'
        ELSE NULL
    END AS no_harvest_reason_initial,

    -- =====================================================
    -- 7. REDUCED HARVEST AREA REASONS
    -- =====================================================
    CASE
        WHEN LOWER(a.reduced_harvest_area_reason_drought) = 'yes'
            THEN 'drought'
        WHEN LOWER(a.reduced_harvest_area_reason_flood) = 'yes'
            THEN 'flood'
        WHEN LOWER(a.reduced_harvest_area_reason_early_rain) = 'yes'
            THEN 'early_rain'
        WHEN LOWER(a.reduced_harvest_area_reason_late_rain) = 'yes'
            THEN 'late_rain'
        WHEN LOWER(a.reduced_harvest_area_reason_irregular_rainfall) = 'yes'
            THEN 'irregular_rainfall'
        WHEN LOWER(a.reduced_harvest_area_reason_hail) = 'yes'
            THEN 'hail'
        WHEN LOWER(a.reduced_harvest_area_reason_frost) = 'yes'
            THEN 'frost'
        WHEN LOWER(a.reduced_harvest_area_reason_strong_wind) = 'yes'
            THEN 'strong_wind'
        WHEN LOWER(a.reduced_harvest_area_reason_pest_disease) = 'yes'
            THEN 'pest_disease'
        WHEN LOWER(a.reduced_harvest_area_reason_fire) = 'yes'
            THEN 'fire'
        WHEN LOWER(a.reduced_harvest_area_reason_land_ownership_dispute) = 'yes'
            THEN 'land_ownership_dispute'
        WHEN LOWER(a.reduced_harvest_area_reason_crop_theft) = 'yes'
            THEN 'crop_theft'
        WHEN LOWER(a.reduced_harvest_area_reason_farmer_illness) = 'yes'
            THEN 'farmer_illness'
        WHEN LOWER(a.reduced_harvest_area_reason_labor_shortage) = 'yes'
            THEN 'labor_shortage'
        WHEN LOWER(a.reduced_harvest_area_reason_not_harvest_season) = 'yes'
            THEN 'not_harvest_season'
        WHEN LOWER(a.reduced_harvest_area_reason_deferred_harvest) = 'yes'
            THEN 'deferred_harvest'
        WHEN LOWER(a.reduced_harvest_area_reason_other) = 'yes'
            THEN 'other'
        ELSE NULL
    END AS reduced_harvest_area_reason,

    a.harvested_area_percentage,
    a.expected_harvest_area_percentage,
    a.harvest_damage_or_loss_reported,

    -- =====================================================
    -- 8. UNHARVESTED AREA: REASONS
    -- =====================================================
    CASE
        WHEN LOWER(a.unharvested_area_reason_drought) = 'yes'
            THEN 'drought'
        WHEN LOWER(a.unharvested_area_reason_flood) = 'yes'
            THEN 'flood'
        WHEN LOWER(a.unharvested_area_reason_early_rain) = 'yes'
            THEN 'early_rain'
        WHEN LOWER(a.unharvested_area_reason_late_rain) = 'yes'
            THEN 'late_rain'
        WHEN LOWER(a.unharvested_area_reason_irregular_rainfall) = 'yes'
            THEN 'irregular_rainfall'
        WHEN LOWER(a.unharvested_area_reason_hail) = 'yes'
            THEN 'hail'
        WHEN LOWER(a.unharvested_area_reason_frost) = 'yes'
            THEN 'frost'
        WHEN LOWER(a.unharvested_area_reason_strong_wind) = 'yes'
            THEN 'strong_wind'
        WHEN LOWER(a.unharvested_area_reason_pest_disease) = 'yes'
            THEN 'pest_disease'
        WHEN LOWER(a.unharvested_area_reason_fire) = 'yes'
            THEN 'fire'
        WHEN LOWER(a.unharvested_area_reason_land_ownership_dispute) = 'yes'
            THEN 'land_ownership_dispute'
        WHEN LOWER(a.unharvested_area_reason_crop_theft) = 'yes'
            THEN 'crop_theft'
        WHEN LOWER(a.unharvested_area_reason_farmer_illness) = 'yes'
            THEN 'farmer_illness'
        WHEN LOWER(a.unharvested_area_reason_labor_shortage) = 'yes'
            THEN 'labor_shortage'
        WHEN LOWER(a.unharvested_area_reason_not_harvest_season) = 'yes'
            THEN 'not_harvest_season'
        WHEN LOWER(a.unharvested_area_reason_deferred_harvest) = 'yes'
            THEN 'deferred_harvest'
        WHEN LOWER(a.unharvested_area_reason_animal_damage) = 'yes'
            THEN 'animal_damage'
        WHEN LOWER(a.unharvested_area_reason_other) = 'yes'
            THEN 'other'
        ELSE NULL
    END AS unharvested_area_reason_initial,

    a.unharvested_area_shock_percentage,

    -- =====================================================
    -- 9. PLANTING MONTH
    -- =====================================================
    a.planting_cycles_count,

    CASE
        WHEN LOWER(a.planting_month_october_2021) = 'yes'
            THEN 'october_2021'
        WHEN LOWER(a.planting_month_november_2021) = 'yes'
            THEN 'november_2021'
        WHEN LOWER(a.planting_month_december_2021) = 'yes'
            THEN 'december_2021'
        WHEN LOWER(a.planting_month_january_2022) = 'yes'
            THEN 'january_2022'
        WHEN LOWER(a.planting_month_february_2022) = 'yes'
            THEN 'february_2022'
        ELSE NULL
    END AS planting_month,
	
	CASE
        WHEN LOWER(a.planting_month_october_2021) = 'yes'
            THEN '2021'
        WHEN LOWER(a.planting_month_november_2021) = 'yes'
            THEN '2021'
        WHEN LOWER(a.planting_month_december_2021) = 'yes'
            THEN '2021'
        WHEN LOWER(a.planting_month_january_2022) = 'yes'
            THEN '2022'
        WHEN LOWER(a.planting_month_february_2022) = 'yes'
            THEN '2022'
        ELSE NULL
    END AS planting_year,

    -- =====================================================
    -- 10. HARVEST MONTH
    -- =====================================================
    CASE
        WHEN LOWER(a.harvest_month_november_2021) = 'yes'
            THEN 'november_2021'
        WHEN LOWER(a.harvest_month_december_2021) = 'yes'
            THEN 'december_2021'
        WHEN LOWER(a.harvest_month_january_2022) = 'yes'
            THEN 'january_2022'
        WHEN LOWER(a.harvest_month_february_2022) = 'yes'
            THEN 'february_2022'
        WHEN LOWER(a.harvest_month_march_2022) = 'yes'
            THEN 'march_2022'
        ELSE NULL
    END AS harvest_month,

    -- =====================================================
    -- 11. BED-LEVEL HARVEST DETAILS
    -- =====================================================
    a.is_plot_divided_into_beds,
    a.crop_bed_count,
    a.average_bed_size_sqm,
    a.average_bed_harvest_quantity_kg_state_1,
    a.average_bed_crop_condition_state_1,
    a.average_bed_harvest_quantity_kg_state_2,
    a.average_bed_crop_condition_state_2,

    -- =====================================================
    -- 12. TOTAL HARVEST QUANTITIES AND CONDITIONS
    -- =====================================================
    a.total_harvest_quantity_kg_state_1,
    a.total_harvest_crop_condition_state_1,
    a.total_harvest_quantity_kg_state_2,
    a.total_harvest_crop_condition_state_2,
    a.total_harvest_quantity_kg,

    a.unharvested_area_due_to_damage

FROM crops_ds AS a
LEFT JOIN crop_lookup as b
	ON a.crop_id = b.crop_id;

SELECT *
FROM crops_dryseason_formatted
LIMIT 100;