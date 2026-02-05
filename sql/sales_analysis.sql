USE SalesDashboardDB;
GO

/* 1) Drop final table if it exists (fresh start) */
IF OBJECT_ID('dbo.Sales', 'U') IS NOT NULL
BEGIN
    DROP TABLE dbo.Sales;
END
GO

/* 2) Create final clean table */
CREATE TABLE dbo.Sales (
    ORDERNUMBER INT NOT NULL,
    QUANTITYORDERED INT NULL,
    PRICEEACH DECIMAL(10,2) NULL,
    ORDERLINENUMBER INT NOT NULL,
    SALES DECIMAL(12,2) NULL,
    ORDERDATE VARCHAR(50) NULL,
    STATUS VARCHAR(50) NULL,
    QTR_ID INT NULL,
    MONTH_ID INT NULL,
    YEAR_ID INT NULL,
    PRODUCTLINE VARCHAR(100) NULL,
    MSRP INT NULL,
    PRODUCTCODE VARCHAR(50) NOT NULL,
    CUSTOMERNAME VARCHAR(200) NULL,
    PHONE VARCHAR(50) NULL,
    ADDRESSLINE1 VARCHAR(200) NULL,
    ADDRESSLINE2 VARCHAR(200) NULL,
    CITY VARCHAR(100) NULL,
    STATE VARCHAR(100) NULL,
    POSTALCODE VARCHAR(50) NULL,
    COUNTRY VARCHAR(100) NULL,
    TERRITORY VARCHAR(100) NULL,
    CONTACTLASTNAME VARCHAR(100) NULL,
    CONTACTFIRSTNAME VARCHAR(100) NULL,
    DEALSIZE VARCHAR(50) NULL,
    OrderDate_dt DATE NULL
);
GO

/* 3) Load data once from stage */
INSERT INTO dbo.Sales (
    ORDERNUMBER, QUANTITYORDERED, PRICEEACH, ORDERLINENUMBER, SALES, ORDERDATE,
    STATUS, QTR_ID, MONTH_ID, YEAR_ID, PRODUCTLINE, MSRP, PRODUCTCODE,
    CUSTOMERNAME, PHONE, ADDRESSLINE1, ADDRESSLINE2, CITY, STATE, POSTALCODE,
    COUNTRY, TERRITORY, CONTACTLASTNAME, CONTACTFIRSTNAME, DEALSIZE
)
SELECT
    ORDERNUMBER, QUANTITYORDERED, PRICEEACH, ORDERLINENUMBER, SALES, ORDERDATE,
    STATUS, QTR_ID, MONTH_ID, YEAR_ID, PRODUCTLINE, MSRP, PRODUCTCODE,
    CUSTOMERNAME, PHONE, ADDRESSLINE1, ADDRESSLINE2, CITY, STATE, POSTALCODE,
    COUNTRY, TERRITORY, CONTACTLASTNAME, CONTACTFIRSTNAME, DEALSIZE
FROM dbo.Sales_Stage;
GO

/* 4) Convert ORDERDATE text -> proper DATE */
UPDATE dbo.Sales
SET OrderDate_dt =
    TRY_CONVERT(
        DATE,
        LEFT(ORDERDATE, CHARINDEX(' ', ORDERDATE + ' ') - 1),
        101
    );
GO

/* 5) Prevent duplicates */
ALTER TABLE dbo.Sales
ADD CONSTRAINT UQ_Sales_UniqueRow
UNIQUE (ORDERNUMBER, ORDERLINENUMBER, PRODUCTCODE);
GO

/* 6) Validation */
SELECT COUNT(*) AS stage_rows FROM dbo.Sales_Stage;
SELECT COUNT(*) AS sales_rows  FROM dbo.Sales;

SELECT COUNT(*) AS failed_dates
FROM dbo.Sales
WHERE OrderDate_dt IS NULL;

SELECT TOP 10 ORDERDATE, OrderDate_dt
FROM dbo.Sales
ORDER BY OrderDate_dt;

SELECT TOP 5 *
FROM dbo.Sales;
GO

USE SalesDashboardDB;
GO

-- Reset the column
UPDATE dbo.Sales
SET OrderDate_dt = NULL;
GO

-- Convert ISO-style datetime text: 'YYYY-MM-DD 00:00:00.0000000'
UPDATE dbo.Sales
SET OrderDate_dt =
    TRY_CONVERT(
        DATE,
        LEFT(ORDERDATE, 10)
    );
GO

-- Check again
SELECT COUNT(*) AS failed_dates
FROM dbo.Sales
WHERE OrderDate_dt IS NULL;
GO

-- Quick visual check
SELECT TOP 10 ORDERDATE, OrderDate_dt
FROM dbo.Sales
ORDER BY OrderDate_dt;
GO

USE SalesDashboardDB;
GO

/* 0) Confirm dates are valid */
SELECT COUNT(*) AS failed_dates
FROM dbo.Sales
WHERE OrderDate_dt IS NULL;
GO

/* 1) KPI Summary */
SELECT
    ROUND(SUM(SALES), 2) AS total_sales,
    COUNT(DISTINCT ORDERNUMBER) AS total_orders,
    ROUND(SUM(SALES) * 1.0 / COUNT(DISTINCT ORDERNUMBER), 2) AS avg_order_value,
    ROUND(AVG(QUANTITYORDERED * 1.0), 2) AS avg_quantity_per_line
FROM dbo.Sales;
GO

/* 2) Sales by Year */
SELECT
    YEAR_ID AS sales_year,
    ROUND(SUM(SALES), 2) AS total_sales
FROM dbo.Sales
GROUP BY YEAR_ID
ORDER BY sales_year;
GO

/* 3) Sales by Product Line */
SELECT
    PRODUCTLINE,
    ROUND(SUM(SALES), 2) AS total_sales
FROM dbo.Sales
GROUP BY PRODUCTLINE
ORDER BY total_sales DESC;
GO

/* 4) Top 10 Countries by Sales */
SELECT TOP 10
    COUNTRY,
    ROUND(SUM(SALES), 2) AS total_sales
FROM dbo.Sales
GROUP BY COUNTRY
ORDER BY total_sales DESC;
GO

/* 5) Monthly Sales Trend (for line chart) */
SELECT
    YEAR(OrderDate_dt) AS sales_year,
    MONTH(OrderDate_dt) AS sales_month,
    ROUND(SUM(SALES), 2) AS total_sales
FROM dbo.Sales
GROUP BY YEAR(OrderDate_dt), MONTH(OrderDate_dt)
ORDER BY sales_year, sales_month;
GO
USE SalesDashboardDB;
GO

SELECT COUNT(*) AS failed_dates
FROM dbo.Sales
WHERE OrderDate_dt IS NULL;
USE SalesDashboardDB;
GO

SELECT
    ROUND(SUM(SALES), 2) AS total_sales,
    COUNT(DISTINCT ORDERNUMBER) AS total_orders,
    ROUND(SUM(SALES) * 1.0 / COUNT(DISTINCT ORDERNUMBER), 2) AS avg_order_value,
    ROUND(AVG(QUANTITYORDERED * 1.0), 2) AS avg_quantity_per_line
FROM dbo.Sales;
