
-- Проект: Управление кинотеатром
-- Проверка данных и связей между таблицами

-- 1. Проверка фильмов и жанров
SELECT
    movies.movie_id,
    movies.title,
    genres.name AS genre,
    movies.duration,
    movies.age_rating
FROM movies
JOIN genres ON movies.genre_id = genres.genre_id
ORDER BY movies.movie_id;

-- 2. Проверка залов
SELECT
    halls.hall_id,
    halls.name AS hall_name,
    types.name AS hall_type,
    halls.rows_count,
    halls.seats_per_row
FROM halls
JOIN types ON halls.type_id = types.type_id
ORDER BY halls.hall_id;

-- 3. Проверка сеансов
SELECT
    sessions.session_id,
    movies.title AS movie,
    halls.name AS hall,
    sessions.start_time,
    sessions.end_time,
    sessions.base_price,
    sessions.status
FROM sessions
JOIN movies ON sessions.movie_id = movies.movie_id
JOIN halls ON sessions.hall_id = halls.hall_id
ORDER BY sessions.start_time;

-- 4. Проверка билетов
SELECT
    tickets.ticket_id,
    movies.title AS movie,
    halls.name AS hall,
    seats.row_number,
    seats.seat_number,
    viewers.full_name AS viewer,
    employees.full_name AS employee,
    tickets.price,
    tickets.status
FROM tickets
JOIN sessions ON tickets.session_id = sessions.session_id
JOIN movies ON sessions.movie_id = movies.movie_id
JOIN seats ON tickets.seat_id = seats.seat_id
JOIN halls ON seats.hall_id = halls.hall_id
LEFT JOIN viewers ON tickets.viewer_id = viewers.viewer_id
JOIN employees ON tickets.employee_id = employees.employee_id
ORDER BY tickets.ticket_id;

-- 5. Количество записей во всех таблицах
SELECT 'Жанры' AS table_name, COUNT(*) AS records FROM genres
UNION ALL
SELECT 'Типы', COUNT(*) FROM types
UNION ALL
SELECT 'Фильмы', COUNT(*) FROM movies
UNION ALL
SELECT 'Залы', COUNT(*) FROM halls
UNION ALL
SELECT 'Места', COUNT(*) FROM seats
UNION ALL
SELECT 'Зрители', COUNT(*) FROM viewers
UNION ALL
SELECT 'Сотрудники', COUNT(*) FROM employees
UNION ALL
SELECT 'Сеансы', COUNT(*) FROM sessions
UNION ALL
SELECT 'Билеты', COUNT(*) FROM tickets;
