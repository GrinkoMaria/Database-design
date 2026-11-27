# Практическая работа: Соединения таблиц в SQL (JOIN)

**Дисциплина:** ОП08 «Основы проектирования баз данных»  
**Тема:** Соединения таблиц в SQL  
**СУБД:** PostgreSQL  
**Среда разработки:** pgAdmin 4

## 1. Подготовка и исходные данные

Для выполнения работы используются две таблицы: `departments` (отделы) и `employees` (сотрудники).

Создание схемы и таблиц:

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

![Результат Filling tables with data](Screenshots/01.png)

Добавление исходных данных:

```sql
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
```

В таблице `departments` хранится информация об отделах, а в таблице `employees` — информация о сотрудниках.

Между таблицами существует связь «один ко многим»: в одном отделе может работать несколько сотрудников, но каждый сотрудник может быть закреплён только за одним отделом.

Связь реализована с помощью внешнего ключа `department_id`, который ссылается на соответствующее поле таблицы `departments`.

Поле `department_id` допускает значение `NULL`. Например, у сотрудника Глеба пока нет отдела.

Поле `mentor_id` также является внешним ключом. Оно ссылается на `employee_id` этой же таблицы и позволяет хранить информацию о наставниках сотрудников.

## 2. Задание 1. INNER JOIN

**SQL-запрос:**

```sql
SELECT
    e.employee_id,
    e.employee_name,
    d.department_name
FROM employees AS e
INNER JOIN departments AS d
    ON e.department_id = d.department_id;
```

**Ожидаемый результат (4 строки):**

| employee_id | employee_name | department_name |
|---:|---|---|
| 1 | Анна | Разработка |
| 2 | Борис | Разработка |
| 3 | Вера | Дизайн |
| 5 | Дина | Поддержка |

![Результат INNER JOIN](Screenshots/02.png)

**Объяснение:**

`INNER JOIN` (внутреннее соединение) возвращает только те строки, для которых найдено совпадение в обеих таблицах.

В данном запросе таблицы `employees` и `departments` соединяются по условию `e.department_id = d.department_id`.

Сотрудник Глеб не попал в результат, потому что его `department_id` равен `NULL`. Отдел «Аналитика» также не появился, поскольку в нём нет сотрудников.

Таким образом, запрос показывает только сотрудников, которые закреплены за существующими отделами.

## 3. Задание 2. LEFT JOIN

**SQL-запрос:**

```sql
SELECT
    e.employee_id,
    e.employee_name,
    d.department_name
FROM employees AS e
LEFT JOIN departments AS d
    ON e.department_id = d.department_id;
```

**Ожидаемый результат (5 строк):**

| employee_id | employee_name | department_name |
|---:|---|---|
| 1 | Анна | Разработка |
| 2 | Борис | Разработка |
| 3 | Вера | Дизайн |
| 4 | Глеб | NULL |
| 5 | Дина | Поддержка |

![Результат LEFT JOIN](Screenshots/03.png)

**Объяснение:**

`LEFT JOIN` (левое внешнее соединение) возвращает все строки из левой таблицы, даже если для них нет совпадений в правой таблице.

В данном случае левой таблицей является `employees`.

Если совпадение не найдено, поля правой таблицы заполняются значением `NULL`.

Именно поэтому Глеб присутствует в результате, хотя его отдел не указан.

## 4. Задание 3. RIGHT JOIN

**SQL-запрос:**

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

**Ожидаемый результат (5 строк):**

| employee_id | employee_name | department_id | department_name |
|---:|---|---:|---|
| 1 | Анна | 1 | Разработка |
| 2 | Борис | 1 | Разработка |
| 3 | Вера | 2 | Дизайн |
| 5 | Дина | 3 | Поддержка |
| NULL | NULL | 4 | Аналитика |

![Результат RIGHT JOIN](Screenshots/04.png)

**Объяснение:**

`RIGHT JOIN` (правое внешнее соединение) сохраняет все строки из правой таблицы, даже если для них нет совпадений в левой таблице.

В данном запросе правой таблицей является `departments`.

Поэтому в результате присутствует отдел «Аналитика», несмотря на отсутствие сотрудников. Поля `employee_id` и `employee_name` для этой строки имеют значение `NULL`.

## 5. Задание 4. FULL JOIN

**SQL-запрос:**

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

**Ожидаемый результат (6 строк):**

| employee_id | employee_name | department_id | department_name |
|---:|---|---:|---|
| 1 | Анна | 1 | Разработка |
| 2 | Борис | 1 | Разработка |
| 3 | Вера | 2 | Дизайн |
| 4 | Глеб | 4 | NULL |
| 5 | Дина | 3 | Поддержка |
| NULL | NULL | 4 | Аналитика |

![Результат FULL JOIN](Screenshots/05.png)

**Объяснение:**

`FULL JOIN` (полное внешнее соединение) сохраняет все строки из обеих таблиц.

Если совпадение найдено, отображаются данные из обеих таблиц. Если совпадения нет, поля отсутствующей стороны заполняются значением `NULL`.

В результате присутствуют два случая без совпадений:

- Глеб — сотрудник без указанного отдела.
- «Аналитика» — отдел, в котором нет сотрудников.

Всего получается 6 строк: 5 сотрудников и одна дополнительная строка для отдела без сотрудников.

## 6. Задание 5. LEFT JOIN и IS NULL — поиск отделов без сотрудников

**SQL-запрос:**

```sql
SELECT
    d.department_id,
    d.department_name
FROM departments AS d
LEFT JOIN employees AS e
    ON d.department_id = e.department_id
WHERE e.employee_id IS NULL;
```

**Ожидаемый результат (1 строка):**

| department_id | department_name |
|---:|---|
| 4 | Аналитика |

![Результат DEPARTAMENTS WITHOUT EMPLOYEES](Screenshots/06.png)

**Объяснение:**

В этом запросе используется `LEFT JOIN`, который сохраняет все строки из таблицы `departments`.

Если у отдела нет сотрудников, поле `employee_id` в результате соединения получает значение `NULL`.

Условие `WHERE e.employee_id IS NULL` оставляет только такие строки.

В результате найден один отдел без сотрудников — «Аналитика».

## 7. Задание 6. CROSS JOIN

**SQL-запрос:**

```sql
SELECT
    e.employee_name,
    d.department_name
FROM employees AS e
CROSS JOIN departments AS d
ORDER BY e.employee_id, d.department_id;
```

**Ожидаемый результат (20 строк):**

Каждый из пяти сотрудников сочетается с каждым из четырёх отделов.

Количество строк рассчитывается следующим образом:

**5 × 4 = 20 строк.**

![Результат CROSS JOIN](Screenshots/07.png)

**Объяснение:**

`CROSS JOIN` (перекрёстное соединение) создаёт декартово произведение двух таблиц.

Он соединяет каждую строку первой таблицы с каждой строкой второй таблицы.

В результате получаются все возможные сочетания сотрудников и отделов.

Такой тип соединения может применяться для создания различных комбинаций данных. Однако при работе с большими таблицами количество строк может значительно увеличиваться.

## 8. Дополнительное задание. SELF JOIN

**SQL-запрос:**

```sql
SELECT
    e.employee_name AS employee,
    m.employee_name AS mentor
FROM employees AS e
LEFT JOIN employees AS m
    ON e.mentor_id = m.employee_id
ORDER BY e.employee_id;
```

**Ожидаемый результат (5 строк):**

| employee | mentor |
|---|---|
| Анна | NULL |
| Борис | Анна |
| Вера | Анна |
| Глеб | NULL |
| Дина | Вера |

![Результат SELF JOIN](Screenshots/08.png)

**Объяснение:**

`SELF JOIN` — это соединение таблицы с самой собой.

В данном запросе таблица `employees` используется дважды с разными псевдонимами:

- `e` — сотрудник.
- `m` — наставник.

Соединение выполняется по условию `e.mentor_id = m.employee_id`.

Это позволяет определить наставника каждого сотрудника.

Использование `LEFT JOIN` обеспечивает сохранение всех сотрудников, даже если у них нет наставника. Поэтому Анна и Глеб также присутствуют в результате.

## 9. Ответы на контрольные вопросы

**1. Какие стороны сохраняют LEFT JOIN и RIGHT JOIN?**

`LEFT JOIN` сохраняет все строки левой таблицы, а `RIGHT JOIN` — все строки правой таблицы. Если совпадений нет, поля другой таблицы заполняются значением `NULL`.

**2. Что добавляет FULL JOIN?**

`FULL JOIN` сохраняет все строки обеих таблиц, включая записи, для которых не найдено совпадений.

**3. Почему CROSS JOIN даёт 20 строк?**

Потому что в первой таблице находится 5 сотрудников, а во второй — 4 отдела. Каждая строка первой таблицы сочетается с каждой строкой второй таблицы. Поэтому получается 5 × 4 = 20 строк.

## 10. Заключение

В ходе практической работы были изучены и применены основные виды соединения таблиц в SQL: `INNER JOIN`, `LEFT JOIN`, `RIGHT JOIN`, `FULL JOIN` и `CROSS JOIN`.

Также был выполнен дополнительный запрос `SELF JOIN`, позволяющий связать сотрудников с их наставниками.

В результате удалось научиться объединять данные из нескольких таблиц, находить записи без совпадений и получать все возможные сочетания данных.

Все запросы были выполнены в PostgreSQL с использованием pgAdmin 4. Полученные результаты соответствуют условиям задания.