-- 每名员工最近一次任职，包含已经离职的员工。
CREATE OR REPLACE VIEW db_test_lab.current_dept_emp AS
SELECT emp_no, dept_no, from_date, to_date
FROM (
    SELECT emp_no, dept_no, from_date, to_date,
           ROW_NUMBER() OVER (
               PARTITION BY emp_no
               ORDER BY from_date DESC, to_date DESC, dept_no
           ) AS rn
    FROM db_test_lab.dept_emp
) AS ranked
WHERE rn = 1;

-- 对照原项目的两个最大日期，检查人数、重复和日期差异。
SELECT COUNT(*) AS records,
       COUNT(DISTINCT v.emp_no) AS people,
       (SELECT COUNT(*) FROM db_test_lab.employees) AS staff,
       SUM(v.from_date <> m.first_day OR v.to_date <> m.last_day) AS mismatches
FROM db_test_lab.current_dept_emp AS v
JOIN (
    SELECT emp_no, MAX(from_date) AS first_day, MAX(to_date) AS last_day
    FROM db_test_lab.dept_emp
    GROUP BY emp_no
) AS m ON m.emp_no = v.emp_no;
