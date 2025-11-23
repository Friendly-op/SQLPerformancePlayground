/*===========================================================
 File:       05_seed_orderdetails.sql
 Purpose:    Seed pg.tbOrderDetails (5,000,000 rows)
===========================================================*/
USE SqlPerformancePlayground;
GO

SET NOCOUNT ON;

PRINT 'Deleting existing data from pg.tbOrderDetails...';
DELETE FROM pg.tbOrderDetails;

PRINT 'Inserting 5,000,000 rows into pg.tbOrderDetails...';

;WITH Digits AS (
    SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
    UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9
),
Numbers AS (
    SELECT TOP (5000000)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
    FROM Digits a
    CROSS JOIN Digits b
    CROSS JOIN Digits c
    CROSS JOIN Digits d
    CROSS JOIN Digits e
    CROSS JOIN Digits f
    CROSS JOIN Digits g   -- 10^7 = 10,000,000 combinations, we take 5,000,000
)
INSERT INTO pg.tbOrderDetails (OrderID, ProductID, Quantity, Price)
SELECT
    (ABS(CHECKSUM(NEWID())) % 1000000) + 1, -- 1..1,000,000
    (ABS(CHECKSUM(NEWID())) % 50000) + 1,   -- 1..50,000
    (ABS(CHECKSUM(NEWID())) % 5) + 1,
    (ABS(CHECKSUM(NEWID())) % 300) + 20
FROM Numbers;

PRINT '✔ Seed OrderDetails (5,000,000 rows) completed.';
GO
