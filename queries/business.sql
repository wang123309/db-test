-- 示例库用 9999-01-01 表示尚未结束。这里的“在职”指样本最后时点。
-- 在 DataGrip 中选中一条完整语句，按 Ctrl+Enter 运行。

-- 1. 人事部：哪个部门在职人数最多？
-- 先过滤已结束的任职，再按部门分组。最新任职也可能已经结束。
SELECT d.dept_name AS department, COUNT(*) AS headcount
FROM db_test_lab.current_dept_emp AS c
JOIN db_test_lab.departments AS d ON d.dept_no = c.dept_no
WHERE c.to_date = '9999-01-01'
GROUP BY d.dept_no, d.dept_name
ORDER BY headcount DESC, d.dept_no;

-- 2. 财务部：哪个部门年薪总额最高？哪个部门平均年薪最高？
-- 工资也有历史记录。只保留当前工资，避免把过去的工资一起累加。
-- LEFT JOIN 保留缺少工资的在职员工，比较两列人数可发现缺口。
SELECT d.dept_name AS department,
       COUNT(*) AS staff,
       COUNT(s.salary) AS paid,
       SUM(s.salary) AS payroll,
       ROUND(AVG(s.salary), 2) AS avg_salary
FROM db_test_lab.dept_emp AS c
JOIN db_test_lab.departments AS d ON d.dept_no = c.dept_no
LEFT JOIN db_test_lab.salaries AS s
       ON s.emp_no = c.emp_no AND s.to_date = '9999-01-01'
WHERE c.to_date = '9999-01-01'
GROUP BY d.dept_no, d.dept_name
ORDER BY payroll DESC, d.dept_no;

-- 3. 人事部：10010 号员工从哪个部门调来？哪天生效？
-- 查历史必须回到 dept_emp。任期包含开始日，不包含结束日。
SELECT h.emp_no, d.dept_name AS department, h.from_date, h.to_date
FROM db_test_lab.dept_emp AS h
JOIN db_test_lab.departments AS d ON d.dept_no = h.dept_no
WHERE h.emp_no = 10010
ORDER BY h.from_date, h.dept_no;

-- 4. 人才激励：当前年薪最高的 10 名在职员工。
-- 任职与工资都必须有效。年薪相同时按工号升序，保证排名稳定。
-- 配合 schema/top10_index.sql，先按工资索引读取，再核对任职状态。
SELECT /*+ JOIN_PREFIX(s) */ e.emp_no, e.first_name, e.last_name, d.dept_name, s.salary
FROM db_test_lab.employees AS e
JOIN db_test_lab.dept_emp AS de ON de.emp_no = e.emp_no
JOIN db_test_lab.departments AS d ON d.dept_no = de.dept_no
JOIN db_test_lab.salaries AS s ON s.emp_no = e.emp_no
WHERE de.to_date = '9999-01-01'
  AND s.to_date = '9999-01-01'
ORDER BY s.salary DESC, s.emp_no
LIMIT 10;
