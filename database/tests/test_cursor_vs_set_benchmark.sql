/* ============================================================
   TEST 3: CURSOR VS SET-BASED (Benchmark Version)
============================================================ */
USE SqlPerformancePlayground;
GO
SET NOCOUNT ON;

DECLARE @Start DATETIME2, @End DATETIME2, @Ms FLOAT;

/* ===================================================================
   CURSOR LOOP (Slow)
   หมายเหตุ: ไม่ SELECT ผลลัพธ์ออกมา เพื่อลด noise ของ benchmark
=================================================================== */
SET @Start = SYSDATETIME();

DECLARE @id INT, @dummy INT;

DECLARE cur CURSOR LOCAL FAST_FORWARD FOR
    SELECT EmployeeID FROM pg.tbEmployees;

OPEN cur;
FETCH NEXT FROM cur INTO @id;

WHILE @@FETCH_STATUS = 0
BEGIN
    -- งานจำลองแบบเงียบ
    SELECT @dummy = COUNT(*) 
    FROM pg.tbOrders 
    WHERE EmployeeID = @id;

    FETCH NEXT FROM cur INTO @id;
END

CLOSE cur;
DEALLOCATE cur;

SET @End = SYSDATETIME();
SET @Ms = DATEDIFF(MICROSECOND, @Start, @End) / 1000.0;

SELECT 
    'Cursor_Loop' AS TestName,
    @Ms AS DurationMs,
    NULL AS LogicalReads,
    NULL AS [RowCount];


/* ===================================================================
   SET-BASED (Fast)
=================================================================== */
SET @Start = SYSDATETIME();

SELECT EmployeeID, COUNT(*) AS OrderCount
FROM pg.tbOrders
GROUP BY EmployeeID;

SET @End = SYSDATETIME();
SET @Ms = DATEDIFF(MICROSECOND, @Start, @End) / 1000.0;

SELECT 
    'SetBased_GroupBy' AS TestName,
    @Ms AS DurationMs,
    (SELECT SUM(total_logical_reads)
        FROM sys.dm_exec_query_stats
        WHERE last_execution_time >= @Start) AS LogicalReads,
    @@ROWCOUNT AS [RowCount];
