/*===========================================================
 File:       04_create_indexes.sql
 Purpose:    Create optimized nonclustered indexes for
             SQL Performance Playground (read-heavy)
 Note:       Run AFTER all tables + seed data are created
===========================================================*/

USE SqlPerformancePlayground;
GO

/*****************************************************************
 * 1) pg.tbDepartments
 *    - Table เล็กมาก ใช้เป็น Dimension
 *    - ส่วนใหญ่ถูก JOIN ด้วย DepartmentID (PK)
 *    - เพิ่ม Index ตามชื่อ (ค้นหาจากชื่อแผนก)
 *****************************************************************/
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes 
    WHERE name = 'IX_tbDepartments_DepartmentName'
      AND object_id = OBJECT_ID('pg.tbDepartments')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_tbDepartments_DepartmentName
        ON pg.tbDepartments(DepartmentName);
    -- จุดน่าสนใจ:
    -- Index นี้เหมาะสำหรับ query ที่ search ด้วยชื่อแผนก
    -- เช่น WHERE DepartmentName = 'IT'
END
GO


/*****************************************************************
 * 2) pg.tbEmployees
 *    Use case:
 *      - JOIN กับ tbDepartments ตาม DepartmentID
 *      - Filter ตาม Department, Salary range, HireDate range
 *      - Search ตามชื่อพนักงาน
 *****************************************************************/

-- 2.1 Covering index สำหรับ JOIN + Aggregate ตาม Department
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes 
    WHERE name = 'IX_tbEmployees_Department_Agg'
      AND object_id = OBJECT_ID('pg.tbEmployees')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_tbEmployees_Department_Agg
        ON pg.tbEmployees(DepartmentID)
        INCLUDE (Salary, HireDate, FirstName, LastName);
    -- จุดน่าสนใจ:
    -- - ใส่ DepartmentID ใน key เพื่อให้ Group/Filter เร็ว
    -- - ใส่ Salary, HireDate, FirstName, LastName ใน INCLUDE
    --   เพื่อให้ query ที่ select คอลัมน์เหล่านี้ "ไม่ต้องกลับไปที่ Clustered Index"
END
GO

-- 2.2 Index สำหรับ search ตามชื่อ (นามสกุล + ชื่อ)
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes 
    WHERE name = 'IX_tbEmployees_LastName_FirstName'
      AND object_id = OBJECT_ID('pg.tbEmployees')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_tbEmployees_LastName_FirstName
        ON pg.tbEmployees(LastName, FirstName);
    -- ใช้กับ query ประเภท:
    -- WHERE LastName = 'Name10' AND FirstName = 'Name10'
END
GO


/*****************************************************************
 * 3) pg.tbProducts
 *    Use case:
 *      - JOIN ตาม ProductID
 *      - Filter ตาม Category, Price range
 *****************************************************************/

-- 3.1 Index ตาม Category + Price (เหมาะกับรายงานสรุปตามหมวด)
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes 
    WHERE name = 'IX_tbProducts_Category_Price'
      AND object_id = OBJECT_ID('pg.tbProducts')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_tbProducts_Category_Price
        ON pg.tbProducts(Category, Price)
        INCLUDE (ProductName);
    -- จุดน่าสนใจ:
    -- - Composite key (Category, Price) ช่วยทั้ง filter และ ORDER BY
    -- - INCLUDE ProductName ให้ select product list ได้จาก index ตัวเดียว
END
GO


/*****************************************************************
 * 4) pg.tbOrders
 *    Use case:
 *      - JOIN กับ tbEmployees ตาม EmployeeID
 *      - Filter ตาม OrderDate, Region
 *****************************************************************/

-- 4.1 Composite index สำหรับ JOIN + Filter วันที่
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes 
    WHERE name = 'IX_tbOrders_Employee_OrderDate'
      AND object_id = OBJECT_ID('pg.tbOrders')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_tbOrders_Employee_OrderDate
        ON pg.tbOrders(EmployeeID, OrderDate)
        INCLUDE (Region);
    -- เหมาะกับ query:
    -- WHERE EmployeeID = @EmpId
    --   AND OrderDate BETWEEN @From AND @To
    -- SELECT Region ด้วย โดยไม่ต้องกลับไป Clustered Index
END
GO

-- 4.2 Index สำหรับ report ตามวันที่ + region (ไม่เจาะตามพนักงาน)
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes 
    WHERE name = 'IX_tbOrders_OrderDate_Region'
      AND object_id = OBJECT_ID('pg.tbOrders')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_tbOrders_OrderDate_Region
        ON pg.tbOrders(OrderDate, Region);
    -- ใช้กับรายงานยอดขายต่อวัน/ต่อ region
END
GO


/*****************************************************************
 * 5) pg.tbOrderDetails
 *    Use case:
 *      - JOIN กับ tbOrders ตาม OrderID
 *      - JOIN กับ tbProducts ตาม ProductID
 *      - Aggregate ตาม Product (ยอดขายต่อสินค้า)
 *****************************************************************/

-- 5.1 Covering index สำหรับ JOIN จาก Orders -> OrderDetails
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes 
    WHERE name = 'IX_tbOrderDetails_OrderID_Cover'
      AND object_id = OBJECT_ID('pg.tbOrderDetails')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_tbOrderDetails_OrderID_Cover
        ON pg.tbOrderDetails(OrderID)
        INCLUDE (ProductID, Quantity, Price);
    -- จุดน่าสนใจ:
    -- - Query ที่ JOIN จาก tbOrders แล้ว SELECT ProductID, Quantity, Price
    --   จะอ่านข้อมูลครบจาก index นี้ index เดียว
END
GO

-- 5.2 Covering index สำหรับ Aggregate ตาม Product
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes 
    WHERE name = 'IX_tbOrderDetails_ProductID_Agg'
      AND object_id = OBJECT_ID('pg.tbOrderDetails')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_tbOrderDetails_ProductID_Agg
        ON pg.tbOrderDetails(ProductID)
        INCLUDE (Quantity, Price, OrderID);
    -- เหมาะกับ query:
    -- SELECT ProductID, SUM(Quantity), SUM(Quantity*Price) ...
    -- GROUP BY ProductID
END
GO


/*****************************************************************
 * 6) heavy.tbLogData
 *    Use case:
 *      - Filter ตามช่วงเวลา (LogTimestamp range)
 *      - Filter ตาม UserID + Time
 *      - Filter ตาม ActionType / Device
 *****************************************************************/

-- 6.1 Covering index หลักตามเวลา
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes 
    WHERE name = 'IX_tbLogData_Timestamp_Cover'
      AND object_id = OBJECT_ID('heavy.tbLogData')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_tbLogData_Timestamp_Cover
        ON heavy.tbLogData(LogTimestamp)
        INCLUDE (UserID, ActionType, Device);
    -- จุดน่าสนใจ:
    -- - Big table (50M rows) ควรมี index ที่สอดคล้องกับการ filter หลัก (Time)
    -- - ใส่ INCLUDE เพื่อให้ query ทั่วไปอ่านข้อมูลจาก index อย่างเดียว
END
GO

-- 6.2 Index สำหรับวิเคราะห์ตาม UserID + เวลา
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes 
    WHERE name = 'IX_tbLogData_UserID_Timestamp'
      AND object_id = OBJECT_ID('heavy.tbLogData')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_tbLogData_UserID_Timestamp
        ON heavy.tbLogData(UserID, LogTimestamp);
    -- เหมาะกับ query:
    -- WHERE UserID = @UserId AND LogTimestamp BETWEEN @From AND @To
END
GO


/*****************************************************************
 * 7) heavy.tbSensorData
 *    Use case:
 *      - Time series: filter ตาม RecordedAt range
 *      - วิเคราะห์ต่อ DeviceID + เวลา
 *****************************************************************/

-- 7.1 Index หลักตามเวลา (time-series)
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes 
    WHERE name = 'IX_tbSensorData_RecordedAt_Cover'
      AND object_id = OBJECT_ID('heavy.tbSensorData')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_tbSensorData_RecordedAt_Cover
        ON heavy.tbSensorData(RecordedAt)
        INCLUDE (DeviceID, Temperature, Humidity, Pressure);
    -- ช่วย query ที่ดูค่าทุก sensor ในช่วงเวลาที่กำหนด
END
GO

-- 7.2 Index ตาม DeviceID + Time (drill-down per device)
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes 
    WHERE name = 'IX_tbSensorData_DeviceID_RecordedAt'
      AND object_id = OBJECT_ID('heavy.tbSensorData')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_tbSensorData_DeviceID_RecordedAt
        ON heavy.tbSensorData(DeviceID, RecordedAt);
    -- ใช้กับ query:
    -- WHERE DeviceID = @DeviceId AND RecordedAt BETWEEN @From AND @To
END
GO


/*****************************************************************
 * 8) heavy.tbSalesFact (Partitioned)
 *    Use case:
 *      - Fact table ขนาด 100M rows แบ่ง partition ตาม SaleDate
 *      - รายงานยอดขายตามวันที่ / region / product
 *****************************************************************/

-- 8.1 Index หลักตามวันที่ + region (report แยกภาค/ช่วงเวลา)
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes 
    WHERE name = 'IX_tbSalesFact_SaleDate_Region'
      AND object_id = OBJECT_ID('heavy.tbSalesFact')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_tbSalesFact_SaleDate_Region
        ON heavy.tbSalesFact(SaleDate, Region)
        ON ps_tbSalesFact(SaleDate);
    -- จุดน่าสนใจ:
    -- - ระบุ ON ps_tbSalesFact(SaleDate) เพื่อให้ index นี้ partitioned ตาม table
    -- - ใช้กับ query รายงานยอดขายรายภาค/รายวัน
END
GO

-- 8.2 Index ตาม ProductID + วันที่ (ยอดขายตามสินค้า)
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes 
    WHERE name = 'IX_tbSalesFact_ProductID_SaleDate'
      AND object_id = OBJECT_ID('heavy.tbSalesFact')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_tbSalesFact_ProductID_SaleDate
        ON heavy.tbSalesFact(ProductID, SaleDate)
        INCLUDE (Quantity, Amount, Region)
        ON ps_tbSalesFact(SaleDate);
    -- Query ตัวอย่าง:
    -- SELECT ProductID, SUM(Quantity), SUM(Amount)
    -- FROM heavy.tbSalesFact
    -- WHERE SaleDate BETWEEN @From AND @To
    -- GROUP BY ProductID
END
GO

PRINT '✔ All optimized indexes created (or already existed).';
GO
