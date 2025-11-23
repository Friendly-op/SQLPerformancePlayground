/*============================================================
 File:        00_init_all.sql
 Location:    database/init_data/
 Purpose:     Run all initial seed scripts for first-time setup
 Usage:       - เปิดไฟล์นี้ใน SSMS / Azure Data Studio
              - เปิดโหมด SQLCMD (SSMS: Query > SQLCMD Mode)
              - กด Run ครั้งเดียว
=============================================================*/

PRINT '-------------------------------------------';
PRINT ' START INITIAL DATABASE SEEDING (PLAYGROUND)';
PRINT '-------------------------------------------';
PRINT '';

------------------------------------------------------------
-- ตรวจสอบว่ามี Database หรือยัง
------------------------------------------------------------
IF DB_ID('SqlPerformancePlayground') IS NULL
BEGIN
    PRINT '❌ Database [SqlPerformancePlayground] ไม่พบ กรุณารัน 01_create_database.sql และ 02_create_schema.sql ก่อน';
    RETURN;
END
ELSE
BEGIN
    PRINT '✔ Database [SqlPerformancePlayground] พบแล้ว เริ่ม Seed ข้อมูล...';
END
PRINT '';

USE SqlPerformancePlayground;
GO

------------------------------------------------------------
-- LIGHT DATASETS
------------------------------------------------------------
PRINT '-------------------------------------------';
PRINT ' SEED LIGHT DATASETS (Departments, Employees, Products, Orders)';
PRINT '-------------------------------------------';

-- 01. Departments
PRINT '▶ Running 01_seed_departments.sql ...';
:r .\01_seed_departments.sql
PRINT '✅ Completed 01_seed_departments.sql';
PRINT '';

-- 02. Employees (100K)
PRINT '▶ Running 02_seed_employees.sql ...';
:r .\02_seed_employees.sql
PRINT '✅ Completed 02_seed_employees.sql';
PRINT '';

-- 03. Products (50K)
PRINT '▶ Running 03_seed_products.sql ...';
:r .\03_seed_products.sql
PRINT '✅ Completed 03_seed_products.sql';
PRINT '';

-- 04. Orders (1M)
PRINT '▶ Running 04_seed_orders.sql ...';
:r .\04_seed_orders.sql
PRINT '✅ Completed 04_seed_orders.sql';
PRINT '';

-- 05. OrderDetails (5M)
PRINT '▶ Running 05_seed_orderdetails.sql ...';
:r .\05_seed_orderdetails.sql
PRINT '✅ Completed 05_seed_orderdetails.sql';
PRINT '';

------------------------------------------------------------
-- HEAVY DATASETS
------------------------------------------------------------
PRINT '-------------------------------------------';
PRINT ' SEED HEAVY DATASETS (LogData 50M, SensorData 30M, SalesFact 100M)';
PRINT '-------------------------------------------';

PRINT '▶ Switching Recovery Model to SIMPLE สำหรับงาน Insert ปริมาณมาก...';
ALTER DATABASE SqlPerformancePlayground SET RECOVERY SIMPLE;
PRINT '✅ Recovery Model = SIMPLE';
PRINT '';

-- 06. LogData (50M)
PRINT '▶ Running 06_seed_logdata.sql ... (50M rows, อาจใช้เวลานาน)';
:r .\06_seed_logdata.sql
PRINT '✅ Completed 06_seed_logdata.sql';
PRINT '';

-- 07. SensorData (30M)
PRINT '▶ Running 07_seed_sensordata.sql ... (30M rows)';
:r .\07_seed_sensordata.sql
PRINT '✅ Completed 07_seed_sensordata.sql';
PRINT '';

-- 08. SalesFact (100M, partitioned)
PRINT '▶ Running 08_seed_salesfact.sql ... (100M rows)';
:r .\08_seed_salesfact.sql
PRINT '✅ Completed 08_seed_salesfact.sql';
PRINT '';

PRINT '▶ Switching Recovery Model back to FULL...';
ALTER DATABASE SqlPerformancePlayground SET RECOVERY FULL;
PRINT '✅ Recovery Model = FULL';
PRINT '';

PRINT '-------------------------------------------';
PRINT '   ALL INITIAL DATA SEEDING COMPLETED ✔    ';
PRINT '-------------------------------------------';
GO


