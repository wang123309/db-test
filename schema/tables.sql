-- 练习库与原来的 db_test 分开，重复执行不会清空数据。
CREATE DATABASE IF NOT EXISTS db_test_lab CHARACTER SET utf8mb4;
USE db_test_lab;

-- 员工编号由后续导入的数据文件提供。
CREATE TABLE IF NOT EXISTS db_test_lab.employees (
    emp_no      INT NOT NULL,
    birth_date  DATE NOT NULL,
    first_name  VARCHAR(14) NOT NULL,
    last_name   VARCHAR(16) NOT NULL,
    gender      ENUM('M', 'F') NOT NULL,
    hire_date   DATE NOT NULL,
    PRIMARY KEY (emp_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 部门编号为主键，部门名称也不能重复。
CREATE TABLE IF NOT EXISTS db_test_lab.departments (
    dept_no    CHAR(4) NOT NULL,
    dept_name  VARCHAR(40) NOT NULL,
    PRIMARY KEY (dept_no),
    UNIQUE KEY (dept_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

SHOW TABLES FROM db_test_lab;
