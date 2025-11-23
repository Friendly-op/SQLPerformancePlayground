/*===========================================================
 HEAVY DATASET (NEW NAMING)
===========================================================*/

-- Log Data (50M)
CREATE TABLE heavy.tbLogData (
    LogID BIGINT IDENTITY(1,1) PRIMARY KEY,
    LogTimestamp DATETIME2 NOT NULL,
    UserID INT,
    ActionType VARCHAR(50),
    Device VARCHAR(50),
    Details VARCHAR(4000),
    INDEX IX_tbLogData_Timestamp (LogTimestamp)
);
GO

-- Sensor Data (30M)
CREATE TABLE heavy.tbSensorData (
    SensorID BIGINT IDENTITY(1,1) PRIMARY KEY,
    DeviceID INT,
    RecordedAt DATETIME2,
    Temperature FLOAT,
    Humidity FLOAT,
    Pressure FLOAT,
    INDEX IX_tbSensorData_RecordedAt (RecordedAt)
);
GO

-- Partition Function
IF NOT EXISTS (SELECT * FROM sys.partition_functions WHERE name = 'pf_tbSalesFact')
    CREATE PARTITION FUNCTION pf_tbSalesFact (DATE)
        AS RANGE RIGHT FOR VALUES (
            '2021-01-01', '2022-01-01', '2023-01-01',
            '2024-01-01', '2025-01-01'
        );
GO

-- Partition Scheme
IF NOT EXISTS (SELECT * FROM sys.partition_schemes WHERE name = 'ps_tbSalesFact')
    CREATE PARTITION SCHEME ps_tbSalesFact
        AS PARTITION pf_tbSalesFact
        ALL TO ([PRIMARY]);
GO

-- SalesFact (100M rows)
CREATE TABLE heavy.tbSalesFact (
    SalesID BIGINT IDENTITY(1,1),
    SaleDate DATE NOT NULL,
    ProductID BIGINT,
    Quantity INT,
    Amount DECIMAL(12,2),
    Region VARCHAR(50),
    INDEX IX_tbSalesFact_SaleDate (SaleDate) 
        ON ps_tbSalesFact(SaleDate)
);
GO
