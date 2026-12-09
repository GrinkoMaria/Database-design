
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
        (session_id, hall_id, row_number, seat_number,
         viewer_id, employee_id, price, status)
        VALUES (
            test_ticket.session_id,
            test_ticket.hall_id,
            test_ticket.row_number,
            test_ticket.seat_number,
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
        (session_id, hall_id, row_number, seat_number,
         viewer_id, employee_id, price, status)
        VALUES (
            test_ticket.session_id,
            test_ticket.hall_id,
            test_ticket.row_number,
            test_ticket.seat_number,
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

    SELECT
        seats.row_number,
        seats.seat_number
    INTO free_seat
    FROM seats
    WHERE seats.hall_id = test_ticket.hall_id
      AND NOT EXISTS (
          SELECT 1
          FROM tickets
          WHERE tickets.session_id = test_ticket.session_id
            AND tickets.hall_id = seats.hall_id
            AND tickets.row_number = seats.row_number
            AND tickets.seat_number = seats.seat_number
            AND tickets.status = 'Продан'
      )
    LIMIT 1;

    BEGIN
        INSERT INTO tickets
        (session_id, hall_id, row_number, seat_number,
         viewer_id, employee_id, price, status)
        VALUES (
            test_ticket.session_id,
            test_ticket.hall_id,
            free_seat.row_number,
            free_seat.seat_number,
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
