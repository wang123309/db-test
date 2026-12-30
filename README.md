# db-test · MySQL 员工数据库实战

从一份员工历史数据出发，完成建表、导入、内容校验和四个业务查询。最后用同一份数据对照执行计划，观察为什么只建索引仍可能让年薪前十查询变慢。

**MySQL 8.0.46 实测** · 6 张表 · 3,919,015 条记录 · 1 个视图 · 12 项数据校验

[快速开始](#快速开始) · [数据模型](#数据模型) · [业务查询](#业务查询) · [性能实验](docs/performance.md)

## 快速开始

准备 MySQL 8.0.46 服务端和 `mysql` 命令行客户端。使用可在本地练习库建表、写入、创建视图和临时表的账号。性能实验还需要建索引和读取 Performance Schema 的权限。

### 1. 准备两个同级目录

本仓库不包含原始数据。克隆下面两个仓库，第二个目录名需要与导入脚本一致。已有目录可以直接复用。

```sh
git clone https://github.com/wang123309/db-test.git
git clone --depth 1 https://github.com/datacharmer/test_db.git test_db-master
cd db-test
mysql --default-character-set=utf8mb4 -u root -p
```

将 `root` 换成你的本地账号。若 Windows 提示找不到 mysql，可在 PowerShell 中用客户端完整路径启动。

```powershell
& "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" --default-character-set=utf8mb4 -u root -p
```

### 2. 建表并导入

在项目根目录启动的 `mysql>` 提示符中逐行运行。先执行 [建表脚本](schema/tables.sql) 和 [行数检查](tests/row_counts.sql)。

```sql
SOURCE schema/tables.sql
SOURCE tests/row_counts.sql
```

**只有六张表的 actual_rows 全为 0 时才执行下一行。** [导入脚本](load_data.sql) 按外键依赖顺序读取八个 dump 文件，最后自动统计行数。已有完整数据时跳到第 3 步。若只有部分数据，先排查报错，避免重复插入。

```sql
SOURCE load_data.sql
```

`SOURCE` 由 mysql 客户端解释，文件路径相对客户端启动目录。找不到文件时先检查 `../test_db-master/load_employees.dump` 是否存在。无需执行上游的 employees.sql，它会删除同名的 employees 数据库。

### 3. 创建视图并验证

```sql
SOURCE schema/views.sql
SOURCE tests/integrity.sql
```

这一步也可在 DataGrip 中选择本机 MySQL 连接，依次打开两个文件，每个文件全选并按 **Ctrl+Enter**。校验期间暂停写入。

- [视图检查](schema/views.sql) 应返回 300,024 条记录、300,024 个不同工号、300,024 名员工，日期不匹配数为 0。
- [完整性校验](tests/integrity.sql) 应返回六行，每行的 `row_check` 和 `sha256_check` 都为 `PASS`。行数相同仍可能有字段被改动，因此还按原版顺序逐行计算 SHA-256。
- 若内容检查失败，在同一连接查看临时表 `lab_expected` 与 `lab_actual`。脚本沿用上游的表达式内变量赋值，MySQL 8.0 可能提示弃用。更换版本时应重新核验。

## 数据模型

```mermaid
erDiagram
    employees ||--o{ dept_emp : "任职"
    departments ||--o{ dept_emp : "归属"
    employees ||--o{ dept_manager : "担任经理"
    departments ||--o{ dept_manager : "经理任期"
    employees ||--o{ titles : "职位变化"
    employees ||--o{ salaries : "工资变化"
```

| 表 | 一行代表什么 | 原版行数 |
| --- | --- | ---: |
| employees | 一名员工 | 300,024 |
| departments | 一个部门 | 9 |
| dept_emp | 一名员工在一个部门的任职 | 331,603 |
| dept_manager | 一名员工管理一个部门的任期 | 24 |
| titles | 一段职位记录 | 443,308 |
| salaries | 一段工资记录 | 2,844,047 |

任期包含开始日，不包含结束日。`9999-01-01` 表示样本截止时仍有效。视图 `current_dept_emp` 用 `ROW_NUMBER()` 保留每个人最近的任职，包括已经离职的人。统计在职人数还需要过滤结束日期。

沿用原版设计，两个部门关系表均以员工和部门编号为联合主键，同一个人回到同一部门的多段任期无法分别保存。外键使用级联删除，删除员工或部门也会删除关联记录。

## 业务查询

在 DataGrip 打开 [queries/business.sql](queries/business.sql)，选中一条完整语句，按 **Ctrl+Enter**。下面是未修改的样本数据对应的结果。

| 问题 | 核对结果 |
| --- | --- |
| 哪个部门在职人数最多？ | 开发部 61,386 人，全公司 240,124 人 |
| 哪个部门年薪总额最高？平均年薪最高呢？ | 开发部总额 4,153,249,050，销售部平均 88,852.97 |
| 10010 号员工何时调岗？ | 2000-06-26 从生产部调入质量管理部 |
| 在职员工中谁的年薪最高？ | 工号 43624，销售部，年薪 158,220 |

第四条使用工资表优先的优化方案。要复现从约 4.33 秒到约 2 毫秒的本地实验，请先按[性能实验步骤](docs/performance.md)采集基线，再创建索引。直接查榜单时，已有索引无需重复创建。

## 来源与改动

示例数据、表结构和校验基准来自 [datacharmer/test_db](https://github.com/datacharmer/test_db)，上游 README 标注 [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/)。本项目将练习库改为 `db_test_lab`，分离建表和导入脚本，用单个窗口函数视图获取最近任职，改用临时表校验，并增加业务查询和性能实验。示例人员及薪资均为模拟数据。
