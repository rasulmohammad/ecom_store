/*
   CSC 33600 - Assignment 2
   Topic: E-commerce Clothing Store
   Database: ClothingStore
   Members: Rasul Mohammad & Rozina Zhou
*/

-- set up tables & db, create a fresh database.
-- Step out to master first, or the DROP below fails when the
-- connection is still "inside" ClothingStore from a previous run.
USE master;
GO

IF DB_ID('ClothingStore') IS NOT NULL
BEGIN
    ALTER DATABASE ClothingStore SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE ClothingStore;
END
GO

CREATE DATABASE ClothingStore;
GO

USE ClothingStore;
GO

-- Table 1: [User], we cant do "User" since it's reserved keyword in SQL
CREATE TABLE [User] (
    Id               INT          NOT NULL,
    Username         NVARCHAR(50) NOT NULL,
    Password         NVARCHAR(50) NOT NULL,  
    ConfirmPassword  NVARCHAR(50) NOT NULL,  
    Age              INT          NOT NULL,
    Gender           CHAR(1)      NOT NULL,

    -- Primary key
    CONSTRAINT PK_User PRIMARY KEY (Id),

    -- Username must be unique
    CONSTRAINT UQ_User_Username UNIQUE (Username),

    -- Age must be between 12 and 100 (attribute-based check)
    CONSTRAINT CK_User_Age CHECK (Age BETWEEN 12 AND 100),

    -- Either 'F' or 'M' for gender we can do attribute based check for this too
    CONSTRAINT CK_User_Gender CHECK (Gender IN ('F', 'M')),

    -- Tuple based check (compare pass and confirmpass are equal)
    CONSTRAINT CK_User_PasswordMatch CHECK (Password = ConfirmPassword)
);
GO

-- Table 2: Orders
CREATE TABLE Orders (
    OrderId      INT            NOT NULL,
    OrderDate    DATE           NOT NULL,
    TotalAmount  DECIMAL(10, 2) NOT NULL,
    UserId       INT            NULL,          -- Can be null because of ON DELETE SET NULL

    CONSTRAINT PK_Orders PRIMARY KEY (OrderId),

   -- Foreign key to [User] table, with ON DELETE SET NULL
    CONSTRAINT FK_Orders_User
        FOREIGN KEY (UserId)
        REFERENCES [User](Id)
        ON DELETE SET NULL
);
GO

-- Table 3: OrderItems
CREATE TABLE OrderItems (
    OrderItemId  INT            NOT NULL,
    ProductName  NVARCHAR(100)  NOT NULL,
    Size         NVARCHAR(10)   NOT NULL,
    Quantity     INT            NOT NULL,
    Price        DECIMAL(10, 2) NOT NULL,
    OrderId      INT            NOT NULL,

    CONSTRAINT PK_OrderItems PRIMARY KEY (OrderItemId),

    CONSTRAINT FK_OrderItems_Orders
        FOREIGN KEY (OrderId)
        REFERENCES Orders(OrderId)
        ON UPDATE CASCADE -- orderId updates here too if it changes in Orders table
);
GO

-- Section 2, insert valid data (happy path)
INSERT INTO [User] (Id, Username, Password, ConfirmPassword, Age, Gender) VALUES
    (1, 'aisha_k',  'pass123',  'pass123',  24, 'F'),
    (2, 'marcus_t', 'secret99', 'secret99', 31, 'M'),
    (3, 'lena_r',   'hello456', 'hello456', 19, 'F');
GO

INSERT INTO Orders (OrderId, OrderDate, TotalAmount, UserId) VALUES
    (100, '2026-11-01', 89.97,  1),
    (101, '2026-11-03', 45.50,  2),
    (102, '2026-11-05', 120.00, 1);
GO

INSERT INTO OrderItems (OrderItemId, ProductName, Size, Quantity, Price, OrderId) VALUES
    (1000, 'Cotton T-Shirt',   'M',  3, 19.99, 100),
    (1001, 'Denim Jeans',      '32', 1, 49.99, 100),
    (1002, 'Wool Scarf',       'OS', 1, 45.50, 101),
    (1003, 'Leather Jacket',   'L',  1, 120.00, 102);
GO

-- Confirm the data loaded
SELECT * FROM [User];
SELECT * FROM Orders;
SELECT * FROM OrderItems;
GO

-- Section 3, insert invalid data (failure path)
-- Case 1: Age out of range (102 is above 100). Fails CK_User_Age.
INSERT INTO [User] (Id, Username, Password, ConfirmPassword, Age, Gender)
VALUES (4, 'too_old', 'abc123', 'abc123', 102, 'M');
GO

-- Case 2: Gender not F or M. Fails CK_User_Gender.
INSERT INTO [User] (Id, Username, Password, ConfirmPassword, Age, Gender)
VALUES (5, 'bad_gender', 'abc123', 'abc123', 25, 'X');
GO

-- Case 3:Duplicate Username ('aisha_k' already exists). Fails UQ_User_Username.
INSERT INTO [User] (Id, Username, Password, ConfirmPassword, Age, Gender)
VALUES (6, 'aisha_k', 'abc123', 'abc123', 28, 'F');
GO

-- Case 4: TUPLE-BASED test: Password and ConfirmPassword differ, Fails CK_User_PasswordMatch.
INSERT INTO [User] (Id, Username, Password, ConfirmPassword, Age, Gender)
VALUES (7, 'mismatch', 'pass123', 'DIFFERENT', 30, 'F');
GO

-- Section 4, referential integrity tests (ON DELETE SET NULL, ON UPDATE CASCADE)

-- 4a. DELETE test (User -> Orders, ON DELETE SET NULL)
--     User Id 1 is used by orders 100 and 102.
--     After deleting User 1, those orders' UserId becomes NULL
--     (the orders are NOT deleted).
DELETE FROM [User] WHERE Id = 1;
GO
SELECT * FROM Orders;   -- orders 100 and 102 now show UserId = NULL
GO

-- 4b. UPDATE test (Orders -> OrderItems, ON UPDATE CASCADE)
--     Change Order 102's id to 999. The matching OrderItems row
--     updates automatically to point at 999.
UPDATE Orders SET OrderId = 999 WHERE OrderId = 102;
GO
SELECT * FROM Orders;
SELECT * FROM OrderItems;   -- item 1003 now shows OrderId = 999
GO

-- 4c. UPDATE test on User -> Orders (no ON UPDATE action = restricted).
--     User 2 is referenced by order 101, so this is BLOCKED with a FK error.
UPDATE [User] SET Id = 200 WHERE Id = 2;
GO

-- 4d. DELETE test on Orders -> OrderItems (no ON DELETE action = restricted).
--     Order 100 has items 1000 and 1001, so this is BLOCKED with a FK error.
DELETE FROM Orders WHERE OrderId = 100;
GO