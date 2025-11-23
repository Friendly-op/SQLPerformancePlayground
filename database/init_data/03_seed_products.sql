/*===========================================================
 File:       03_seed_products.sql
 Purpose:    Seed pg.tbProducts (50,000 rows)
===========================================================*/
USE SqlPerformancePlayground;
GO

SET NOCOUNT ON;

PRINT 'Deleting existing data from pg.tbProducts...';
DELETE FROM pg.tbProducts;

PRINT 'Inserting 50,000 rows into pg.tbProducts...';

;WITH Digits AS (
    SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
    UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9
),
Numbers AS (
    SELECT TOP (50000)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
    FROM Digits a
    CROSS JOIN Digits b
    CROSS JOIN Digits c
    CROSS JOIN Digits d
    CROSS JOIN Digits e   -- 10^5 = 100,000 combinations, we only take 50,000
)
INSERT INTO pg.tbProducts (ProductName, Price, Category)
SELECT
    CONCAT('Product-', rn),
    (ABS(CHECKSUM(NEWID())) % 3000) + 50,
    CASE ABS(CHECKSUM(NEWID())) % 5
        WHEN 0 THEN 'Food'
        WHEN 1 THEN 'Tech'
        WHEN 2 THEN 'Office'
        WHEN 3 THEN 'Home'
        ELSE 'Other'
    END
FROM Numbers;

PRINT '✔ Seed Products (50,000 rows) completed.';
GO
