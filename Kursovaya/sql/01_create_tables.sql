
-- Проект: Управление кинотеатром
-- Создание таблиц базы данных

CREATE TABLE genres (
    genre_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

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

CREATE TABLE halls (
    hall_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    type_id INTEGER NOT NULL REFERENCES types(type_id),
    rows_count INTEGER NOT NULL,
    seats_per_row INTEGER NOT NULL,

    CHECK (rows_count > 0),
    CHECK (seats_per_row > 0)
);

CREATE TABLE seats (
    hall_id INTEGER NOT NULL REFERENCES halls(hall_id),
    row_number INTEGER NOT NULL,
    seat_number INTEGER NOT NULL,
    type_id INTEGER NOT NULL REFERENCES types(type_id),

    PRIMARY KEY (hall_id, row_number, seat_number),

    CHECK (row_number > 0),
    CHECK (seat_number > 0)
);

CREATE TABLE viewers (
    viewer_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(200) NOT NULL,
    phone VARCHAR(30) NOT NULL UNIQUE,
    email VARCHAR(150) UNIQUE,
    birth_date DATE
);

CREATE TABLE employees (
    employee_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    personnel_number VARCHAR(50) NOT NULL UNIQUE,
    full_name VARCHAR(200) NOT NULL,
    position VARCHAR(100) NOT NULL
);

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

CREATE TABLE tickets (
    ticket_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    session_id INTEGER NOT NULL REFERENCES sessions(session_id),
    hall_id INTEGER NOT NULL,
    row_number INTEGER NOT NULL,
    seat_number INTEGER NOT NULL,
    viewer_id INTEGER REFERENCES viewers(viewer_id),
    employee_id INTEGER NOT NULL REFERENCES employees(employee_id),
    price NUMERIC(10, 2) NOT NULL,
    sale_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(30) NOT NULL DEFAULT 'Продан',

    FOREIGN KEY (hall_id, row_number, seat_number)
        REFERENCES seats(hall_id, row_number, seat_number),

    CHECK (price >= 0),
    CHECK (status IN ('Продан', 'Возвращен', 'Использован'))
);
