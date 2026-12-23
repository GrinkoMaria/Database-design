
-- 1. СОЗДАНИЕ ТАБЛИЦ


-- 1.1. Жанры
CREATE TABLE genres (
    genre_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);


-- 1.2. Типы залов и мест
CREATE TABLE types (
    type_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    category VARCHAR(20) NOT NULL,
    price_coefficient NUMERIC(5, 2) NOT NULL DEFAULT 1.00,
    rows_count INTEGER,
    seats_per_row INTEGER,

    CHECK (category IN ('Зал', 'Место')),
    CHECK (price_coefficient > 0),
    CHECK (rows_count IS NULL OR rows_count > 0),
    CHECK (seats_per_row IS NULL OR seats_per_row > 0)
);


-- 1.3. Фильмы
CREATE TABLE movies (
    movie_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    genre_id INTEGER NOT NULL REFERENCES genres(genre_id),
    duration INTEGER NOT NULL,
    age_rating VARCHAR(10) NOT NULL,
    rental_start DATE NOT NULL,
    rental_end DATE NOT NULL,

    CHECK (duration > 0),
    CHECK (rental_end >= rental_start)
);


-- 1.4. Залы
CREATE TABLE halls (
    hall_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    type_id INTEGER NOT NULL REFERENCES types(type_id),
    rows_count INTEGER NOT NULL,
    seats_per_row INTEGER NOT NULL,

    CHECK (rows_count > 0),
    CHECK (seats_per_row > 0)
);


-- 1.5. Места
CREATE TABLE seats (
    seat_id INTEGER GENERATED ALWAYS AS IDENTITY UNIQUE,
    hall_id INTEGER NOT NULL REFERENCES halls(hall_id),
    row_number INTEGER NOT NULL,
    seat_number INTEGER NOT NULL,
    type_id INTEGER NOT NULL REFERENCES types(type_id),

    PRIMARY KEY (hall_id, row_number, seat_number),

    CHECK (row_number > 0),
    CHECK (seat_number > 0)
);


-- 1.6. Зрители
CREATE TABLE viewers (
    viewer_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(200) NOT NULL,
    phone VARCHAR(30) NOT NULL UNIQUE,
    email VARCHAR(150) UNIQUE,
    birth_date DATE
);


-- 1.7. Сотрудники
CREATE TABLE employees (
    employee_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    personnel_number VARCHAR(50) NOT NULL UNIQUE,
    full_name VARCHAR(200) NOT NULL,
    position VARCHAR(100) NOT NULL
);


-- 1.8. Сеансы
CREATE TABLE sessions (
    session_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    movie_id INTEGER NOT NULL REFERENCES movies(movie_id),
    hall_id INTEGER NOT NULL REFERENCES halls(hall_id),
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP NOT NULL,
    base_price NUMERIC(10, 2) NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'Запланирован',

    CHECK (end_time > start_time),
    CHECK (base_price >= 0),
    CHECK (status IN ('Запланирован', 'Идет', 'Завершен', 'Отменен'))
);


-- 1.9. Билеты
CREATE TABLE tickets (
    ticket_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    session_id INTEGER NOT NULL REFERENCES sessions(session_id),
    seat_id INTEGER NOT NULL REFERENCES seats(seat_id),
    viewer_id INTEGER REFERENCES viewers(viewer_id),
    employee_id INTEGER NOT NULL REFERENCES employees(employee_id),
    price NUMERIC(10, 2) NOT NULL,
    sale_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(30) NOT NULL DEFAULT 'Продан',

    CHECK (price >= 0),
    CHECK (status IN ('Продан', 'Возвращен', 'Использован'))
);



-- 2. ОГРАНИЧЕНИЯ И ИНДЕКСЫ


-- Дополнительное ограничение для связи сеанса и зала
ALTER TABLE sessions
ADD CONSTRAINT uq_sessions_session_hall
UNIQUE (session_id, hall_id);


-- Запрет повторной продажи одного места на один сеанс
CREATE UNIQUE INDEX uq_active_ticket_seat
ON tickets (session_id, seat_id)
WHERE status = 'Продан';


-- Индекс для поиска сеансов по времени
CREATE INDEX idx_sessions_start_time
ON sessions (start_time);


-- Индекс для поиска фильмов по названию
CREATE INDEX idx_movies_title
ON movies (title);


-- Индекс для поиска билетов зрителя
CREATE INDEX idx_tickets_viewer
ON tickets (viewer_id);



-- 3. ФУНКЦИЯ И ТРИГГЕР ПРОВЕРКИ ПЕРЕСЕЧЕНИЯ СЕАНСОВ


CREATE OR REPLACE FUNCTION check_session_overlap()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status <> 'Отменен' AND EXISTS (
        SELECT 1
        FROM sessions
        WHERE hall_id = NEW.hall_id
          AND session_id IS DISTINCT FROM NEW.session_id
          AND status <> 'Отменен'
          AND NEW.start_time < end_time
          AND NEW.end_time > start_time
    ) THEN
        RAISE EXCEPTION
        'В этом зале уже есть сеанс на указанное время';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trg_check_session_overlap
BEFORE INSERT OR UPDATE ON sessions
FOR EACH ROW
EXECUTE FUNCTION check_session_overlap();


-- 4. ФУНКЦИЯ И ТРИГГЕР ПРОВЕРКИ БИЛЕТОВ


CREATE OR REPLACE FUNCTION check_ticket_rules()
RETURNS TRIGGER AS $$
DECLARE
    session_start TIMESTAMP;
    session_status VARCHAR(30);
BEGIN

    -- Проверка существования сеанса и получение его данных
    SELECT start_time, status
    INTO session_start, session_status
    FROM sessions
    WHERE session_id = NEW.session_id;


    -- Проверка принадлежности места залу сеанса
    IF NOT EXISTS (
        SELECT 1
        FROM sessions s
        JOIN seats st ON st.seat_id = NEW.seat_id
        WHERE s.session_id = NEW.session_id
          AND s.hall_id = st.hall_id
    ) THEN
        RAISE EXCEPTION
        'Место не принадлежит залу выбранного сеанса';
    END IF;


    -- Запрет продажи билета на отмененный сеанс
    IF NEW.status = 'Продан'
       AND session_status = 'Отменен' THEN
        RAISE EXCEPTION
        'Нельзя продать билет на отменённый сеанс';
    END IF;


    -- Проверка срока возврата билета
    IF TG_OP = 'UPDATE' THEN
        IF OLD.status = 'Продан'
           AND NEW.status = 'Возвращен' THEN

            IF CURRENT_TIMESTAMP >
               session_start - INTERVAL '30 minutes' THEN

                RAISE EXCEPTION
                'Возврат билета возможен не позднее чем за 30 минут до сеанса';

            END IF;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trg_check_ticket_rules
BEFORE INSERT OR UPDATE ON tickets
FOR EACH ROW
EXECUTE FUNCTION check_ticket_rules();

