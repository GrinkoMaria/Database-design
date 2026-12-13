ALTER TABLE p12_equipment.devices
    ALTER COLUMN asset_code SET NOT NULL,
    ALTER COLUMN location SET NOT NULL;

ALTER TABLE p12_equipment.devices
    ADD CONSTRAINT devices_asset_code_uk
    UNIQUE (asset_code);

SELECT * FROM p12_equipment.devices;