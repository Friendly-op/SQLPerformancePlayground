/*===========================================================
 File:       02_seed_employees.sql
 Purpose:    Seed pg.tbEmployees (100,000 rows)
===========================================================*/
USE SqlPerformancePlayground;
GO

SET NOCOUNT ON;

PRINT 'Deleting existing data from pg.tbEmployees...';
DELETE FROM pg.tbEmployees;

PRINT 'Inserting 100,000 rows into pg.tbEmployees...';

;WITH Digits AS (
    SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
    UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9
),
Numbers AS (
    SELECT TOP (100000)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
    FROM Digits a
    CROSS JOIN Digits b
    CROSS JOIN Digits c
    CROSS JOIN Digits d
    CROSS JOIN Digits e   -- 10^5 = 100,000 combinations
)
INSERT INTO pg.tbEmployees (FirstName, LastName, HireDate, Salary, DepartmentID)
SELECT
    CONCAT('Name', rn),
    CONCAT('Last', rn),
    DATEADD(DAY, -ABS(CHECKSUM(NEWID())) % 2000, GETDATE()),
    (ABS(CHECKSUM(NEWID())) % 40000) + 15000,
    (ABS(CHECKSUM(NEWID())) % 10) + 1
FROM Numbers;

PRINT '✔ Seed Employees (100,000 rows) completed.';
GO
