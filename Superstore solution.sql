-- Setting up a new database named Superstore_DB
USE Superstore_DB;

-- Defining Table Structures with Keys and data type
CREATE TABLE Orders (
    Row_ID VARCHAR(50) NOT NULL PRIMARY KEY,
    Order_Date DATE,
    Order_Priority VARCHAR(20),
    Order_Quantity INT,
    Sales DECIMAL(18,2),
    Discount DECIMAL(5,2),
    Profit DECIMAL(18,2),
    Order_ID VARCHAR(50)  -- FK linking to Customers
);
CREATE TABLE Customers (
    Order_ID VARCHAR(50) NOT NULL PRIMARY KEY,
    Customer_Name VARCHAR(100),
    Province VARCHAR(50),
    Region VARCHAR(50),
    Customer_Segment VARCHAR(50)
);
CREATE TABLE Products (
    Order_ID VARCHAR(50) NOT NULL PRIMARY KEY,
    Product_Category VARCHAR(50),
    Product_Sub_Category VARCHAR(50),
    Product_Name VARCHAR(100),
    Product_Container VARCHAR(50),
    Unit_Price DECIMAL(10,2),
    Product_Base_Margin DECIMAL(5,2)
);
CREATE TABLE Shipping (
    Order_ID VARCHAR(50) NOT NULL PRIMARY KEY,
    Ship_Mode VARCHAR(30),
    Shipping_Cost DECIMAL(10,2),
    Ship_Date DATE
);

-- Defining consriants and relationships
ALTER TABLE dbo.Orders 
ADD FOREIGN KEY (Order_ID) REFERENCES dbo.Customers(Order_ID);

ALTER TABLE dbo.Orders 
ADD FOREIGN KEY (Order_ID) REFERENCES dbo.Products(Order_ID);

ALTER TABLE dbo.Orders 
ADD FOREIGN KEY (Order_ID) REFERENCES dbo.Shipping(Order_ID); 

CREATE TABLE Returns (
    Order_ID VARCHAR(50) NOT NULL PRIMARY KEY, 
    Return_Status VARCHAR (50),
    FOREIGN KEY (Order_ID) REFERENCES dbo.Customers(Order_ID) -- Relationship setup
); 

-- Using Bulk Insert for effient data importation from excel
BULK INSERT dbo.Customers
FROM 'C:\Users\HP\Documents\Mark Document\Mark Madu CV and Cover Letter\3MTT\customer.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,  -- Skip column headers
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);
BULK INSERT dbo.Products
FROM 'C:\Users\HP\Documents\Mark Document\Mark Madu CV and Cover Letter\3MTT\products.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,  -- Skip column headers
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);
BULK INSERT dbo.Shipping
FROM 'C:\Users\HP\Documents\Mark Document\Mark Madu CV and Cover Letter\3MTT\shipping.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,  -- Skip column headers
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);
BULK INSERT dbo.Returns
FROM 'C:\Users\HP\Documents\Mark Document\Mark Madu CV and Cover Letter\3MTT\returns.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,  -- Skip column headers
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);
BULK INSERT dbo.Orders
FROM 'C:\Users\HP\Documents\Mark Document\Mark Madu CV and Cover Letter\3MTT\orders.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,  -- Skip column headers
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);

/*
SUMMARY
During the import process, I used BULK INSERT to load data from CSV files into SQL Server tables. 
I encountered several challenges, including file permission issues, locked files, foreign key constraints, and OLE DB provider errors.
To resolve these issues:
File access errors were fixed by ensuring SQL Server had read permissions to the file location.
Locked file errors were resolved by closing other applications using the file.
Foreign key constraints prevented truncation, so I temporarily disabled constraints before modifying the tables.
*/

-- Below are Four actionable SQL Query to help provide informed business soltions 

-- Top 1000 customers by Names, Region, and Product Category by Revenue: This helps in determing discount provision customers.
 SELECT TOP (1000) 
    Customer_Name, 
    Region, 
    Product_Category, 
    SUM(Order_Quantity * Unit_Price) AS Revenue      
FROM Customers 
INNER JOIN Orders ON Customers.Order_ID = Orders.Order_ID 
INNER JOIN Products ON Orders.Order_ID = Products.Order_ID 
GROUP BY Customer_Name, Region, Product_Category
ORDER BY Revenue DESC;

-- Top Performing Region by Revenue: To recognize which region brings in the most revenue.
SELECT Region,
	   SUM(Order_Quantity * Unit_Price) AS Revenue
FROM Customers 
INNER JOIN Orders ON Customers.Order_ID = Orders.Order_ID 
INNER JOIN Products ON Orders.Order_ID = Products.Order_ID 
GROUP BY Region
ORDER BY Revenue DESC

--Top Product_Category by Revenue: To determine which product category generate more revenue fro the store.
SELECT Product_Category,
	   SUM(Order_Quantity * Unit_Price) AS Revenue
FROM Customers 
INNER JOIN Orders ON Customers.Order_ID = Orders.Order_ID 
INNER JOIN Products ON Orders.Order_ID = Products.Order_ID 
GROUP BY Product_Category
ORDER BY Revenue DESC;

--Top Product Category in each Region by Revenue: To know which kind of product category that are more purchased in each region.
WITH CategoryRank AS (
    SELECT 
        Region, 
        Product_Category, 
        SUM(Order_Quantity * Unit_Price) AS Revenue,
        RANK() OVER (PARTITION BY Region ORDER BY SUM(Order_Quantity * Unit_Price) DESC) AS Rank
    FROM Customers 
    INNER JOIN Orders ON Customers.Order_ID = Orders.Order_ID 
    INNER JOIN Products ON Orders.Order_ID = Products.Order_ID 
    GROUP BY Region, Product_Category
)
SELECT Region, Product_Category, Revenue 
FROM CategoryRank 
WHERE Rank = 1;