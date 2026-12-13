UPDATE p12_equipment.devices
SET asset_code = 'EQ-' || device_id::text
WHERE asset_code IS NULL;

UPDATE p12_equipment.devices
SET location = 'Склад'
WHERE location IS NULL;

SELECT * FROM p12_equipment.devices;