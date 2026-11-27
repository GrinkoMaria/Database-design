# Разбор задания: Соединения таблиц в SQL (JOIN)

## Подготовка и исходные данные

```sql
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
```

Теория:
В этом задании мы работаем с двумя таблицами: `departments` (отделы) и `employees` (сотрудники). Между ними существует связь «один ко многим»: в одном отделе может быть много сотрудников, но каждый сотрудник числится только в одном отделе. Это реализовано через внешний ключ (FOREIGN KEY): поле `department_id` в таблице `employees` ссылается на `department_id` в таблице `departments`.
Обрати внимание, что `department_id` может быть `NULL` (например, у Глеба пока нет отдела). Также в таблице есть поле `mentor_id`, которое ссылается на `employee_id` в этой же таблице. Это рекурсивная связь: сотрудник может быть наставником для другого сотрудника.

## Задание 1: INNER JOIN

```sql
SELECT
    e.employee_id,
    e.employee_name,
    d.department_name
FROM employees AS e
INNER JOIN departments AS d
    ON e.department_id = d.department_id;
```

Ожидаемый вывод (4 строки):

```
 employee_id | employee_name | department_name 
-------------+---------------+-----------------
           1 | Анна          | Разработка
           2 | Борис         | Разработка
           3 | Вера          | Дизайн
           5 | Дина          | Поддержка
```

![Результат INNER JOIN](Screenshots/01_inner_join.png)

Теория:
`INNER JOIN` (внутреннее соединение) возвращает только те строки, для которых нашлось совпадение в обеих таблицах. Мы соединяем `employees` и `departments` по условию `e.department_id = d.department_id`. Сотрудник Глеб не попал в результат, потому что у него `department_id` равен `NULL`, и совпадения с таблицей отделов нет. Отдел «Аналитика» тоже не попал, потому что в нем нет сотрудников. Мы получаем только тех, кто четко привязан к отделу.

## Задание 2: LEFT JOIN

```sql
SELECT
    e.employee_id,
    e.employee_name,
    d.department_name
FROM employees AS e
LEFT JOIN departments AS d
    ON e.department_id = d.department_id;
```

Ожидаемый вывод (5 строк):

```
 employee_id | employee_name | department_name 
-------------+---------------+-----------------
           1 | Анна          | Разработка
           2 | Борис         | Разработка
           3 | Вера          | Дизайн
           4 | Глеб          | 
           5 | Дина          | Поддержка
```

![Результат LEFT JOIN](Screenshots/02_left_join.png)

Теория:
`LEFT JOIN` (левое внешнее соединение) берет все строки из левой таблицы (в данном случае `employees`), даже если в правой таблице для них нет совпадений. Если совпадения нет, поля правой таблицы заполняются значением `NULL`. Именно поэтому Глеб появился в списке, а в колонке `department_name` у него пусто (`NULL`). Он есть в базе как сотрудник, но пока не распределен ни в один отдел.

## Задание 3: RIGHT JOIN

```sql
SELECT
    e.employee_id,
    e.employee_name,
    d.department_id,
    d.department_name
FROM employees AS e
RIGHT JOIN departments AS d
    ON e.department_id = d.department_id;
```

Ожидаемый вывод (5 строк):

```
 employee_id | employee_name | department_id | department_name 
-------------+---------------+---------------+-----------------
           1 | Анна          |             1 | Разработка
           2 | Борис         |             1 | Разработка
           3 | Вера          |             2 | Дизайн
           5 | Дина          |             3 | Поддержка
             |               |             4 | Аналитика
```

![Результат RIGHT JOIN](Screenshots/03_right_join.png)

Теория:
`RIGHT JOIN` (правое внешнее соединение) работает зеркально `LEFT JOIN`. Он сохраняет все строки из правой таблицы (`departments`), даже если в левой таблице (`employees`) для них нет совпадений. Здесь мы видим отдел «Аналитика», в котором пока нет сотрудников: поля сотрудника (`employee_id`, `employee_name`) для этой строки заполнены `NULL`. Это позволяет найти «пустые» отделы.

## Задание 4: FULL JOIN

```sql
SELECT
    e.employee_id,
    e.employee_name,
    d.department_id,
    d.department_name
FROM employees AS e
FULL JOIN departments AS d
    ON e.department_id = d.department_id;
```

Ожидаемый вывод (6 строк):

```
 employee_id | employee_name | department_id | department_name 
-------------+---------------+---------------+-----------------
           1 | Анна          |             1 | Разработка
           2 | Борис         |             1 | Разработка
           3 | Вера          |             2 | Дизайн
           4 | Глеб          |               | 
           5 | Дина          |             3 | Поддержка
             |               |             4 | Аналитика
```

![Результат FULL JOIN](Screenshots/04_full_join.png)

Теория:
`FULL JOIN` (полное внешнее соединение) — это объединение `LEFT` и `RIGHT`. Он сохраняет все строки из обеих таблиц. Если совпадение есть — мы видим полные данные. Если сотрудник без отдела (Глеб) — видим его данные и `NULL` в отделе. Если отдел без сотрудников (Аналитика) — видим его данные и `NULL` в сотруднике. Всего получается 6 строк: 4 совпадения + 1 сотрудник без отдела + 1 отдел без сотрудников.

## Задание 5: LEFT JOIN и IS NULL (Поиск пустых отделов)

```sql
SELECT
    d.department_id,
    d.department_name
FROM departments AS d
LEFT JOIN employees AS e
    ON d.department_id = e.department_id
WHERE e.employee_id IS NULL;
```

Ожидаемый вывод (1 строка):

```
 department_id | department_name 
---------------+-----------------
             4 | Аналитика
```

![Поиск пустых отделов](Screenshots/05_empty_departments.png)

Теория:
Этот запрос показывает, как использовать внешнее соединение для поиска «сирот». Мы берем отделы слева, присоединяем сотрудников. Если в отделе нет ни одного сотрудника, то при `LEFT JOIN` поле `employee_id` будет `NULL`. Условие `WHERE e.employee_id IS NULL` отфильтровывает только такие строки. В нашем случае это «Аналитика».

## Задание 6: CROSS JOIN

```sql
SELECT
    e.employee_name,
    d.department_name
FROM employees AS e
CROSS JOIN departments AS d
ORDER BY e.employee_id, d.department_id;
```

Ожидаемый вывод (20 строк):
(Каждый из 5 сотрудников сочетается с каждым из 4 отделов: 5 * 4 = 20 строк).

![Результат CROSS JOIN](Screenshots/06_cross_join.png)

Теория:
`CROSS JOIN` (перекрестное соединение) создает декартово произведение двух таблиц. Он берет каждую строку из первой таблицы и сочетает её с каждой строкой из второй таблицы. В результате мы получаем все возможные комбинации «сотрудник — отдел». В реальной жизни это используется для генерации вариантов (например, для составления расписания или распределения задач), но будьте осторожны: на больших таблицах `CROSS JOIN` может создать огромное количество строк и сильно замедлить работу.

## Дополнительное задание: SELF JOIN

```sql
SELECT
    e.employee_name AS employee,
    m.employee_name AS mentor
FROM employees AS e
LEFT JOIN employees AS m
    ON e.mentor_id = m.employee_id
ORDER BY e.employee_id;
```

Ожидаемый вывод (5 строк):

```
 employee | mentor 
----------+--------
 Анна     | 
 Борис    | Анна
 Вера     | Анна
 Глеб     | 
 Дина     | Вера
```

![Результат SELF JOIN](Screenshots/07_self_join.png)

Теория:
`SELF JOIN` — это соединение таблицы с самой собой. Здесь мы используем два разных псевдонима (`e` для сотрудника, `m` для наставника), чтобы база данных не запуталась. Мы соединяем поле `mentor_id` сотрудника с полем `employee_id` наставника. `LEFT JOIN` используется для того, чтобы сохранить в списке тех, у кого пока нет наставника (Анна, Глеб). Это классический способ хранить иерархические данные (например, структуру подчинения в компании) в одной таблице.