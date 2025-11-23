USE SqlPerformancePlayground;
GO

/*===========================================================
 LIGHT DATASET (NEW NAMING)
===========================================================*/

-- Departments
CREATE TABLE pg.tbDepartments (
    DepartmentID INT IDENTITY(1,1) PRIMARY KEY,
    DepartmentName VARCHAR(100) NOT NULL
);
GO

-- Employees
CREATE TABLE pg.tbEmployees (
    EmployeeID BIGINT IDENTITY(1,1) PRIMARY KEY,
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    HireDate DATE,
    Salary DECIMAL(12,2),
    DepartmentID INT NOT NULL,
    INDEX IX_tbEmployees_DepartmentID (DepartmentID)
);
GO

-- Products
CREATE TABLE pg.tbProducts (
    ProductID BIGINT IDENTITY(1,1) PRIMARY KEY,
    ProductName VARCHAR(150),
    Price DECIMAL(10,2),
    Category VARCHAR(50)
);
GO

-- Orders
CREATE TABLE pg.tbOrders (
    OrderID BIGINT IDENTITY(1,1) PRIMARY KEY,
    EmployeeID BIGINT NOT NULL,
    OrderDate DATETIME2 NOT NULL,
    Region VARCHAR(30),
    INDEX IX_tbOrders_EmployeeID (EmployeeID)
);
GO

-- Order Details
CREATE TABLE pg.tbOrderDetails (
    OrderDetailID BIGINT IDENTITY(1,1) PRIMARY KEY,
    OrderID BIGINT NOT NULL,
    ProductID BIGINT NOT NULL,
    Quantity INT,
    Price DECIMAL(10,2),
    INDEX IX_tbOrderDetails_OrderID (OrderID),
    INDEX IX_tbOrderDetails_ProductID (ProductID)
);
GO
