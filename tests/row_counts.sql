-- 导入前应全部为 0。导入后比较实际行数和原项目的预期行数。
SELECT 'departments' AS table_name, COUNT(*) AS actual_rows, 9 AS expected_rows FROM db_test_lab.departments
UNION ALL SELECT 'employees', COUNT(*), 300024 FROM db_test_lab.employees
UNION ALL SELECT 'dept_emp', COUNT(*), 331603 FROM db_test_lab.dept_emp
UNION ALL SELECT 'dept_manager', COUNT(*), 24 FROM db_test_lab.dept_manager
UNION ALL SELECT 'titles', COUNT(*), 443308 FROM db_test_lab.titles
UNION ALL SELECT 'salaries', COUNT(*), 2844047 FROM db_test_lab.salaries;
