/*============================================================
 File:        00_init_all.sql
 Purpose:     Run ALL seed scripts (first-time setup)
 Executor:    sqlcmd.exe
=============================================================*/

PRINT '-------------------------------------------';
PRINT '  SQL PERFORMANCE PLAYGROUND - DATA SEED    ';
PRINT '-------------------------------------------';
PRINT '';

-- Light Datasets
PRINT '▶ Running 01_seed_departments.sql';
:r .\01_seed_departments.sql
PRINT '✔ Completed 01_seed_departments.sql';
PRINT '';

PRINT '▶ Running 02_seed_employees.sql';
:r .\02_seed_employees.sql
PRINT '✔ Completed 02_seed_employees.sql';
PRINT '';

PRINT '▶ Running 03_seed_products.sql';
:r .\03_seed_products.sql
PRINT '✔ Completed 03_seed_products.sql';
PRINT '';

PRINT '▶ Running 04_seed_orders.sql';
:r .\04_seed_orders.sql
PRINT '✔ Completed 04_seed_orders.sql';
PRINT '';

PRINT '▶ Running 05_seed_orderdetails.sql';
:r .\05_seed_orderdetails.sql
PRINT '✔ Completed 05_seed_orderdetails.sql';
PRINT '';

PRINT '▶ Switching Recovery Model to SIMPLE...';
ALTER DATABASE SqlPerformancePlayground SET RECOVERY SIMPLE;
PRINT '✔ Recovery Model = SIMPLE';
PRINT '';

PRINT '▶ Running 06_seed_logdata.sql';
:r .\06_seed_logdata.sql
PRINT '✔ Completed 06_seed_logdata.sql';
PRINT '';

PRINT '▶ Running 07_seed_sensordata.sql';
:r .\07_seed_sensordata.sql
PRINT '✔ Completed 07_seed_sensordata.sql';
PRINT '';

PRINT '▶ Running 08_seed_salesfact.sql';
:r .\08_seed_salesfact.sql
PRINT '✔ Completed 08_seed_salesfact.sql';
PRINT '';

PRINT '▶ Switching Recovery Model back to FULL';
ALTER DATABASE SqlPerformancePlayground SET RECOVERY FULL;
PRINT '✔ Recovery Model = FULL';
PRINT '';

PRINT '-------------------------------------------';
PRINT '   ALL SEEDING COMPLETED SUCCESSFULLY ✔    ';
PRINT '-------------------------------------------';
GO
