DROP TABLE IF EXISTS seed_use_dryseason_mini;
DROP TABLE IF EXISTS input_use_dryseason_mini;
DROP TABLE IF EXISTS crops_dryseason_mini;
DROP TABLE IF EXISTS harvests_dryseason_mini;
DROP TABLE IF EXISTS households_mini;
DROP TABLE IF EXISTS plots_dryseason_mini;

DROP TABLE IF EXISTS seed_use_dryseason;
DROP TABLE IF EXISTS input_use_dryseason;
DROP TABLE IF EXISTS crops_dryseason;
DROP TABLE IF EXISTS harvest_dryseason;
DROP TABLE IF EXISTS households;
DROP TABLE IF EXISTS plots_dryseason;

DROP TABLE IF EXISTS seed_use_ds;
DROP TABLE IF EXISTS crops_ds;
DROP TABLE IF EXISTS harvest_ds;
DROP TABLE IF EXISTS plot_and_input;
DROP TABLE IF EXISTS seed_harvest_analysis_ds;

DROP TABLE IF EXISTS seed_use_per_crop;
DROP TABLE IF EXISTS seed_source_research;
DROP TABLE IF EXISTS seed_use_harvest_dryseason_table;
DROP TABLE IF EXISTS seed_use_crops_table;
DROP TABLE IF EXISTS seed_harvest;

ALTER TABLE "10_plots_dryseason_col_renamed"
RENAME TO plots_dryseason;

ALTER TABLE "11_crops_dryseason_col_renamed"
RENAME TO crops_dryseason;

ALTER TABLE "12_harvest_dryseason_col_renamed"
RENAME TO harvest_dryseason;

ALTER TABLE "13_seed_use_dryseason_col_renamed"
RENAME TO seed_use_dryseason;

ALTER TABLE "14_input_use_dryseason_col_renamed"
RENAME TO input_use_dryseason;

ALTER TABLE "1_households_col_renamed"
RENAME TO households;
