
-- Проект: Управление кинотеатром
-- Основные запросы и отчеты

-- 1. Афиша и расписание сеансов
SELECT
    movies.title AS movie,
    genres.name AS genre,
    movies.age_rating,
    movies.duration,
    halls.name AS hall,
    sessions.start_time,
    sessions.end_time,
    sessions.base_price
FROM sessions
JOIN movies ON sessions.movie_id = movies.movie_id
JOIN genres ON movies.genre_id = genres.genre_id
JOIN halls ON sessions.hall_id = halls.hall_id
WHERE sessions.status = 'Запланирован'
ORDER BY sessions.start_time;

-- 2. Свободные места на первом сеансе
SELECT
    seats.row_number,
    seats.seat_number,
    types.name AS seat_type,
    sessions.base_price * types.price_coefficient AS ticket_price
FROM sessions
JOIN seats ON seats.hall_id = sessions.hall_id
JOIN types ON seats.type_id = types.type_id
WHERE sessions.session_id = 1
  AND NOT EXISTS (
      SELECT 1
      FROM tickets
      WHERE tickets.session_id = sessions.session_id
        AND tickets.hall_id = seats.hall_id
        AND tickets.row_number = seats.row_number
        AND tickets.seat_number = seats.seat_number
        AND tickets.status = 'Продан'
  )
ORDER BY seats.row_number, seats.seat_number;

-- 3. Отчет по выручке
SELECT
    DATE(sale_date) AS sale_day,
    COUNT(*) AS tickets_sold,
    SUM(price) AS total_revenue
FROM tickets
WHERE status IN ('Продан', 'Использован')
GROUP BY DATE(sale_date)
ORDER BY sale_day;

-- 4. Отчет по заполняемости сеансов
SELECT
    sessions.session_id,
    movies.title AS movie,
    halls.name AS hall,
    COUNT(seats.seat_number) AS total_seats,
    COUNT(tickets.ticket_id) FILTER (
        WHERE tickets.status IN ('Продан', 'Использован')
    ) AS occupied_seats,
    ROUND(
        100.0 * COUNT(tickets.ticket_id) FILTER (
            WHERE tickets.status IN ('Продан', 'Использован')
        ) / NULLIF(COUNT(seats.seat_number), 0),
        2
    ) AS occupancy_percent
FROM sessions
JOIN movies ON sessions.movie_id = movies.movie_id
JOIN halls ON sessions.hall_id = halls.hall_id
JOIN seats ON seats.hall_id = halls.hall_id
LEFT JOIN tickets
    ON tickets.session_id = sessions.session_id
    AND tickets.hall_id = seats.hall_id
    AND tickets.row_number = seats.row_number
    AND tickets.seat_number = seats.seat_number
GROUP BY
    sessions.session_id,
    movies.title,
    halls.name
ORDER BY sessions.session_id;
