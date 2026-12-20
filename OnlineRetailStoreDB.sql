-- =============================================================
-- Database: Online Retail & Inventory Management System
-- =============================================================
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'OnlineRetailStoreDB')
BEGIN
    CREATE DATABASE OnlineRetailStoreDB;
END
GO
USE OnlineRetailStoreDB;
GO
-- =============================================================
-- 1. Customers Table
CREATE TABLE Customers (
    CustomerId INT IDENTITY(1,1) PRIMARY KEY,
    FullName VARCHAR(150) NOT NULL,
    PhoneNumber VARCHAR(50) NULL,
    Email VARCHAR(150) NOT NULL,
    ShippingAddress VARCHAR(250) NULL,
    RegistrationDate DATETIME2 NOT NULL DEFAULT GETDATE()
);

-- 2. Payments Table
CREATE TABLE Payments (
    PaymentId INT IDENTITY(1,1) PRIMARY KEY,
    PaymentDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    Amount DECIMAL(18,2) NOT NULL,
    Status VARCHAR(50) NOT NULL,
    Method VARCHAR(50) NOT NULL
);

-- 3. Suppliers Table
CREATE TABLE Suppliers (
    SupplierId INT IDENTITY(1,1)  PRIMARY KEY,
    [Name] VARCHAR(150) NOT NULL,
    Country VARCHAR(100) NULL,
    Email VARCHAR(150) NULL,
    [Address] VARCHAR(250) NULL,
    ContactNumber VARCHAR(50) NULL
);
-- 4. Orders Table
CREATE TABLE Orders (
    OrderId INT IDENTITY(1,1) PRIMARY KEY,
    [Status] VARCHAR(50) NOT NULL,
    TotalAmount DECIMAL(18,2) NOT NULL DEFAULT 0.00,
    OrderDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    CustomerId INT NOT NULL,
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerId) 
        REFERENCES Customers(CustomerId)
);
-- 5. Shipments Table
CREATE TABLE Shipments (
    ShipmentId INT IDENTITY(1,1)  PRIMARY KEY,
    ShipmentDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    [Status] VARCHAR(50) NOT NULL,
    DeliveryDate DATETIME2 NULL,
    CarrierName VARCHAR(100) NULL,
    TrackingNumber VARCHAR(100) NULL,
    OrderId INT NOT NULL,
    CONSTRAINT FK_Shipments_Orders FOREIGN KEY (OrderId) 
        REFERENCES Orders(OrderId) ON DELETE CASCADE
);

-- 6. Orders_Payments Table (Many-to-Many Junction)
CREATE TABLE Orders_Payments (
    OrderId INT NOT NULL,
    PaymentId INT NOT NULL,
    CONSTRAINT PK_Orders_Payments PRIMARY KEY (OrderId, PaymentId),
    CONSTRAINT FK_Orders_Payments_Orders FOREIGN KEY (OrderId) 
        REFERENCES Orders(OrderId) ON DELETE CASCADE,
    CONSTRAINT FK_Orders_Payments_Payments FOREIGN KEY (PaymentId) 
        REFERENCES Payments(PaymentId) ON DELETE CASCADE
);
-- 7. Categories Table (Includes Self-Referencing Foreign Key for Subcategories)
CREATE TABLE Categories (
    CategoryId INT IDENTITY(1,1)  PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Description VARCHAR(500) ,
    MainCategory INT ,
    CONSTRAINT FK_Categories_MainCategory FOREIGN KEY (MainCategory) 
        REFERENCES Categories(CategoryId)
);
-- 8. Products Table
CREATE TABLE Products (
    ProductId INT IDENTITY(1,1)  PRIMARY KEY,
    StockQuantity INT NOT NULL DEFAULT 0,
    [Name] VARCHAR(150) NOT NULL,
    AddedDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    [Description] VARCHAR(MAX) ,
    UnitPrice DECIMAL(18,2) NOT NULL,
    CategoryId INT NOT NULL,
    CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryId) 
        REFERENCES Categories(CategoryId)
);
-- 9. OrderItems Table
CREATE TABLE OrderItems (
    OrderItemId INT IDENTITY(1,1)  PRIMARY KEY,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(18,2) NOT NULL,
    ProductId INT NOT NULL,
    OrderId INT NOT NULL,
    CONSTRAINT FK_OrderItems_Products FOREIGN KEY (ProductId) 
        REFERENCES Products(ProductId),
    CONSTRAINT FK_OrderItems_Orders FOREIGN KEY (OrderId) 
        REFERENCES Orders(OrderId) ON DELETE CASCADE
);

-- 10. StockTransactions Table
CREATE TABLE StockTransactions (
    TranId INT IDENTITY(1,1)  PRIMARY KEY,
    TranDate DATETIME2 NOT NULL DEFAULT GETDATE(),
    QuantityChange INT NOT NULL,
    [Type] VARCHAR(50) NOT NULL,
    Reference VARCHAR(100) NULL,
    ProductId INT NOT NULL,
    CONSTRAINT FK_StockTransactions_Products FOREIGN KEY (ProductId) 
        REFERENCES Products(ProductId)
);

-- 11. Reviews Table
CREATE TABLE Reviews (
    ReviewId INT IDENTITY(1,1)  PRIMARY KEY,
    Rating INT NOT NULL ,
    [Date] DATETIME2 NOT NULL DEFAULT GETDATE(),
    Comment VARCHAR(MAX) NULL,
    ProductID INT NOT NULL,
    CustomerId INT NOT NULL,
    CONSTRAINT FK_Reviews_Products FOREIGN KEY (ProductID) 
        REFERENCES Products(ProductId),
    CONSTRAINT FK_Reviews_Customers FOREIGN KEY (CustomerId) 
        REFERENCES Customers(CustomerId)
);

-- 12. Products_Suppliers Table (Many-to-Many Junction)
CREATE TABLE Products_Suppliers (
    SupplierId INT NOT NULL,
    ProductId INT NOT NULL,
    CONSTRAINT PK_Products_Suppliers PRIMARY KEY (SupplierId, ProductId),
    CONSTRAINT FK_Products_Suppliers_Suppliers FOREIGN KEY (SupplierId) 
        REFERENCES Suppliers(SupplierId) ON DELETE CASCADE,
    CONSTRAINT FK_Products_Suppliers_Products FOREIGN KEY (ProductId) 
        REFERENCES Products(ProductId) ON DELETE CASCADE
);

