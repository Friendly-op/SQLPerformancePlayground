/*===========================================================
 File:       08_seed_salesfact.sql
 Purpose:    Seed heavy.tbSalesFact (100,000,000 rows in batches)
===========================================================*/
USE SqlPerformancePlayground;
GO

SET NOCOUNT ON;

PRINT 'Deleting existing data from heavy.tbSalesFact...';
DELETE FROM heavy.tbSalesFact;

PRINT 'Inserting 100,000,000 rows into heavy.tbSalesFact in 100 batches of 1,000,000...';

DECLARE @i INT = 1;

WHILE @i <= 100
BEGIN
    PRINT CONCAT('  -> Batch ', @i, ' / 100 starting...');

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
    INSERT INTO heavy.tbSalesFact (SaleDate, ProductID, Quantity, Amount, Region)
    SELECT
        DATEADD(DAY, -ABS(CHECKSUM(NEWID())) % 1500, GETDATE()),
        (ABS(CHECKSUM(NEWID())) % 50000) + 1,
        (ABS(CHECKSUM(NEWID())) % 10) + 1,
        (ABS(CHECKSUM(NEWID())) % 2000) + 50,
        CASE ABS(CHECKSUM(NEWID())) % 5
            WHEN 0 THEN 'North'
            WHEN 1 THEN 'East'
            WHEN 2 THEN 'South'
            WHEN 3 THEN 'West'
            ELSE 'Central'
        END
    FROM Numbers;

    PRINT CONCAT('  -> Batch ', @i, ' / 100 completed.');
    SET @i += 1;
END

PRINT '✔ Seed SalesFact (100,000,000 rows) completed.';
GO
