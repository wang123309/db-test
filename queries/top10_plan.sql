-- 先查现有索引，再看真实执行计划。创建索引后重复运行本文件。
SELECT VERSION() AS mysql_version, table_name, index_name,
       GROUP_CONCAT(column_name ORDER BY seq_in_index) AS cols
FROM information_schema.statistics
WHERE table_schema = 'db_test_lab'
  AND table_name IN ('salaries','dept_emp','employees','departments')
GROUP BY table_name, index_name;

EXPLAIN ANALYZE
SELECT e.emp_no, e.first_name, e.last_name, d.dept_name, s.salary
FROM db_test_lab.employees AS e
JOIN db_test_lab.dept_emp AS de ON de.emp_no = e.emp_no
JOIN db_test_lab.departments AS d ON d.dept_no = de.dept_no
JOIN db_test_lab.salaries AS s ON s.emp_no = e.emp_no
WHERE de.to_date = '9999-01-01'
  AND s.to_date = '9999-01-01'
ORDER BY s.salary DESC, e.emp_no
LIMIT 10;
