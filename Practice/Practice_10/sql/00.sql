CREATE SCHEMA exam17;
SET search_path TO exam17, pg_catalog;
CREATE TABLE students (
 student_id integer PRIMARY KEY,
 full_name text NOT NULL,
 email text UNIQUE
);
CREATE TABLE courses (
 course_id integer PRIMARY KEY,
 title text NOT NULL,
 price numeric(10,2) NOT NULL CHECK (price >= 0),
 is_active boolean NOT NULL DEFAULT true
);
CREATE TABLE enrollments (
 enrollment_id integer PRIMARY KEY,
 student_id integer NOT NULL REFERENCES students(student_id),
 course_id integer NOT NULL REFERENCES courses(course_id),
 enrolled_at date NOT NULL,
 status text NOT NULL CHECK (status IN
('active','cancelled','completed')),
 fee numeric(10,2) NOT NULL CHECK (fee >= 0),
 UNIQUE (student_id, course_id)
);
INSERT INTO students VALUES
 (1,'Анна','anna@example.test'), (2,'Борис',NULL),
 (3,'Вера','vera@example.test'), (4,'Глеб',NULL),
 (5,'Дина','dina@example.test');
INSERT INTO courses VALUES
 (10,'SQL',3000,true), (20,'Python',4000,true),
 (30,'Web',2500,true), (40,'Архив',1000,false),
 (50,'Git',2000,true);
INSERT INTO enrollments VALUES
 (101,1,10,'2026-12-01','active',2800),
 (102,1,20,'2026-12-02','active',4000),
 (103,2,10,'2026-12-02','active',3000),
 (104,2,30,'2026-12-03','cancelled',2500),
 (105,3,20,'2026-12-03','active',3800),
 (106,3,30,'2026-12-04','active',2500),
 (107,4,40,'2026-12-04','completed',1000),
 (108,4,10,'2026-12-05','cancelled',2900);
