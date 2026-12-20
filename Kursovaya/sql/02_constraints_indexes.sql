
-- Проект: Управление кинотеатром
-- Дополнительные ограничения и индексы

-- Дополнительное ограничение для сеансов
ALTER TABLE sessions
ADD CONSTRAINT uq_sessions_session_hall
UNIQUE (session_id, hall_id);

-- Одно место на один сеанс можно продать только один раз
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
