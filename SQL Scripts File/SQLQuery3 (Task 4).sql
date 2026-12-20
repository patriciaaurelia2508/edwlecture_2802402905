USE master;
GO
ALTER DATABASE Olist_DW SET MULTI_USER;
GO

USE Olist_DW;
GO

IF OBJECT_ID('vw_Cube1_Sales_Performance', 'V') IS NOT NULL DROP VIEW vw_Cube1_Sales_Performance;
IF OBJECT_ID('vw_Cube2_Logistics_Operations', 'V') IS NOT NULL DROP VIEW vw_Cube2_Logistics_Operations;
GO

CREATE VIEW vw_Cube1_Sales_Performance AS
SELECT 
    d.Year,
    d.Quarter,
    d.Month_Number,
    d.Month_Name,
    p.Category_Name_English AS Product_Category,
    c.Customer_State,
    c.Customer_City,
    pay.Payment_Type,
    pay.Payment_Installments,
    f.Item_Price AS Sales_Revenue,
    f.Total_Item_Revenue AS Gross_Revenue,
    f.Order_Item_Quantity AS Units_Sold
FROM Fact_Sales_Logistics f
JOIN Dim_Date d ON f.Date_SK = d.Date_SK
JOIN Dim_Product p ON f.Product_SK = p.Product_SK
JOIN Dim_Customer c ON f.Customer_SK = c.Customer_SK
JOIN Dim_Payment pay ON f.Payment_SK = pay.Payment_SK;
GO

CREATE VIEW vw_Cube2_Logistics_Operations AS
SELECT 
    d.Year,
    d.Quarter,
    d.Month_Name,
    s.Seller_State,
    s.Seller_City,
    c.Customer_State,
    c.Customer_City,
    f.Order_Status,
    f.Delivery_Status_Flag,
    f.Freight_Value AS Freight_Cost,
    f.Delivery_Lead_Time_Days,
    f.Order_Item_Quantity AS Shipment_Count
FROM Fact_Sales_Logistics f
JOIN Dim_Date d ON f.Date_SK = d.Date_SK
JOIN Dim_Seller s ON f.Seller_SK = s.Seller_SK
JOIN Dim_Customer c ON f.Customer_SK = c.Customer_SK;
GO

SELECT * FROM vw_Cube1_Sales_Performance;
SELECT * FROM vw_Cube2_Logistics_Operations;
GO