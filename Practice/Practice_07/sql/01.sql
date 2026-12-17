CREATE SCHEMA p15_agg;
CREATE TABLE p15_agg.agents (
    agent_id integer PRIMARY KEY,
    name text NOT NULL
);
CREATE TABLE p15_agg.tickets (
    ticket_id integer PRIMARY KEY,
    agent_id integer REFERENCES p15_agg.agents(agent_id),
    status text NOT NULL,
    estimate numeric(10,2)
);
CREATE TABLE p15_agg.ticket_parts (
    ticket_id integer REFERENCES p15_agg.tickets(ticket_id),
    part_no integer,
    cost numeric(10,2) NOT NULL CHECK (cost >= 0),
    PRIMARY KEY (ticket_id, part_no)
);


INSERT INTO p15_agg.agents VALUES
(1, 'Анна'), (2, 'Борис'), (3, 'Вера'), (4, 'Дмитрий');
INSERT INTO p15_agg.tickets VALUES
(1, 1, 'closed', 5000), (2, 1, 'open', 1200),
(3, 2, 'closed', 2500), (4, 2, 'open', NULL),
(5, 3, 'closed', 0), (6, NULL, 'open', 800);
INSERT INTO p15_agg.ticket_parts VALUES
(1, 1, 1000), (1, 2, 500), (3, 1, 700), (5, 1, 0);


SELECT COUNT(*) AS tickets,
       COUNT(estimate) AS estimated,
       SUM(estimate) AS total,
       ROUND(AVG(estimate), 2) AS avg_estimate,
       MIN(estimate) AS min_estimate,
       MAX(estimate) AS max_estimate
FROM p15_agg.tickets;

SELECT
    COUNT(DISTINCT status) AS unique_statuses,
    COUNT(DISTINCT agent_id) AS unique_agents
FROM p15_agg.tickets;

SELECT
    COUNT(DISTINCT status) AS unique_statuses,
    COUNT(DISTINCT agent_id) AS active_agents
FROM p15_agg.tickets;

SELECT
    BOOL_OR(agent_id IS NULL) AS has_unassigned_tickets, -- есть ли хотя бы одна заявка без агента
    BOOL_AND(estimate IS NOT NULL) AS all_estimated      -- все ли заявки уже оценены
FROM p15_agg.tickets;

-- SELECT столбцы
-- FROM таблица
-- [WHERE условие_фильтрации_строк]
-- [GROUP BY столбцы_для_группировки]
-- [HAVING условие_фильтрации_групп]
-- [ORDER BY столбцы_для_сортировки]





SELECT status, COUNT(*) AS ticket_count, SUM(estimate) AS total
FROM p15_agg.tickets
GROUP BY status
ORDER BY status;

SELECT agent_id, COUNT(*) AS ticket_count
FROM p15_agg.tickets
WHERE agent_id IS NOT NULL
GROUP BY agent_id
HAVING COUNT(*) >= 2
ORDER BY agent_id;

SELECT COUNT(DISTINCT agent_id) AS agents,
       SUM(CASE WHEN status = 'closed' THEN 1 ELSE 0 END)
           AS closed_count
FROM p15_agg.tickets;


-- Создаем роль для обычного агента поддержки (может подключаться к БД)
CREATE ROLE support_agent WITH LOGIN PASSWORD 'secret_pass';

-- Создаем групповую роль для аналитиков (без права входа, для выдачи прав группе)
CREATE ROLE analysts;

GRANT USAGE ON SCHEMA p15_agg TO support_agent, analysts;

GRANT SELECT ON ALL TABLES IN SCHEMA p15_agg TO analysts;

GRANT SELECT ON p15_agg.agents, p15_agg.ticket_parts TO support_agent;
GRANT SELECT, INSERT, UPDATE ON p15_agg.tickets TO support_agent;
GRANT UPDATE (status, estimate) ON p15_agg.tickets TO support_agent;

REVOKE INSERT ON p15_agg.tickets FROM support_agent;
REVOKE ALL PRIVILEGES ON p15_agg.ticket_parts FROM analysts;

------------------------------------
CREATE ROLE role_analyst NOLOGIN;
GRANT USAGE ON SCHEMA p15_agg TO role_analyst;
GRANT SELECT ON ALL TABLES IN SCHEMA p15_agg TO role_analyst;

CREATE ROLE user_ivan LOGIN PASSWORD 'strong_pass';
GRANT role_analyst TO user_ivan;
REVOKE role_analyst FROM user_ivan;
------------------------------------

ALTER DEFAULT PRIVILEGES IN SCHEMA p15_agg
GRANT SELECT ON TABLES TO analysts;







SELECT
    has_schema_privilege('user_ivan', 'p15_agg', 'USAGE') AS can_use_schema,
    has_table_privilege('user_ivan', 'p15_agg.tickets', 'SELECT') AS can_read_tickets,
    has_table_privilege('user_ivan', 'p15_agg.tickets', 'DELETE') AS can_delete_tickets;