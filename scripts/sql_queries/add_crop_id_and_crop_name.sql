DROP TABLE IF EXISTS crops_ds;
CREATE TABLE crops_ds AS
SELECT 
	b.crop_name,
	a.*
FROM crops_dryseason as a
JOIN crop_lookup as b
	ON a.crop_id = b.crop_id;
	

-- ALTER TABLE harvest_dryseason
-- RENAME COLUMN harvested_crop_id TO crop_name;

DROP TABLE IF EXISTS harvest_ds;
CREATE TABLE harvest_ds AS 
SELECT 
	b.crop_id,
	a.*
FROM harvest_dryseason as a
JOIN crop_lookup as b
	ON LOWER(a.crop_name) = LOWER(b.crop_name);

-- ALTER TABLE seed_use_dryseason
-- RENAME COLUMN crop_id TO crop_name;

DROP TABLE IF EXISTS seed_use_ds;
CREATE TABLE seed_use_ds AS
SELECT 
	b.crop_id,
	a.*
FROM seed_use_dryseason as a
JOIN crop_lookup as b
	ON LOWER(a.crop_name) = LOWER(b.crop_name);