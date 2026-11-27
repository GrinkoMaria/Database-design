CREATE SCHEMA IF NOT EXISTS hw07;

SET search_path TO hw07;

CREATE TABLE IF NOT EXISTS departments (
    department_id integer PRIMARY KEY,
    department_name text NOT NULL
);

CREATE TABLE IF NOT EXISTS employees (
    employee_id integer PRIMARY KEY,
    employee_name text NOT NULL,
    department_id integer,
    mentor_id integer,

    FOREIGN KEY (department_id)
        REFERENCES departments(department_id),

    FOREIGN KEY (mentor_id)
        REFERENCES employees(employee_id)
);

INSERT INTO departments VALUES
(1, 'Разработка'),
(2, 'Дизайн'),
(3, 'Поддержка'),
(4, 'Аналитика')
ON CONFLICT (department_id) DO NOTHING;

INSERT INTO employees VALUES
(1, 'Анна', 1, NULL),
(2, 'Борис', 1, 1),
(3, 'Вера', 2, 1),
(4, 'Глеб', NULL, NULL),
(5, 'Дина', 3, 3)
ON CONFLICT (employee_id) DO NOTHING;

SELECT * FROM departments;

SELECT * FROM employees;



SELECT
    e.employee_id,
    e.employee_name,
    d.department_name
FROM employees AS e
INNER JOIN departments AS d
    ON e.department_id = d.department_id;


SELECT
    e.employee_id,
    e.employee_name,
    d.department_name
FROM employees AS e
LEFT JOIN departments AS d
    ON e.department_id = d.department_id;


SELECT
    e.employee_id,
    e.employee_name,
    d.department_name
FROM employees AS e
RIGHT JOIN departments AS d
    ON e.department_id = d.department_id;


SELECT
    e.employee_id,
    e.employee_name,
    d.department_name
FROM employees AS e
FULL JOIN departments AS d
    ON e.department_id = d.department_id;


SELECT
    d.department_id,
    d.department_name
FROM departments AS d
LEFT JOIN employees AS e
    ON d.department_id = e.department_id
WHERE e.employee_id IS NULL;


SELECT
    e.employee_name,
    d.department_name
FROM employees AS e
CROSS JOIN departments AS d
ORDER BY e.employee_id, d.department_id;


SELECT
    e.employee_name AS employee,
    m.employee_name AS mentor
FROM employees AS e
LEFT JOIN employees AS m
    ON e.mentor_id = m.employee_id
ORDER BY e.employee_id;


-- Ответы на вопросы

-- 1. LEFT JOIN сохраняет все строки из левой таблицы,
-- даже если совпадений в правой таблице нет.
-- RIGHT JOIN сохраняет все строки из правой таблицы,
-- даже если совпадений в левой таблице нет.

-- 2. FULL JOIN сохраняет все строки из обеих таблиц,
-- включая те, для которых не нашлось совпадений.

-- 3. CROSS JOIN создаёт все возможные сочетания
-- строк двух таблиц. У нас 5 сотрудников и 4 отдела,
-- поэтому получается 5 * 4 = 20 строк.

-- Дополнительное задание SELF JOIN:
-- Таблица employees соединяется сама с собой.
-- Это позволяет определить наставника каждого сотрудника.
