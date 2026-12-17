-- 1. Создайте роль support_group и пользователя agent_petrov; включите его в группу.
-- 2. Выдайте support_group доступ к схеме p15_agg и чтение всех её таблиц.
-- 3. Разрешите support_group добавление и изменение записей в таблице tickets.
-- 4. Проверьте через has_table_privilege, может ли agent_petrov изменять tickets и удалять из ticket_parts.

-- 1. Создаем групповую роль и пользователя, добавляем пользователя в группу
CREATE ROLE support_group NOLOGIN;
CREATE ROLE agent_petrov LOGIN PASSWORD 'secret_pass';
GRANT support_group TO agent_petrov;

-- 2. Доступ к схеме и чтение всех таблиц
GRANT USAGE ON SCHEMA p15_agg TO support_group;
GRANT SELECT ON ALL TABLES IN SCHEMA p15_agg TO support_group;

-- 3. Разрешаем добавление и изменение записей в таблице tickets
GRANT INSERT, UPDATE ON p15_agg.tickets TO support_group;

-- 4. Проверка привилегий пользователя agent_petrov
SELECT
    has_table_privilege('agent_petrov', 'p15_agg.tickets', 'UPDATE') AS can_update_tickets,
    has_table_privilege('agent_petrov', 'p15_agg.ticket_parts', 'DELETE') AS can_delete_ticket_parts;