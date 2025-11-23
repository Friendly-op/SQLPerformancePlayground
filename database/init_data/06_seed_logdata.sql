/*===========================================================
 File:       06_seed_logdata.sql
 Purpose:    Seed heavy.tbLogData (50,000,000 rows in batches)
===========================================================*/
USE SqlPerformancePlayground;
GO

SET NOCOUNT ON;

PRINT 'Deleting existing data from heavy.tbLogData...';
DELETE FROM heavy.tbLogData;

PRINT 'Inserting 50,000,000 rows into heavy.tbLogData in 50 batches of 1,000,000...';

DECLARE @i INT = 1;

WHILE @i <= 50
BEGIN
    PRINT CONCAT('  -> Batch ', @i, ' / 50 starting...');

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
    INSERT INTO heavy.tbLogData (LogTimestamp, UserID, ActionType, Device, Details)
    SELECT
        DATEADD(SECOND, -ABS(CHECKSUM(NEWID())) % 5000000, GETDATE()),
        (ABS(CHECKSUM(NEWID())) % 100000) + 1,
        CASE ABS(CHECKSUM(NEWID())) % 5
            WHEN 0 THEN 'Login'
            WHEN 1 THEN 'Logout'
            WHEN 2 THEN 'Update'
            WHEN 3 THEN 'Download'
            ELSE 'View'
        END,
        CASE ABS(CHECKSUM(NEWID())) % 4
            WHEN 0 THEN 'Windows'
            WHEN 1 THEN 'Mac'
            WHEN 2 THEN 'Android'
            ELSE 'iOS'
        END,
        CONCAT('Log detail - ', NEWID())
    FROM Numbers;

    PRINT CONCAT('  -> Batch ', @i, ' / 50 completed.');
    SET @i += 1;
END

PRINT '✔ Seed LogData (50,000,000 rows) completed.';
GO
