-- 提示 MySQL 从工资表开始，再连接其余三张表。LIMIT 仍在过滤之后。
EXPLAIN ANALYZE
SELECT /*+ JOIN_PREFIX(s) */ e.emp_no, e.first_name, e.last_name, d.dept_name, s.salary
FROM db_test_lab.employees AS e
JOIN db_test_lab.dept_emp AS de ON de.emp_no = e.emp_no
JOIN db_test_lab.departments AS d ON d.dept_no = de.dept_no
JOIN db_test_lab.salaries AS s ON s.emp_no = e.emp_no
WHERE de.to_date = '9999-01-01'
  AND s.to_date = '9999-01-01'
ORDER BY s.salary DESC, s.emp_no
LIMIT 10;

-- 同一连接连续执行三轮。每轮立即保存 MySQL 服务端耗时，避免历史记录被覆盖。
USE db_test_lab;
DROP TEMPORARY TABLE IF EXISTS lab_top10_runs;
CREATE TEMPORARY TABLE lab_top10_runs (
    event_id BIGINT PRIMARY KEY, ms DECIMAL(12,3),
    rows_examined BIGINT, rows_sent BIGINT, sort_rows BIGINT
);

SELECT /*+ JOIN_PREFIX(s) */ e.emp_no, e.first_name, e.last_name, d.dept_name, s.salary
FROM db_test_lab.employees AS e
JOIN db_test_lab.dept_emp AS de ON de.emp_no = e.emp_no
JOIN db_test_lab.departments AS d ON d.dept_no = de.dept_no
JOIN db_test_lab.salaries AS s ON s.emp_no = e.emp_no
WHERE de.to_date = '9999-01-01'
  AND s.to_date = '9999-01-01'
ORDER BY s.salary DESC, s.emp_no
LIMIT 10;
INSERT INTO lab_top10_runs
SELECT event_id, ROUND(timer_wait / 1000000000, 3), rows_examined, rows_sent, sort_rows
FROM performance_schema.events_statements_history
WHERE thread_id = PS_CURRENT_THREAD_ID()
  AND sql_text LIKE '%FROM db_test_lab.employees AS e%'
  AND sql_text NOT LIKE '%events_statements_history%'
  AND rows_sent = 10
ORDER BY event_id DESC
LIMIT 1;
SELECT /*+ JOIN_PREFIX(s) */ e.emp_no, e.first_name, e.last_name, d.dept_name, s.salary
FROM db_test_lab.employees AS e
JOIN db_test_lab.dept_emp AS de ON de.emp_no = e.emp_no
JOIN db_test_lab.departments AS d ON d.dept_no = de.dept_no
JOIN db_test_lab.salaries AS s ON s.emp_no = e.emp_no
WHERE de.to_date = '9999-01-01'
  AND s.to_date = '9999-01-01'
ORDER BY s.salary DESC, s.emp_no
LIMIT 10;
INSERT INTO lab_top10_runs
SELECT event_id, ROUND(timer_wait / 1000000000, 3), rows_examined, rows_sent, sort_rows
FROM performance_schema.events_statements_history
WHERE thread_id = PS_CURRENT_THREAD_ID()
  AND sql_text LIKE '%FROM db_test_lab.employees AS e%'
  AND sql_text NOT LIKE '%events_statements_history%'
  AND rows_sent = 10
ORDER BY event_id DESC
LIMIT 1;
SELECT /*+ JOIN_PREFIX(s) */ e.emp_no, e.first_name, e.last_name, d.dept_name, s.salary
FROM db_test_lab.employees AS e
JOIN db_test_lab.dept_emp AS de ON de.emp_no = e.emp_no
JOIN db_test_lab.departments AS d ON d.dept_no = de.dept_no
JOIN db_test_lab.salaries AS s ON s.emp_no = e.emp_no
WHERE de.to_date = '9999-01-01'
  AND s.to_date = '9999-01-01'
ORDER BY s.salary DESC, s.emp_no
LIMIT 10;
INSERT INTO lab_top10_runs
SELECT event_id, ROUND(timer_wait / 1000000000, 3), rows_examined, rows_sent, sort_rows
FROM performance_schema.events_statements_history
WHERE thread_id = PS_CURRENT_THREAD_ID()
  AND sql_text LIKE '%FROM db_test_lab.employees AS e%'
  AND sql_text NOT LIKE '%events_statements_history%'
  AND rows_sent = 10
ORDER BY event_id DESC
LIMIT 1;

SELECT * FROM lab_top10_runs ORDER BY event_id;

