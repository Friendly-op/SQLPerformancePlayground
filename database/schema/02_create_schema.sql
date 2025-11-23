/*===========================================================
 File:        02_create_schema.sql
 Purpose:     Create schemas (pg = playground, heavy = large dataset)
===========================================================*/

USE SqlPerformancePlayground;
GO

CREATE SCHEMA pg;      -- Normal dataset
GO

CREATE SCHEMA heavy;   -- Big data / stress testing
GO
