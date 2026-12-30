-- 基准来自 https://github.com/datacharmer/test_db/blob/master/test_employees_sha2.sql
-- 在 DataGrip 中全选执行，仅使用当前连接的临时表。
USE db_test_lab;
DROP TEMPORARY TABLE IF EXISTS lab_expected, lab_actual, lab_chain;
CREATE TEMPORARY TABLE lab_expected (
    tbl VARCHAR(30) PRIMARY KEY,
    n INT NOT NULL,
    digest CHAR(64) NOT NULL
);
CREATE TEMPORARY TABLE lab_actual LIKE lab_expected;
CREATE TEMPORARY TABLE lab_chain (digest CHAR(64) CHARACTER SET ascii NOT NULL) ENGINE=InnoDB;

INSERT INTO lab_expected VALUES
('employees',   300024, '21f5d003842f24853e251d3d5116798bafe257ec3d1bb448b5365b68deaabbf4'),
('departments',      9, '377c5d727383a32633e2973f8e3411beffe29e2f4cc297c586fa6b24aa7df9ba'),
('dept_manager',    24, '3a4e69723deec413a7d8a4f5ce55013830303fa617b6380ed2b0fd2d48b1c768'),
('dept_emp',    331603, '34548ee9989dd4d5e065168b43249c8d3eb48bfbbfb3f2fc1cf01be6658f6a75'),
('titles',      443308, 'a9e940ef9ba1029a8f0356fdbe495430bedc59eec5ceb4f71e0cc35ddcbf9980'),
('salaries',   2844047, '4e99e691a9ea98fefc0b4fec8ca4e758baeefba2967bd8d6474810a9a5f6e729');

-- 逐表从空串开始，按指定顺序将上一行摘要和本行字段用 # 连接，再计算 SHA-256。
SET @lab_digest= '';
INSERT INTO lab_chain
    SELECT @lab_digest := SHA2(CONCAT_WS('#',@lab_digest,
                emp_no,birth_date,first_name,last_name,gender,hire_date), 256)
    FROM db_test_lab.employees ORDER BY emp_no;
INSERT INTO lab_actual VALUES ('employees', (SELECT COUNT(*) FROM db_test_lab.employees), @lab_digest);

SET @lab_digest = '';
INSERT INTO lab_chain
    SELECT @lab_digest := SHA2(CONCAT_WS('#',@lab_digest, dept_no,dept_name), 256)
    FROM db_test_lab.departments ORDER BY dept_no;
INSERT INTO lab_actual VALUES ('departments', (SELECT COUNT(*) FROM db_test_lab.departments), @lab_digest);

SET @lab_digest = '';
INSERT INTO lab_chain
    SELECT @lab_digest := SHA2(CONCAT_WS('#',@lab_digest, dept_no,emp_no, from_date,to_date), 256)
    FROM db_test_lab.dept_manager ORDER BY dept_no,emp_no;
INSERT INTO lab_actual VALUES ('dept_manager', (SELECT COUNT(*) FROM db_test_lab.dept_manager), @lab_digest);

SET @lab_digest = '';
INSERT INTO lab_chain
    SELECT @lab_digest := SHA2(CONCAT_WS('#',@lab_digest, dept_no,emp_no, from_date,to_date), 256)
    FROM db_test_lab.dept_emp ORDER BY dept_no,emp_no;
INSERT INTO lab_actual VALUES ('dept_emp', (SELECT COUNT(*) FROM db_test_lab.dept_emp), @lab_digest);

SET @lab_digest = '';
INSERT INTO lab_chain
    SELECT @lab_digest := SHA2(CONCAT_WS('#',@lab_digest, emp_no, title, from_date,to_date), 256)
    FROM db_test_lab.titles ORDER BY emp_no,title, from_date;
INSERT INTO lab_actual VALUES ('titles', (SELECT COUNT(*) FROM db_test_lab.titles), @lab_digest);

SET @lab_digest = '';
INSERT INTO lab_chain
    SELECT @lab_digest := SHA2(CONCAT_WS('#',@lab_digest, emp_no, salary, from_date,to_date), 256)
    FROM db_test_lab.salaries ORDER BY emp_no,from_date,to_date;
INSERT INTO lab_actual VALUES ('salaries', (SELECT COUNT(*) FROM db_test_lab.salaries), @lab_digest);

DROP TEMPORARY TABLE lab_chain;
SET @lab_digest = NULL;

-- 行数和内容应全部为 PASS。
SELECT e.tbl, a.n AS actual_rows,
       IF(e.n = a.n, 'PASS', 'FAIL') AS row_check,
       IF(e.digest = a.digest, 'PASS', 'FAIL') AS sha256_check
FROM lab_expected AS e
LEFT JOIN lab_actual AS a ON a.tbl = e.tbl
ORDER BY e.tbl;
