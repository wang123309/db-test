# db-test

用 MySQL 8 练习员工数据库设计。参考 [test_db](https://github.com/datacharmer/test_db)。

在 DataGrip 中打开 [schema/tables.sql](schema/tables.sql)，选择本机 MySQL 数据源，全选后按 Ctrl+Enter。

脚本在 db_test_lab 库中创建 employees 和 departments 两张表，不导入数据。重复执行会跳过已有表，不会修改已有表的结构。
