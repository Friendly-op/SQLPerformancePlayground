-- ตัวอย่าง SQL Query สำหรับทดสอบ
-- เปลี่ยนชื่อ database ตามที่คุณใช้

USE [YourDatabaseName];
GO

-- ตัวอย่าง: Query ข้อมูลจากตาราง
SELECT TOP 10 
    *
FROM 
    [YourTableName]
ORDER BY 
    [YourColumnName] DESC;

-- ตัวอย่าง: ตรวจสอบประสิทธิภาพ
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT 
    *
FROM 
    [YourTableName]
WHERE 
    [YourColumnName] = 'YourValue';

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

