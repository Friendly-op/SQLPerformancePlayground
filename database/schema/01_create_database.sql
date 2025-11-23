/*===========================================================
 File:        01_create_database.sql
 Purpose:     Create main database for SQL Performance Playground
 Author:      Noon
===========================================================*/

IF DB_ID('SqlPerformancePlayground') IS NOT NULL
BEGIN
    ALTER DATABASE SqlPerformancePlayground SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE SqlPerformancePlayground;
END
GO

CREATE DATABASE SqlPerformancePlayground
ON PRIMARY (
    NAME = SqlPerformancePlayground_Data,
    FILENAME = 'C:\SQLData\SqlPerformancePlayground_Data.mdf',
    SIZE = 200MB,
    FILEGROWTH = 100MB
)
LOG ON (
    NAME = SqlPerformancePlayground_Log,
    FILENAME = 'C:\SQLData\SqlPerformancePlayground_Log.ldf',
    SIZE = 100MB,
    FILEGROWTH = 50MB
)
GO
