/*===========================================================
 File:       04_seed_orders.sql
 Purpose:    Seed pg.tbOrders (1,000,000 rows)
===========================================================*/
USE SqlPerformancePlayground;
GO

SET NOCOUNT ON;

PRINT 'Deleting existing data from pg.tbOrders...';
DELETE FROM pg.tbOrders;

PRINT 'Inserting 1,000,000 rows into pg.tbOrders...';

;WITH Digits AS (
    SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
    UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9
),
Numbers AS (
    SELECT TOP (1000000)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
    FROM Digits a
    CROSS JOIN Digits b
    CROSS JOIN Digits c
    CROSS JOIN Digits d
    CROSS JOIN Digits e
    CROSS JOIN Digits f   -- 10^6 = 1,000,000 combinations
)
INSERT INTO pg.tbOrders (EmployeeID, OrderDate, Region)
SELECT
    (ABS(CHECKSUM(NEWID())) % 100000) + 1, -- 1..100000
    DATEADD(DAY, -ABS(CHECKSUM(NEWID())) % 3650, GETDATE()),
    CASE ABS(CHECKSUM(NEWID())) % 5
        WHEN 0 THEN 'North'
        WHEN 1 THEN 'East'
        WHEN 2 THEN 'South'
        WHEN 3 THEN 'West'
        ELSE 'Central'
    END
FROM Numbers;

PRINT '✔ Seed Orders (1,000,000 rows) completed.';
GO
