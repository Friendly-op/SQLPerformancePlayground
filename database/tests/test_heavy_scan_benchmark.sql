/* ============================================================
   TEST 5: HEAVY TABLE SCAN
============================================================ */
USE SqlPerformancePlayground;
GO
SET NOCOUNT ON;

DECLARE @Start DATETIME2, @End DATETIME2, @Ms FLOAT;

/* ------------------- LogData Indexed ------------------- */
SET @Start = SYSDATETIME();

SELECT TOP 100 *
FROM heavy.tbLogData
WHERE LogTimestamp >= DATEADD(DAY,-1,GETDATE());

SET @End = SYSDATETIME();
SET @Ms = DATEDIFF(MICROSECOND, @Start, @End) / 1000.0;

SELECT 'LogData_WithIndex' AS TestName, @Ms AS DurationMs,
       (SELECT SUM(total_logical_reads)
        FROM sys.dm_exec_query_stats WHERE last_execution_time >= @Start) AS LogicalReads,
       @@ROWCOUNT AS [RowCount];


/* ------------------- LogData Scan ------------------- */
SET @Start = SYSDATETIME();

SELECT TOP 100 *
FROM heavy.tbLogData WITH (INDEX(0))
WHERE LogTimestamp >= DATEADD(DAY,-1,GETDATE());

SET @End = SYSDATETIME();
SET @Ms = DATEDIFF(MICROSECOND, @Start, @End) / 1000.0;

SELECT 'LogData_NoneIndex' AS TestName, @Ms AS DurationMs,
       (SELECT SUM(total_logical_reads)
        FROM sys.dm_exec_query_stats WHERE last_execution_time >= @Start) AS LogicalReads,
       @@ROWCOUNT AS [RowCount];


/* ------------------- SensorData Indexed ------------------- */
SET @Start = SYSDATETIME();

SELECT TOP 100 *
FROM heavy.tbSensorData
WHERE DeviceID = 100;

SET @End = SYSDATETIME();
SET @Ms = DATEDIFF(MICROSECOND, @Start, @End) / 1000.0;

SELECT 'SensorData_WithIndex' AS TestName, @Ms AS DurationMs,
       (SELECT SUM(total_logical_reads)
        FROM sys.dm_exec_query_stats WHERE last_execution_time >= @Start) AS LogicalReads,
       @@ROWCOUNT AS [RowCount];


/* ------------------- SensorData Scan ------------------- */
SET @Start = SYSDATETIME();

SELECT TOP 100 *
FROM heavy.tbSensorData WITH (INDEX(0))
WHERE DeviceID = 100;

SET @End = SYSDATETIME();
SET @Ms = DATEDIFF(MICROSECOND, @Start, @End) / 1000.0;

SELECT 'SensorData_NoneIndex' AS TestName, @Ms AS DurationMs,
       (SELECT SUM(total_logical_reads)
        FROM sys.dm_exec_query_stats WHERE last_execution_time >= @Start) AS LogicalReads,
       @@ROWCOUNT AS [RowCount];
