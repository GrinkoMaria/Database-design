ALTER TABLE p12_equipment.devices
    ADD COLUMN asset_code text;
ALTER TABLE p12_equipment.devices
    ADD COLUMN location text;
ALTER TABLE p12_equipment.devices
    ALTER COLUMN location SET DEFAULT 'Склад';

SELECT * FROM p12_equipment.devices;