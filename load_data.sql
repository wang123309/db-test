-- 在 db-test 项目根目录启动 mysql 客户端。仅在六张表都为空时执行一次。
-- 原项目解压目录 test_db-master 和 db-test 应在同一层。
USE db_test_lab;

-- 先导入被外键引用的基础数据。
SOURCE ../test_db-master/load_departments.dump
SOURCE ../test_db-master/load_employees.dump

-- 再导入关联记录与历史数据。
SOURCE ../test_db-master/load_dept_emp.dump
SOURCE ../test_db-master/load_dept_manager.dump
SOURCE ../test_db-master/load_titles.dump
SOURCE ../test_db-master/load_salaries1.dump
SOURCE ../test_db-master/load_salaries2.dump
SOURCE ../test_db-master/load_salaries3.dump

SOURCE tests/row_counts.sql
