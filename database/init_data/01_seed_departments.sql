/*===========================================================
 File:       01_seed_departments.sql
 Purpose:    Seed pg.tbDepartments (10 rows)
===========================================================*/
USE SqlPerformancePlayground;
GO

SET NOCOUNT ON;

PRINT 'Deleting existing data from pg.tbDepartments...';
DELETE FROM pg.tbDepartments;

PRINT 'Inserting seed data into pg.tbDepartments...';

INSERT INTO pg.tbDepartments (DepartmentName)
VALUES 
    ('Finance'),
    ('HR'),
    ('IT'),
    ('Sales'),
    ('Marketing'),
    ('Operations'),
    ('Logistics'),
    ('Product'),
    ('Support'),
    ('Management');

PRINT '✔ Seed Departments (10 rows) completed.';
GO
