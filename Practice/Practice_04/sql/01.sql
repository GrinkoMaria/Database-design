CREATE SCHEMA p12_equipment;
CREATE TABLE p12_equipment.devices (
    device_id integer PRIMARY KEY,
    title text NOT NULL,
    price_text text NOT NULL,
    status text NOT NULL,
    legacy_note text
);

INSERT INTO p12_equipment.devices VALUES
    (1, 'Монитор', '1250.50', 'active', 'A-1'),
    (2, 'Принтер', '800', 'repair', 'B-2'),
    (3, 'Сканер', 'уточнить', 'unknown', 'C-3'),
    (4, 'Кабель', '0', 'active', NULL);

SELECT * FROM p12_equipment.devices
ORDER BY device_id;

SELECT count(*) AS row_count
FROM p12_equipment.devices;