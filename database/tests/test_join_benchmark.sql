/* ============================================================
   TEST 2: JOIN PERFORMANCE (Benchmark Version)
   ============================================================ */
USE SqlPerformancePlayground;
GO

SET NOCOUNT ON;
DECLARE @Start DATETIME2, @End DATETIME2, @Ms FLOAT;

/* ====================== JOIN with Index ====================== */
SET @Start = SYSDATETIME();

SELECT o.OrderID, o.OrderDate, e.FirstName, e.LastName
FROM pg.tbOrders o
JOIN pg.tbEmployees e ON e.EmployeeID = o.EmployeeID
WHERE o.OrderDate > '2023-01-01';

SET @End = SYSDATETIME();
SET @Ms = DATEDIFF(MICROSECOND, @Start, @End) / 1000.0;

SELECT 'Join_WithIndex' AS TestName, @Ms AS DurationMs,
       (SELECT SUM(total_logical_reads)
        FROM sys.dm_exec_query_stats WHERE last_execution_time >= @Start) AS LogicalReads,
       @@ROWCOUNT AS [RowCount];


/* ====================== JOIN Force Scan ====================== */
SET @Start = SYSDATETIME();

SELECT o.OrderID, o.OrderDate, e.FirstName, e.LastName
FROM pg.tbOrders o WITH (INDEX(0))
JOIN pg.tbEmployees e WITH (INDEX(0))
    ON e.EmployeeID = o.EmployeeID
WHERE o.OrderDate > '2023-01-01';

SET @End = SYSDATETIME();
SET @Ms = DATEDIFF(MICROSECOND, @Start, @End) / 1000.0;

SELECT 'Join_NoneIndex' AS TestName, @Ms AS DurationMs,
       (SELECT SUM(total_logical_reads)
        FROM sys.dm_exec_query_stats WHERE last_execution_time >= @Start) AS LogicalReads,
       @@ROWCOUNT AS [RowCount];


/* ====================== APPLY Test ====================== */
SET @Start = SYSDATETIME();

SELECT e.EmployeeID,
       x.OrderID, x.OrderDate
FROM pg.tbEmployees e
CROSS APPLY (
    SELECT TOP 1 OrderID, OrderDate
    FROM pg.tbOrders o
    WHERE o.EmployeeID = e.EmployeeID
    ORDER BY OrderDate DESC
) x;

SET @End = SYSDATETIME();
SET @Ms = DATEDIFF(MICROSECOND, @Start, @End) / 1000.0;

SELECT 'CrossApply_LatestOrder' AS TestName, @Ms AS DurationMs,
       (SELECT SUM(total_logical_reads)
        FROM sys.dm_exec_query_stats WHERE last_execution_time >= @Start) AS LogicalReads,
       @@ROWCOUNT AS [RowCount];
