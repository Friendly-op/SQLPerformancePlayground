/* ============================================================
   TEST 4: PARTITION ELIMINATION
============================================================ */
USE SqlPerformancePlayground;
GO
SET NOCOUNT ON;

DECLARE @Start DATETIME2, @End DATETIME2, @Ms FLOAT;

/* ------------------- Single Partition ------------------- */
SET @Start = SYSDATETIME();

SELECT SUM(Amount)
FROM heavy.tbSalesFact
WHERE SaleDate BETWEEN '2024-01-01' AND '2024-01-31';

SET @End = SYSDATETIME();
SET @Ms = DATEDIFF(MICROSECOND, @Start, @End) / 1000.0;

SELECT 'Partition_SingleMonth' AS TestName, @Ms AS DurationMs,
       (SELECT SUM(total_logical_reads)
        FROM sys.dm_exec_query_stats WHERE last_execution_time >= @Start) AS LogicalReads,
       @@ROWCOUNT AS [RowCount];


/* ------------------- Multi-Partition ------------------- */
SET @Start = SYSDATETIME();

SELECT SUM(Amount)
FROM heavy.tbSalesFact
WHERE SaleDate BETWEEN '2022-01-01' AND '2024-12-31';

SET @End = SYSDATETIME();
SET @Ms = DATEDIFF(MICROSECOND, @Start, @End) / 1000.0;

SELECT 'Partition_MultiYear' AS TestName, @Ms AS DurationMs,
       (SELECT SUM(total_logical_reads)
        FROM sys.dm_exec_query_stats WHERE last_execution_time >= @Start) AS LogicalReads,
       @@ROWCOUNT AS [RowCount];


/* ------------------- Full Table Scan ------------------- */
SET @Start = SYSDATETIME();

SELECT SUM(Amount)
FROM heavy.tbSalesFact WITH (INDEX(0)); --Ignor Index

SET @End = SYSDATETIME();
SET @Ms = DATEDIFF(MICROSECOND, @Start, @End) / 1000.0;

SELECT 'Partition_NoneIndex' AS TestName, @Ms AS DurationMs,
       (SELECT SUM(total_logical_reads)
        FROM sys.dm_exec_query_stats WHERE last_execution_time >= @Start) AS LogicalReads,
       @@ROWCOUNT AS [RowCount];
