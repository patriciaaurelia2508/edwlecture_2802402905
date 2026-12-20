-- =============================================
-- BAGIAN 1: PEMBUATAN DATABASE STAR SCHEMA (Olist_DW)
-- =============================================
IF DB_ID('Olist_DW') IS NOT NULL
BEGIN
    ALTER DATABASE Olist_DW SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE Olist_DW;
END
GO

CREATE DATABASE Olist_DW;
GO

USE Olist_DW;
GO

-- 1. Dimension: Dim_Date
CREATE TABLE Dim_Date (
    Date_SK INT PRIMARY KEY, -- Format YYYYMMDD (e.g., 20180510)
    Full_Date DATE NOT NULL,
    Day_Of_Week INT NOT NULL,
    Day_Name VARCHAR(15) NOT NULL,
    Month_Number INT NOT NULL,
    Month_Name VARCHAR(15) NOT NULL,
    Quarter INT NOT NULL,
    Year INT NOT NULL,
    Is_Weekend BIT NOT NULL
);

-- 2. Dimension: Dim_Customer
CREATE TABLE Dim_Customer (
    Customer_SK INT IDENTITY(1,1) PRIMARY KEY,
    Customer_ID VARCHAR(50) NOT NULL, -- Business Key
    Customer_Unique_ID VARCHAR(50) NOT NULL,
    Customer_Zip_Code VARCHAR(10),
    Customer_City VARCHAR(100),
    Customer_State CHAR(2)
);

-- 3. Dimension: Dim_Product (Denormalized Category)
CREATE TABLE Dim_Product (
    Product_SK INT IDENTITY(1,1) PRIMARY KEY,
    Product_ID VARCHAR(50) NOT NULL, -- Business Key
    Category_Name_Portuguese VARCHAR(100),
    Category_Name_English VARCHAR(100),
    Product_Weight_G INT,
    Product_Length_CM INT,
    Product_Height_CM INT,
    Product_Width_CM INT
);

-- 4. Dimension: Dim_Seller
CREATE TABLE Dim_Seller (
    Seller_SK INT IDENTITY(1,1) PRIMARY KEY,
    Seller_ID VARCHAR(50) NOT NULL, -- Business Key
    Seller_Zip_Code VARCHAR(10),
    Seller_City VARCHAR(100),
    Seller_State CHAR(2)
);

-- 5. Dimension: Dim_Payment
CREATE TABLE Dim_Payment (
    Payment_SK INT IDENTITY(1,1) PRIMARY KEY,
    Payment_Type VARCHAR(30) NOT NULL,
    Payment_Installments INT NOT NULL
);

-- 6. Fact Table: Fact_Sales_Logistics
CREATE TABLE Fact_Sales_Logistics (
    Sales_Fact_SK BIGINT IDENTITY(1,1) PRIMARY KEY,
    Date_SK INT NOT NULL,
    Customer_SK INT NOT NULL,
    Product_SK INT NOT NULL,
    Seller_SK INT NOT NULL,
    Payment_SK INT NOT NULL,
    
    -- Degenerate Dimensions
    Order_ID VARCHAR(50) NOT NULL,
    Order_Item_ID INT NOT NULL,
    Order_Status VARCHAR(30) NOT NULL,
    Delivery_Status_Flag VARCHAR(20) NOT NULL, -- 'On-Time' or 'Late'
    
    -- Measures
    Item_Price DECIMAL(10, 2) NOT NULL,
    Freight_Value DECIMAL(10, 2) NOT NULL,
    Total_Item_Revenue AS (Item_Price + Freight_Value) PERSISTED,
    Order_Item_Quantity INT NOT NULL DEFAULT 1,
    Delivery_Lead_Time_Days INT,
    
    CONSTRAINT FK_Fact_Date FOREIGN KEY (Date_SK) REFERENCES Dim_Date(Date_SK),
    CONSTRAINT FK_Fact_Customer FOREIGN KEY (Customer_SK) REFERENCES Dim_Customer(Customer_SK),
    CONSTRAINT FK_Fact_Product FOREIGN KEY (Product_SK) REFERENCES Dim_Product(Product_SK),
    CONSTRAINT FK_Fact_Seller FOREIGN KEY (Seller_SK) REFERENCES Dim_Seller(Seller_SK),
    CONSTRAINT FK_Fact_Payment FOREIGN KEY (Payment_SK) REFERENCES Dim_Payment(Payment_SK)
);
GO

-- =============================================
-- BAGIAN 2: ETL LOAD DARI Olist_OLTP KE Olist_DW
-- =============================================

-- 1. Load Dim_Date
INSERT INTO Dim_Date (
    Date_SK, Full_Date, Day_Of_Week, Day_Name, 
    Month_Number, Month_Name, Quarter, Year, Is_Weekend
)
SELECT DISTINCT
    CAST(FORMAT(order_purchase_timestamp, 'yyyyMMdd') AS INT) AS Date_SK,
    CAST(order_purchase_timestamp AS DATE) AS Full_Date,
    DATEPART(WEEKDAY, order_purchase_timestamp) AS Day_Of_Week,
    DATENAME(WEEKDAY, order_purchase_timestamp) AS Day_Name,
    MONTH(order_purchase_timestamp) AS Month_Number,
    DATENAME(MONTH, order_purchase_timestamp) AS Month_Name,
    DATEPART(QUARTER, order_purchase_timestamp) AS Quarter,
    YEAR(order_purchase_timestamp) AS Year,
    CASE WHEN DATEPART(WEEKDAY, order_purchase_timestamp) IN (1, 7) THEN 1 ELSE 0 END AS Is_Weekend
FROM Olist_OLTP.dbo.Orders;

-- 2. Load Dim_Customer
INSERT INTO Dim_Customer (
    Customer_ID, Customer_Unique_ID, Customer_Zip_Code, Customer_City, Customer_State
)
SELECT 
    customer_id, customer_unique_id, customer_zip_code_prefix, customer_city, customer_state
FROM Olist_OLTP.dbo.Customers;

-- 3. Load Dim_Product
INSERT INTO Dim_Product (
    Product_ID, Category_Name_Portuguese, Category_Name_English,
    Product_Weight_G, Product_Length_CM, Product_Height_CM, Product_Width_CM
)
SELECT 
    p.product_id,
    p.product_category_name,
    c.product_category_name_english,
    p.product_weight_g,
    p.product_length_cm,
    p.product_height_cm,
    p.product_width_cm
FROM Olist_OLTP.dbo.Products p
LEFT JOIN Olist_OLTP.dbo.Product_Categories c 
    ON p.product_category_name = c.product_category_name;

-- 4. Load Dim_Seller
INSERT INTO Dim_Seller (
    Seller_ID, Seller_Zip_Code, Seller_City, Seller_State
)
SELECT 
    seller_id, seller_zip_code_prefix, seller_city, seller_state
FROM Olist_OLTP.dbo.Sellers;

-- 5. Load Dim_Payment
INSERT INTO Dim_Payment (
    Payment_Type, Payment_Installments
)
SELECT DISTINCT 
    payment_type, payment_installments
FROM Olist_OLTP.dbo.Order_Payments;

-- 6. Load Fact_Sales_Logistics
INSERT INTO Fact_Sales_Logistics (
    Date_SK, Customer_SK, Product_SK, Seller_SK, Payment_SK,
    Order_ID, Order_Item_ID, Order_Status, Delivery_Status_Flag,
    Item_Price, Freight_Value, Order_Item_Quantity, Delivery_Lead_Time_Days
)
SELECT 
    dd.Date_SK,
    dc.Customer_SK,
    dp.Product_SK,
    ds.Seller_SK,
    dpay.Payment_SK,
    o.order_id,
    oi.order_item_id,
    o.order_status,
    CASE 
        WHEN o.order_delivered_customer_date <= o.order_estimated_delivery_date THEN 'On-Time'
        ELSE 'Late'
    END AS Delivery_Status_Flag,
    oi.price AS Item_Price,
    oi.freight_value AS Freight_Value,
    1 AS Order_Item_Quantity,
    DATEDIFF(DAY, o.order_purchase_timestamp, o.order_delivered_customer_date) AS Delivery_Lead_Time_Days
FROM Olist_OLTP.dbo.Order_Items oi
JOIN Olist_OLTP.dbo.Orders o 
    ON oi.order_id = o.order_id
JOIN Olist_OLTP.dbo.Order_Payments op 
    ON o.order_id = op.order_id AND op.payment_sequential = 1
JOIN Dim_Date dd 
    ON dd.Date_SK = CAST(FORMAT(o.order_purchase_timestamp, 'yyyyMMdd') AS INT)
JOIN Dim_Customer dc 
    ON dc.Customer_ID = o.customer_id
JOIN Dim_Product dp 
    ON dp.Product_ID = oi.product_id
JOIN Dim_Seller ds 
    ON ds.Seller_ID = oi.seller_id
JOIN Dim_Payment dpay 
    ON dpay.Payment_Type = op.payment_type AND dpay.Payment_Installments = op.payment_installments;
GO

-- =============================================
-- BAGIAN 3: VERIFIKASI HASIL STAR SCHEMA
-- =============================================
SELECT * FROM Fact_Sales_Logistics;
GO