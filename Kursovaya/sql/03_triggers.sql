
-- Проект: Управление кинотеатром
-- Автоматические проверки с помощью триггеров

-- 1. Проверка пересечения сеансов в одном зале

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
        RAISE EXCEPTION 'В этом зале уже есть сеанс на указанное время';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_session_overlap
BEFORE INSERT OR UPDATE ON sessions
FOR EACH ROW
EXECUTE FUNCTION check_session_overlap();


-- 2. Проверка продажи и возврата билетов

CREATE OR REPLACE FUNCTION check_ticket_rules()
RETURNS TRIGGER AS $$
DECLARE
    session_start TIMESTAMP;
    session_status VARCHAR(30);
BEGIN
    SELECT start_time, status
    INTO session_start, session_status
    FROM sessions
    WHERE session_id = NEW.session_id;

    -- Место должно находиться в зале выбранного сеанса
    IF NOT EXISTS (
        SELECT 1
        FROM sessions s
        JOIN seats st ON st.seat_id = NEW.seat_id
        WHERE s.session_id = NEW.session_id
          AND s.hall_id = st.hall_id
    ) THEN
        RAISE EXCEPTION 'Место не принадлежит залу выбранного сеанса';
    END IF;

    -- Нельзя продать билет на отменённый сеанс
    IF NEW.status = 'Продан' AND session_status = 'Отменен' THEN
        RAISE EXCEPTION 'Нельзя продать билет на отменённый сеанс';
    END IF;

    -- Возврат возможен не позднее чем за 30 минут
    IF TG_OP = 'UPDATE' THEN
        IF OLD.status = 'Продан' AND NEW.status = 'Возвращен' THEN
            IF CURRENT_TIMESTAMP > session_start - INTERVAL '30 minutes' THEN
                RAISE EXCEPTION 'Возврат билета возможен не позднее чем за 30 минут до сеанса';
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
