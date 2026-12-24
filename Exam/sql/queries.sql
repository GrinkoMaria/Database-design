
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


----------------------------------------------------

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
        AND tickets.seat_id = seats.seat_id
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
    AND tickets.seat_id = seats.seat_id
GROUP BY
    sessions.session_id,
    movies.title,
    halls.name
ORDER BY sessions.session_id;

------------------------------------------------------


-- Проект: Управление кинотеатром
-- Проверка бизнес-правил базы данных

-- Восстанавливаем первоначальное расписание первого сеанса
UPDATE sessions
SET
    start_time = '2026-12-10 12:00',
    end_time = '2026-12-10 14:00',
    status = 'Запланирован'
WHERE movie_id = (
    SELECT movie_id
    FROM movies
    WHERE title = 'Приключения в городе'
)
AND hall_id = (
    SELECT hall_id
    FROM halls
    WHERE name = 'Зал №1'
);


-- ТЕСТ 1. Запрет пересечения сеансов

DO $$
DECLARE
    test_session sessions%ROWTYPE;
    test_passed BOOLEAN := FALSE;
BEGIN
    SELECT * INTO test_session
    FROM sessions
    ORDER BY session_id
    LIMIT 1;

    BEGIN
        INSERT INTO sessions
        (movie_id, hall_id, start_time, end_time, base_price, status)
        VALUES (
            test_session.movie_id,
            test_session.hall_id,
            test_session.start_time,
            test_session.end_time,
            400,
            'Запланирован'
        );
    EXCEPTION WHEN OTHERS THEN
        IF SQLERRM = 'В этом зале уже есть сеанс на указанное время' THEN
            test_passed := TRUE;
        ELSE
            RAISE;
        END IF;
    END;

    IF test_passed THEN
        RAISE NOTICE 'ТЕСТ 1 ПРОЙДЕН: пересечение сеансов запрещено';
    ELSE
        RAISE EXCEPTION 'ТЕСТ 1 НЕ ПРОЙДЕН';
    END IF;
END;
$$;


-- ТЕСТ 2. Запрет продажи билета на отмененный сеанс

DO $$
DECLARE
    test_ticket tickets%ROWTYPE;
    test_passed BOOLEAN := FALSE;
BEGIN
    SELECT * INTO test_ticket
    FROM tickets
    WHERE status = 'Продан'
    ORDER BY ticket_id
    LIMIT 1;

    BEGIN
        UPDATE sessions
        SET status = 'Отменен'
        WHERE session_id = test_ticket.session_id;

        INSERT INTO tickets
        (session_id, seat_id, viewer_id, employee_id, price, status)
        VALUES (
            test_ticket.session_id,
            test_ticket.seat_id,
            test_ticket.viewer_id,
            test_ticket.employee_id,
            test_ticket.price,
            'Продан'
        );

    EXCEPTION WHEN OTHERS THEN
        IF SQLERRM = 'Нельзя продать билет на отменённый сеанс' THEN
            test_passed := TRUE;
        ELSE
            RAISE;
        END IF;
    END;

    IF test_passed THEN
        RAISE NOTICE 'ТЕСТ 2 ПРОЙДЕН: продажа на отмененный сеанс запрещена';
    ELSE
        RAISE EXCEPTION 'ТЕСТ 2 НЕ ПРОЙДЕН';
    END IF;
END;
$$;


-- ТЕСТ 3. Запрет возврата позднее установленного срока

DO $$
DECLARE
    test_ticket tickets%ROWTYPE;
    test_passed BOOLEAN := FALSE;
BEGIN
    SELECT * INTO test_ticket
    FROM tickets
    WHERE status = 'Продан'
    ORDER BY ticket_id
    LIMIT 1;

    BEGIN
        UPDATE sessions
        SET
            start_time = CURRENT_TIMESTAMP + INTERVAL '20 minutes',
            end_time = CURRENT_TIMESTAMP + INTERVAL '2 hours 20 minutes'
        WHERE session_id = test_ticket.session_id;

        UPDATE tickets
        SET status = 'Возвращен'
        WHERE ticket_id = test_ticket.ticket_id;

    EXCEPTION WHEN OTHERS THEN
        IF SQLERRM =
        'Возврат билета возможен не позднее чем за 30 минут до сеанса'
        THEN
            test_passed := TRUE;
        ELSE
            RAISE;
        END IF;
    END;

    IF test_passed THEN
        RAISE NOTICE 'ТЕСТ 3 ПРОЙДЕН: поздний возврат запрещен';
    ELSE
        RAISE EXCEPTION 'ТЕСТ 3 НЕ ПРОЙДЕН';
    END IF;
END;
$$;


-- ТЕСТ 4. Запрет повторной продажи одного места

DO $$
DECLARE
    test_ticket tickets%ROWTYPE;
    test_passed BOOLEAN := FALSE;
BEGIN
    SELECT * INTO test_ticket
    FROM tickets
    WHERE status = 'Продан'
    ORDER BY ticket_id
    LIMIT 1;

    BEGIN
        INSERT INTO tickets
        (session_id, seat_id, viewer_id, employee_id, price, status)
        VALUES (
            test_ticket.session_id,
            test_ticket.seat_id,
            test_ticket.viewer_id,
            test_ticket.employee_id,
            test_ticket.price,
            'Продан'
        );

    EXCEPTION WHEN unique_violation THEN
        test_passed := TRUE;
    END;

    IF test_passed THEN
        RAISE NOTICE 'ТЕСТ 4 ПРОЙДЕН: повторная продажа запрещена';
    ELSE
        RAISE EXCEPTION 'ТЕСТ 4 НЕ ПРОЙДЕН';
    END IF;
END;
$$;


-- ТЕСТ 5. Запрет отрицательной цены билета

DO $$
DECLARE
    test_ticket tickets%ROWTYPE;
    free_seat RECORD;
    test_passed BOOLEAN := FALSE;
BEGIN
    SELECT * INTO test_ticket
    FROM tickets
    WHERE status = 'Продан'
    ORDER BY ticket_id
    LIMIT 1;

    SELECT seats.seat_id
    INTO free_seat
    FROM seats
    WHERE seats.hall_id = (
        SELECT sessions.hall_id
        FROM sessions
        WHERE sessions.session_id = test_ticket.session_id
    )
      AND NOT EXISTS (
          SELECT 1
          FROM tickets
          WHERE tickets.session_id = test_ticket.session_id
            AND tickets.seat_id = seats.seat_id
            AND tickets.status = 'Продан'
      )
    LIMIT 1;

    BEGIN
        INSERT INTO tickets
        (session_id, seat_id, viewer_id, employee_id, price, status)
        VALUES (
            test_ticket.session_id,
            free_seat.seat_id,
            test_ticket.viewer_id,
            test_ticket.employee_id,
            -100,
            'Продан'
        );

    EXCEPTION WHEN check_violation THEN
        test_passed := TRUE;
    END;

    IF test_passed THEN
        RAISE NOTICE 'ТЕСТ 5 ПРОЙДЕН: отрицательная цена запрещена';
    ELSE
        RAISE EXCEPTION 'ТЕСТ 5 НЕ ПРОЙДЕН';
    END IF;
END;
$$;
