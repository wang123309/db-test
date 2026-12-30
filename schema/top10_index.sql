-- 只需创建一次。先定位有效工资，再按年薪降序、工号升序读取。
CREATE INDEX idx_salary_top10
    ON db_test_lab.salaries (to_date, salary DESC, emp_no);
