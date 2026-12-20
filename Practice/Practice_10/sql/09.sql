---- 9
BEGIN;


CREATE ROLE exam17_reader_2026 NOLOGIN;

--

GRANT USAGE ON SCHEMA exam17
TO exam17_reader_2026;

-- 

GRANT SELECT ON TABLE exam17.courses
TO exam17_reader_2026;


SELECT
    has_schema_privilege(
        'exam17_reader_2026',
        'exam17',
        'USAGE'
    ) AS schema_usage,

    has_table_privilege(
        'exam17_reader_2026',
        'exam17.courses',
        'SELECT'
    ) AS can_select,

    has_table_privilege(
        'exam17_reader_2026',
        'exam17.courses',
        'UPDATE'
    ) AS can_update;


REVOKE SELECT ON TABLE exam17.courses
FROM exam17_reader_2026;

SELECT
    has_table_privilege(
        'exam17_reader_2026',
        'exam17.courses',
        'SELECT'
    ) AS can_select;

ROLLBACK;

