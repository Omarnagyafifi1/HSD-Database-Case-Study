-- Heather Sweeney Designs (HSD) case study answers for Microsoft SQL Server, questions A-Q
-- Run after HSD-Create-Tables.sql and HSD-Insert-Data.sql.

USE [HSD];
GO

-- Group 1: Build the database
-- A. Create a database named HSD.
--    Implemented at the top of HSD-Create-Tables.sql with CREATE DATABASE and USE.
-- B. Create a folder named HSD-Database for this case's SQL scripts.
--    The MySQL scripts are in HSD-Database; this T-SQL edition is kept separately.
-- C. Create all seven tables with keys, defaults, CHECK constraints, and referential actions.
--    Implemented in HSD-Create-Tables.sql.
-- D. Load the sample data from section 1.5.
--    Implemented in HSD-Insert-Data.sql. That script supplies the sample passwords.

-- Group 2: Retrieving data
-- E. List all columns of every table.
SELECT * FROM dbo.CUSTOMER;
SELECT * FROM dbo.SEMINAR;
SELECT * FROM dbo.SEMINAR_CUSTOMER;
SELECT * FROM dbo.CONTACT;
SELECT * FROM dbo.PRODUCT;
SELECT * FROM dbo.INVOICE;
SELECT * FROM dbo.LINE_ITEM;

-- F. List Dallas customers.
SELECT LastName, FirstName, Phone
FROM dbo.CUSTOMER
WHERE City = 'Dallas';

-- G. List Dallas customers whose last name begins with T.
SELECT LastName, FirstName, Phone
FROM dbo.CUSTOMER
WHERE City = 'Dallas'
  AND LastName LIKE 'T%';

-- H. Find invoices that include the specified seminar video (subqueries).
SELECT InvoiceNumber
FROM dbo.INVOICE
WHERE InvoiceNumber IN (
    SELECT InvoiceNumber
    FROM dbo.LINE_ITEM
    WHERE ProductNumber IN (
        SELECT ProductNumber
        FROM dbo.PRODUCT
        WHERE ProductDescription = 'Heather Sweeney Seminar Live in Dallas on 25-OCT-16'
    )
)
ORDER BY InvoiceNumber;

-- I. The same invoice lookup using JOIN ... ON.
SELECT I.InvoiceNumber
FROM dbo.INVOICE AS I
JOIN dbo.LINE_ITEM AS L ON I.InvoiceNumber = L.InvoiceNumber
JOIN dbo.PRODUCT AS P ON L.ProductNumber = P.ProductNumber
WHERE P.ProductDescription = 'Heather Sweeney Seminar Live in Dallas on 25-OCT-16'
ORDER BY I.InvoiceNumber;

-- J. Customers who attended a Kitchen on a Big D Budget seminar, once each.
SELECT DISTINCT C.FirstName, C.LastName, C.Phone
FROM dbo.CUSTOMER AS C
JOIN dbo.SEMINAR_CUSTOMER AS SC ON C.CustomerID = SC.CustomerID
JOIN dbo.SEMINAR AS S ON SC.SeminarID = S.SeminarID
WHERE S.SeminarTitle = 'Kitchen on a Big D Budget'
ORDER BY C.LastName DESC, C.FirstName DESC;

-- K. Unique customer and video combinations purchased.
SELECT DISTINCT C.FirstName, C.LastName, C.Phone,
       P.ProductNumber, P.ProductDescription
FROM dbo.CUSTOMER AS C
JOIN dbo.INVOICE AS I ON C.CustomerID = I.CustomerID
JOIN dbo.LINE_ITEM AS L ON I.InvoiceNumber = L.InvoiceNumber
JOIN dbo.PRODUCT AS P ON L.ProductNumber = P.ProductNumber
WHERE P.ProductNumber LIKE 'VK%'
ORDER BY C.LastName DESC, C.FirstName DESC, P.ProductNumber DESC;

-- Group 3: Aggregates
-- L. Sum of invoice subtotals.
SELECT SUM(SubTotal) AS SumOfSubTotal
FROM dbo.INVOICE;

-- M. Average invoice subtotal.
SELECT AVG(SubTotal) AS AverageOfSubTotal
FROM dbo.INVOICE;

-- N. Sum and average in one statement.
SELECT SUM(SubTotal) AS SumOfSubTotal,
       AVG(SubTotal) AS AverageOfSubTotal
FROM dbo.INVOICE;

-- Group 4: Changing data
-- O. Change the VK004 price to 34.95.
UPDATE dbo.PRODUCT
SET UnitPrice = 34.95
WHERE ProductNumber = 'VK004';
-- Check O: VK004 should now have UnitPrice 34.95.
SELECT ProductNumber, UnitPrice
FROM dbo.PRODUCT
WHERE ProductNumber = 'VK004';

-- P. Restore the VK004 price to 24.95.
UPDATE dbo.PRODUCT
SET UnitPrice = 24.95
WHERE ProductNumber = 'VK004';
-- Check P: VK004 should now have UnitPrice 24.95 again.
SELECT ProductNumber, UnitPrice
FROM dbo.PRODUCT
WHERE ProductNumber = 'VK004';

-- Q. DO NOT RUN ON A REAL DATABASE. These five DELETE statements remove all rows
-- while keeping the table definitions. The order honors the non-cascading links.
-- DELETE FROM dbo.SEMINAR_CUSTOMER;
-- DELETE FROM dbo.INVOICE;   -- Cascades to LINE_ITEM.
-- DELETE FROM dbo.CUSTOMER; -- Cascades to CONTACT.
-- DELETE FROM dbo.SEMINAR;
-- DELETE FROM dbo.PRODUCT;
