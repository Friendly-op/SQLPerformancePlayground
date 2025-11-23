/*===========================================================
 File:       07_seed_sensordata.sql
 Purpose:    Seed heavy.tbSensorData (30,000,000 rows in batches)
===========================================================*/
USE SqlPerformancePlayground;
GO

SET NOCOUNT ON;

PRINT 'Deleting existing data from heavy.tbSensorData...';
DELETE FROM heavy.tbSensorData;

PRINT 'Inserting 30,000,000 rows into heavy.tbSensorData in 30 batches of 1,000,000...';

DECLARE @i INT = 1;

WHILE @i <= 30
BEGIN
    PRINT CONCAT('  -> Batch ', @i, ' / 30 starting...');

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
    INSERT INTO heavy.tbSensorData (DeviceID, RecordedAt, Temperature, Humidity, Pressure)
    SELECT
        (ABS(CHECKSUM(NEWID())) % 5000) + 1,
        DATEADD(SECOND, -ABS(CHECKSUM(NEWID())) % 2000000, GETDATE()),
        (RAND(CHECKSUM(NEWID())) * 50.0),
        (RAND(CHECKSUM(NEWID())) * 100.0),
        (RAND(CHECKSUM(NEWID())) * 1000.0)
    FROM Numbers;

    PRINT CONCAT('  -> Batch ', @i, ' / 30 completed.');
    SET @i += 1;
END

PRINT '✔ Seed SensorData (30,000,000 rows) completed.';
GO
