
-- Проект: Управление кинотеатром
-- Заполнение таблиц тестовыми данными

-- 1. Жанры
INSERT INTO genres (name) VALUES
('Комедия'),
('Фантастика'),
('Драма');

-- 2. Типы залов и мест
INSERT INTO types (name, category, price_coefficient, rows_count, seats_per_row) VALUES
('Стандартный зал', 'Зал', 1.00, 2, 3),
('Обычное место', 'Место', 1.00, NULL, NULL),
('VIP-место', 'Место', 1.50, NULL, NULL);

-- 3. Фильмы
INSERT INTO movies
(title, genre_id, duration, age_rating, rental_start, rental_end)
VALUES
('Приключения в городе',
 (SELECT genre_id FROM genres WHERE name = 'Комедия'),
 120, '12+', '2026-12-01', '2027-01-15'),

('Космическое путешествие',
 (SELECT genre_id FROM genres WHERE name = 'Фантастика'),
 105, '12+', '2026-12-01', '2027-01-20'),

('Последний выбор',
 (SELECT genre_id FROM genres WHERE name = 'Драма'),
 95, '16+', '2026-12-01', '2027-01-10');

-- 4. Залы
INSERT INTO halls (name, type_id, rows_count, seats_per_row)
VALUES
('Зал №1',
 (SELECT type_id FROM types WHERE name = 'Стандартный зал'),
 2, 3),

('Зал №2',
 (SELECT type_id FROM types WHERE name = 'Стандартный зал'),
 2, 3);

-- 5. Места
INSERT INTO seats (hall_id, row_number, seat_number, type_id)
SELECT
    halls.hall_id,
    seat_data.row_number,
    seat_data.seat_number,
    types.type_id
FROM halls
CROSS JOIN (
    VALUES
    (1, 1, 'Обычное место'),
    (1, 2, 'Обычное место'),
    (1, 3, 'VIP-место'),
    (2, 1, 'Обычное место'),
    (2, 2, 'Обычное место'),
    (2, 3, 'VIP-место')
) AS seat_data(row_number, seat_number, type_name)
JOIN types ON types.name = seat_data.type_name
WHERE halls.name IN ('Зал №1', 'Зал №2');

-- 6. Зрители
INSERT INTO viewers (full_name, phone, email, birth_date)
VALUES
('Иван Петров', '+79990000001', 'ivan@example.com', '2000-05-12'),
('Анна Смирнова', '+79990000002', 'anna@example.com', '1998-08-20'),
('Олег Сидоров', '+79990000003', 'oleg@example.com', '2002-03-15');

-- 7. Сотрудники
INSERT INTO employees (personnel_number, full_name, position)
VALUES
('EMP001', 'Мария Иванова', 'Кассир'),
('EMP002', 'Алексей Волков', 'Администратор');

-- 8. Сеансы
INSERT INTO sessions
(movie_id, hall_id, start_time, end_time, base_price, status)
VALUES
(
 (SELECT movie_id FROM movies WHERE title = 'Приключения в городе'),
 (SELECT hall_id FROM halls WHERE name = 'Зал №1'),
 '2026-12-10 12:00', '2026-12-10 14:00', 400, 'Запланирован'
),
(
 (SELECT movie_id FROM movies WHERE title = 'Космическое путешествие'),
 (SELECT hall_id FROM halls WHERE name = 'Зал №1'),
 '2026-12-10 15:00', '2026-12-10 16:45', 500, 'Запланирован'
),
(
 (SELECT movie_id FROM movies WHERE title = 'Последний выбор'),
 (SELECT hall_id FROM halls WHERE name = 'Зал №2'),
 '2026-12-10 12:00', '2026-12-10 13:35', 350, 'Запланирован'
);

-- 9. Билеты

-- Билет на первый сеанс
INSERT INTO tickets
(session_id, seat_id, viewer_id, employee_id, price, status)
SELECT
    sessions.session_id,
    seats.seat_id,
    viewers.viewer_id,
    employees.employee_id,
    400,
    'Продан'
FROM sessions
JOIN seats
    ON seats.hall_id = sessions.hall_id
JOIN viewers ON viewers.phone = '+79990000001'
JOIN employees ON employees.personnel_number = 'EMP001'
WHERE sessions.start_time = '2026-12-10 12:00'
  AND sessions.hall_id = (
      SELECT hall_id FROM halls WHERE name = 'Зал №1'
  )
  AND seats.row_number = 1
  AND seats.seat_number = 1;

-- Билет на второй сеанс
INSERT INTO tickets
(session_id, seat_id, viewer_id, employee_id, price, status)
SELECT
    sessions.session_id,
    seats.seat_id,
    viewers.viewer_id,
    employees.employee_id,
    500,
    'Продан'
FROM sessions
JOIN seats
    ON seats.hall_id = sessions.hall_id
JOIN viewers ON viewers.phone = '+79990000002'
JOIN employees ON employees.personnel_number = 'EMP001'
WHERE sessions.start_time = '2026-12-10 15:00'
  AND sessions.hall_id = (
      SELECT hall_id FROM halls WHERE name = 'Зал №1'
  )
  AND seats.row_number = 1
  AND seats.seat_number = 2;

-- Билет на третий сеанс
INSERT INTO tickets
(session_id, seat_id, viewer_id, employee_id, price, status)
SELECT
    sessions.session_id,
    seats.seat_id,
    viewers.viewer_id,
    employees.employee_id,
    350,
    'Продан'
FROM sessions
JOIN seats
    ON seats.hall_id = sessions.hall_id
JOIN viewers ON viewers.phone = '+79990000003'
JOIN employees ON employees.personnel_number = 'EMP002'
WHERE sessions.start_time = '2026-12-10 12:00'
  AND sessions.hall_id = (
      SELECT hall_id FROM halls WHERE name = 'Зал №2'
  )
  AND seats.row_number = 1
  AND seats.seat_number = 1;
