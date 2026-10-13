CREATE TABLE crop_lookup (
	crop_id PRIMARY KEY,
	crop_name VARCHAR(100)
);

INSERT INTO crop_lookup (crop_id, crop_name) VALUES
	(1070, 'Guinea Corn / Sorghum'),
	(1080, 'Maize'),
	(1100, 'Millet / Maiwa'),
	(1110, 'Rice'),
	(2010, 'Acha'),
	(2160, 'Wheat'),
	(2210, 'Sorghum'),

	-- Roots & Tubers
	(1020, 'Cassava'),
	(1040, 'Cocoyam'),
	(1120, 'Yam'),
	(2180, 'Irish Potato'),
	(2181, 'Sweet Potato'),

	-- Legumes & Pulses
	(1010, 'Beans / Cowpea'),
	(1060, 'Groundnut / Peanuts'),
	(2040, 'Beniseed / Sesame'),
	(2060, 'Bambara Nuts'),
	(2200, 'Soyabeans'),
	(2220, 'Soya Beans'),
	(2080, 'Cowpea'),

	-- Vegetables & Spices
	(2090, 'Garlic'),
	(2100, 'Ginger'),
	(2120, 'Okro'),
	(2130, 'Onion'),
	(2140, 'Pepper'),
	(2150, 'Tomato'),
	(2250, 'Leafy Vegetables'),
	(2260, 'Tomato (Local/Exotic)'),
	(2190, 'Pumpkin'),
	(2230, 'Sugar Cane'),

	-- Tree & Cash Crops
	(3010, 'Rubber'),
	(3020, 'Cashew'),
	(3030, 'Coffee'),
	(3040, 'Cocoa'),
	(3050, 'Coconut'),
	(3120, 'Kola Nut'),
	(3160, 'Mango'),
	(3170, 'Orange'),
	(3180, 'Oil Palm Tree'),
	(3190, 'Plantain'),
	(3200, 'Banana'),
	(3210, 'Pawpaw'),
	(3220, 'Pineapple'),
	(3230, 'Guava'),
	(3100, 'Lemon'),
	(3110, 'Lime');