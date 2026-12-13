UPDATE p12_equipment.devices
SET price_text = '0'
WHERE price_text = 'уточнить';

ALTER TABLE p12_equipment.devices
    ALTER COLUMN price_text TYPE numeric(10,2)
    USING price_text::numeric(10,2);

SELECT * FROM p12_equipment.devices;