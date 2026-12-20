CREATE DATABASE Olist_OLTP;
GO
USE Olist_OLTP;
GO

-- 1. Tabel Product_Categories (Normalisasi 3NF)
CREATE TABLE Product_Categories (
    product_category_name VARCHAR(100) PRIMARY KEY,
    product_category_name_english VARCHAR(100) NOT NULL
);

-- 2. Tabel Customers
CREATE TABLE Customers (
    customer_id VARCHAR(50) PRIMARY KEY,
    customer_unique_id VARCHAR(50) NOT NULL,
    customer_zip_code_prefix VARCHAR(10),
    customer_city VARCHAR(100),
    customer_state CHAR(2)
);

-- 3. Tabel Sellers
CREATE TABLE Sellers (
    seller_id VARCHAR(50) PRIMARY KEY,
    seller_zip_code_prefix VARCHAR(10),
    seller_city VARCHAR(100),
    seller_state CHAR(2)
);

-- 4. Tabel Products
CREATE TABLE Products (
    product_id VARCHAR(50) PRIMARY KEY,
    product_category_name VARCHAR(100),
    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT,
    CONSTRAINT FK_Products_Category FOREIGN KEY (product_category_name) 
        REFERENCES Product_Categories(product_category_name)
);

-- 5. Tabel Orders
CREATE TABLE Orders (
    order_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50) NOT NULL,
    order_status VARCHAR(30) NOT NULL,
    order_purchase_timestamp DATETIME NOT NULL,
    order_approved_at DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME,
    CONSTRAINT FK_Orders_Customer FOREIGN KEY (customer_id) 
        REFERENCES Customers(customer_id)
);

-- 6. Tabel Order_Items
CREATE TABLE Order_Items (
    order_id VARCHAR(50),
    order_item_id INT,
    product_id VARCHAR(50) NOT NULL,
    seller_id VARCHAR(50) NOT NULL,
    shipping_limit_date DATETIME,
    price DECIMAL(10, 2) NOT NULL,
    freight_value DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (order_id, order_item_id),
    CONSTRAINT FK_OrderItems_Order FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    CONSTRAINT FK_OrderItems_Product FOREIGN KEY (product_id) REFERENCES Products(product_id),
    CONSTRAINT FK_OrderItems_Seller FOREIGN KEY (seller_id) REFERENCES Sellers(seller_id)
);

-- 7. Tabel Order_Payments
CREATE TABLE Order_Payments (
    order_id VARCHAR(50),
    payment_sequential INT,
    payment_type VARCHAR(30) NOT NULL,
    payment_installments INT NOT NULL,
    payment_value DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (order_id, payment_sequential),
    CONSTRAINT FK_Payments_Order FOREIGN KEY (order_id) REFERENCES Orders(order_id)
);

-- =============================================
-- INSERT SAMPLE RECORDS (5 RECORDS PER TABEL)
-- =============================================

INSERT INTO Product_Categories VALUES
('beleza_saude', 'health_beauty'),
('informatica_acessorios', 'computers_accessories'),
('cama_mesa_banho', 'bed_bath_table'),
('esporte_lazer', 'sports_leisure'),
('moveis_decoracao', 'furniture_decor');

INSERT INTO Customers VALUES
('cust_001', 'uniq_001', '01310', 'sao paulo', 'SP'),
('cust_002', 'uniq_002', '20040', 'rio de janeiro', 'RJ'),
('cust_003', 'uniq_003', '30130', 'belo horizonte', 'MG'),
('cust_004', 'uniq_004', '80010', 'curitiba', 'PR'),
('cust_005', 'uniq_005', '90010', 'porto alegre', 'RS');

INSERT INTO Sellers VALUES
('sell_001', '04538', 'sao paulo', 'SP'),
('sell_002', '13015', 'campinas', 'SP'),
('sell_003', '22250', 'rio de janeiro', 'RJ'),
('sell_004', '89201', 'joinville', 'SC'),
('sell_005', '30140', 'belo horizonte', 'MG');

INSERT INTO Products VALUES
('prod_001', 'beleza_saude', 250, 16, 10, 12),
('prod_002', 'informatica_acessorios', 800, 30, 8, 22),
('prod_003', 'cama_mesa_banho', 1200, 40, 15, 35),
('prod_004', 'esporte_lazer', 600, 25, 25, 25),
('prod_005', 'moveis_decoracao', 3500, 60, 45, 50);

INSERT INTO Orders VALUES
('ord_001', 'cust_001', 'delivered', '2018-05-10 10:15:00', '2018-05-10 10:30:00', '2018-05-11 14:00:00', '2018-05-14 16:20:00', '2018-05-20 00:00:00'),
('ord_002', 'cust_002', 'delivered', '2018-05-11 14:22:00', '2018-05-11 14:40:00', '2018-05-13 09:15:00', '2018-05-18 11:05:00', '2018-05-22 00:00:00'),
('ord_003', 'cust_003', 'delivered', '2018-05-12 09:05:00', '2018-05-13 08:00:00', '2018-05-14 16:30:00', '2018-05-25 18:10:00', '2018-05-21 00:00:00'),
('ord_004', 'cust_004', 'delivered', '2018-05-14 19:45:00', '2018-05-14 20:00:00', '2018-05-15 11:20:00', '2018-05-19 14:50:00', '2018-05-25 00:00:00'),
('ord_005', 'cust_005', 'delivered', '2018-05-15 11:30:00', '2018-05-15 12:00:00', '2018-05-16 15:40:00', '2018-05-21 17:00:00', '2018-05-28 00:00:00');

INSERT INTO Order_Items VALUES
('ord_001', 1, 'prod_001', 'sell_001', '2018-05-15 10:30:00', 89.90, 12.50),
('ord_002', 1, 'prod_002', 'sell_002', '2018-05-16 14:40:00', 149.00, 18.20),
('ord_003', 1, 'prod_003', 'sell_003', '2018-05-18 08:00:00', 110.50, 21.00),
('ord_004', 1, 'prod_004', 'sell_004', '2018-05-19 20:00:00', 75.00, 15.40),
('ord_005', 1, 'prod_005', 'sell_005', '2018-05-20 12:00:00', 299.90, 42.80);

INSERT INTO Order_Payments VALUES
('ord_001', 1, 'credit_card', 2, 102.40),
('ord_002', 1, 'boleto', 1, 167.20),
('ord_003', 1, 'credit_card', 3, 131.50),
('ord_004', 1, 'voucher', 1, 90.40),
('ord_005', 1, 'credit_card', 6, 342.70);