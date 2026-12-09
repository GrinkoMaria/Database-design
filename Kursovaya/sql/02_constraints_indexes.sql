
-- Проект: Управление кинотеатром
-- Дополнительные ограничения и индексы

-- Проверка соответствия зала сеанса и билета
ALTER TABLE sessions
ADD CONSTRAINT uq_sessions_session_hall
UNIQUE (session_id, hall_id);

ALTER TABLE tickets
ADD CONSTRAINT fk_ticket_session_hall
FOREIGN KEY (session_id, hall_id)
REFERENCES sessions (session_id, hall_id);

-- Одно место на сеанс можно продать только один раз
CREATE UNIQUE INDEX uq_active_ticket_seat
ON tickets (session_id, hall_id, row_number, seat_number)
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
