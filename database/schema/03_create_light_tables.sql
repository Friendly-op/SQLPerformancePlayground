USE SqlPerformancePlayground;
GO

/*===========================================================
 LIGHT DATASET
 - pg.Employees          (100k rows)
 - pg.Departments        (10 rows)
 - pg.Products           (50k rows)
 - pg.Orders             (1M rows)
 - pg.OrderDetails       (5M rows)
===========================================================*/

-- Departments
CREATE TABLE pg.Departments (
    DepartmentID INT IDENTITY(1,1) PRIMARY KEY,
    DepartmentName VARCHAR(100) NOT NULL
);
GO

-- Employees
CREATE TABLE pg.Employees (
    EmployeeID BIGINT IDENTITY(1,1) PRIMARY KEY,
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    HireDate DATE,
    Salary DECIMAL(12,2),
    DepartmentID INT NOT NULL,
    INDEX IX_Employees_DepartmentID (DepartmentID)
);
GO

-- Products
CREATE TABLE pg.Products (
    ProductID BIGINT IDENTITY(1,1) PRIMARY KEY,
    ProductName VARCHAR(150),
    Price DECIMAL(10,2),
    Category VARCHAR(50)
);
GO

-- Orders
CREATE TABLE pg.Orders (
    OrderID BIGINT IDENTITY(1,1) PRIMARY KEY,
    EmployeeID BIGINT NOT NULL,
    OrderDate DATETIME2 NOT NULL,
    Region VARCHAR(30),
    INDEX IX_Orders_EmployeeID (EmployeeID)
);
GO

-- Order Details (BIG table)
CREATE TABLE pg.OrderDetails (
    OrderDetailID BIGINT IDENTITY(1,1) PRIMARY KEY,
    OrderID BIGINT NOT NULL,
    ProductID BIGINT NOT NULL,
    Quantity INT,
    Price DECIMAL(10,2),
    INDEX IX_OrderDetails_OrderID (OrderID),
    INDEX IX_OrderDetails_ProductID (ProductID)
);
GO
