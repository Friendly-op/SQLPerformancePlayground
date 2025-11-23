/* ============================================================
   TEST 1: INDEX VS NO INDEX (Benchmark Version)
   ============================================================ */
USE SqlPerformancePlayground;
GO

SET NOCOUNT ON;

/* -------- Helper Macro -------- */
DECLARE @StartTime DATETIME2, @EndTime DATETIME2, @DurationMs FLOAT;

/* ============================================================
   Test: Employees Filter With Index
============================================================ */
SET @StartTime = SYSDATETIME();

SELECT *  
FROM pg.tbEmployees  
WHERE DepartmentID = 10;

SET @EndTime = SYSDATETIME();
SET @DurationMs = DATEDIFF(MICROSECOND, @StartTime, @EndTime) / 1000.0;

SELECT 
    'Employees_Filter_WithIndex' AS TestName,
    @DurationMs AS DurationMs,
    (SELECT SUM(total_logical_reads) 
        FROM sys.dm_exec_query_stats 
        WHERE last_execution_time >= @StartTime) AS LogicalReads,
    @@ROWCOUNT AS [RowCount];


/* ============================================================
   Test: Employees Filter (Force Table Scan)
============================================================ */
SET @StartTime = SYSDATETIME();

SELECT *  
FROM pg.tbEmployees WITH (INDEX(0))--Ignore Index
WHERE DepartmentID = 10;

SET @EndTime = SYSDATETIME();
SET @DurationMs = DATEDIFF(MICROSECOND, @StartTime, @EndTime) / 1000.0;

SELECT 
    'Employees_Filter_NoneIndex' AS TestName,
    @DurationMs AS DurationMs,
    (SELECT SUM(total_logical_reads)
        FROM sys.dm_exec_query_stats 
        WHERE last_execution_time >= @StartTime) AS LogicalReads,
    @@ROWCOUNT AS [RowCount];
