1.#Achieving 1NF.
-- creating database
CREATE DATABASE ShopDB;
USE ShopDB;
-- Create the original unnormalized table
CREATE TABLE ProductDetail ( OrderID INT, CustomerName VARCHAR(100),Products VARCHAR(255) );
INSERT INTO ProductDetail VALUES
(101, 'John Doe', 'Laptop, Mouse'),
(102, 'Jane Smith', 'Tablet, Keyboard, Mouse'),
(103, 'Emily Clark', 'Phone');
-- Transform into 1NF
SELECT 
    OrderID,
    CustomerName,
    TRIM(JSON_UNQUOTE(jt.value)) AS Product
FROM ProductDetail,
JSON_TABLE(
    CONCAT('["', REPLACE(Products, ',', '","'), '"]'),
    '$[*]' COLUMNS (value VARCHAR(100) PATH '$')
) AS jt;

2.#Achieving 2NF.
/* Transform into 2NF
we split into two tables
1.Orders- CustomerName
2.Orderproduct (OrderID + Product- Quantity)
*/
-- Orders table
CREATE TABLE Orders (
    OrderID INT PRIMARY KEY,
    CustomerName VARCHAR(100)
    );
-- Orderproduct table
CREATE TABLE OrderProducts (
    OrderProductID INT PRIMARY KEY AUTO_INCREMENT,
    OrderID INT,
    Product VARCHAR(100),
    Quantity INT,
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
);
-- insert into orders
INSERT INTO Orders (OrderID, CustomerName) VALUES
(101, 'John Doe'),
(102, 'Jane Smith'),
(103, 'Emily Clark');

-- Insert into OrderProducts
INSERT INTO OrderProducts (OrderID, Product, Quantity) VALUES
(101, 'Laptop', 2),
(101, 'Mouse', 1),
(102, 'Tablet', 3),
(102, 'Keyboard', 1),
(102, 'Mouse', 2),
(103, 'Phone', 1);

-- Query normalized data
SELECT o.OrderID, o.CustomerName, op.Product, op.Quantity
FROM Orders o
JOIN OrderProducts op ON o.OrderID = op.OrderID
ORDER BY o.OrderID;
