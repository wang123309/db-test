# db-test

## 在职员工年薪前十

[业务查询](queries/business.sql) 第四条使用 [工资联合索引](schema/top10_index.sql)。本机已建好，其他环境在导入后创建一次即可。

MySQL 8.0.46 本地实测。先运行 [原始计划](queries/top10_plan.sql) 和 [原查询计时](queries/top10_benchmark.sql)，建索引后运行 [优化计划和计时](queries/top10_optimized.sql)。计时需要 performance_schema 开启语句历史记录，整份脚本在同一连接执行。已建索引时重跑原查询不能复现建索引前的环境。

| 阶段 | 三次服务端耗时（ms，约） | 每次检查行数 |
| --- | --- | ---: |
| 建索引前 | 4486、4331、4334 | 3336598 |
| 仅建索引 | 12016、11453、9660 | 3096483 |
| 联合索引和工资表优先 | 3.865、1.997、1.962 | 40 |

中间组部分时间与另一条分析查询重叠，仅供诊断。原计划从任职表开始，处理 240124 个候选结果后排序。只加索引时仍有 Sort。最终用 JOIN_PREFIX(s) 让工资表先参与连接，按 s.salary DESC, s.emp_no 读取有效工资，找到十名在职员工后停止。结果与原查询一致。数据分布或 LIMIT 改变时应重新检查计划。

## 初始化

用 MySQL 8 练习员工数据库设计。参考 [test_db](https://github.com/datacharmer/test_db)。

在 DataGrip 中打开 [schema/tables.sql](schema/tables.sql)，选择本机 MySQL 数据源，全选后按 Ctrl+Enter。

脚本在 db_test_lab 库中创建六张表，不导入数据。重复执行会跳过已有表，不会修改已有表的结构。

- employees 和 departments 保存员工和部门信息。
- dept_emp 和 dept_manager 记录员工所属部门和经理任期。
- titles 和 salaries 记录职位和工资变化。

外键沿用原项目的 ON DELETE CASCADE。删除员工或部门时，关联的子表记录会一并删除。

运行 [schema/views.sql](schema/views.sql) 创建 current_dept_emp 视图并检查结果。每名员工取开始日期最晚的任职记录。同日开始时取结束日期最晚的一条，仍相同时取部门编号最小的一条。已离职员工也会保留。

## 校验原版数据

导入完成后，暂停写入，在 DataGrip 中打开 [tests/integrity.sql](tests/integrity.sql)，全选并按 Ctrl+Enter。脚本按[原项目](https://github.com/datacharmer/test_db/blob/master/test_employees_sha2.sql)的字段顺序和排序规则逐行计算 SHA-256，使用当前连接的临时表保存中间结果。

结果应有六行。row_check 检查行数，sha256_check 检查内容，两列都应为 PASS。如果只有内容检查失败，可在同一连接中对比 lab_expected 和 lab_actual 的 digest 字段。自己修改过示例数据后，结果也可能与原版不同。
