-- Heather Sweeney Designs (HSD) case study answers, questions A-Q
-- Run after HSD-Create-Tables.sql and HSD-Insert-Data.sql.

USE HSD;

-- Group 1: Build the database
-- A. Create a database named HSD.
--    Implemented at the top of HSD-Create-Tables.sql with CREATE DATABASE and USE.
-- B. Create a folder named HSD-Database for this case's SQL scripts.
--    This project directory is named HSD-Database.
-- C. Create all seven tables with keys, defaults, CHECK constraints, and referential actions.
--    Implemented in HSD-Create-Tables.sql.
-- D. Load the sample data from section 1.5.
--    Implemented in HSD-Insert-Data.sql. That script supplies the sample passwords.

-- Group 2: Retrieving data
-- E. List all columns of every table.
SELECT * FROM CUSTOMER;
SELECT * FROM SEMINAR;
SELECT * FROM SEMINAR_CUSTOMER;
SELECT * FROM CONTACT;
SELECT * FROM PRODUCT;
SELECT * FROM INVOICE;
SELECT * FROM LINE_ITEM;

-- F. List Dallas customers.
SELECT LastName, FirstName, Phone
FROM CUSTOMER
WHERE City = 'Dallas';

-- G. List Dallas customers whose last name begins with T.
SELECT LastName, FirstName, Phone
FROM CUSTOMER
WHERE City = 'Dallas'
  AND LastName LIKE 'T%';

-- H. Find invoices that include the specified seminar video (subqueries).
SELECT InvoiceNumber
FROM INVOICE
WHERE InvoiceNumber IN (
    SELECT InvoiceNumber
    FROM LINE_ITEM
    WHERE ProductNumber IN (
        SELECT ProductNumber
        FROM PRODUCT
        WHERE ProductDescription = 'Heather Sweeney Seminar Live in Dallas on 25-OCT-16'
    )
)
ORDER BY InvoiceNumber;

-- I. The same invoice lookup using JOIN ... ON.
SELECT I.InvoiceNumber
FROM INVOICE AS I
JOIN LINE_ITEM AS L ON I.InvoiceNumber = L.InvoiceNumber
JOIN PRODUCT AS P ON L.ProductNumber = P.ProductNumber
WHERE P.ProductDescription = 'Heather Sweeney Seminar Live in Dallas on 25-OCT-16'
ORDER BY I.InvoiceNumber;

-- J. Customers who attended a Kitchen on a Big D Budget seminar, once each.
SELECT DISTINCT C.FirstName, C.LastName, C.Phone
FROM CUSTOMER AS C
JOIN SEMINAR_CUSTOMER AS SC ON C.CustomerID = SC.CustomerID
JOIN SEMINAR AS S ON SC.SeminarID = S.SeminarID
WHERE S.SeminarTitle = 'Kitchen on a Big D Budget'
ORDER BY C.LastName DESC, C.FirstName DESC;

-- K. Unique customer and video combinations purchased.
SELECT DISTINCT C.FirstName, C.LastName, C.Phone,
       P.ProductNumber, P.ProductDescription
FROM CUSTOMER AS C
JOIN INVOICE AS I ON C.CustomerID = I.CustomerID
JOIN LINE_ITEM AS L ON I.InvoiceNumber = L.InvoiceNumber
JOIN PRODUCT AS P ON L.ProductNumber = P.ProductNumber
WHERE P.ProductNumber LIKE 'VK%'
ORDER BY C.LastName DESC, C.FirstName DESC, P.ProductNumber DESC;

-- Group 3: Aggregates
-- L. Sum of invoice subtotals.
SELECT SUM(SubTotal) AS SumOfSubTotal
FROM INVOICE;

-- M. Average invoice subtotal.
SELECT AVG(SubTotal) AS AverageOfSubTotal
FROM INVOICE;

-- N. Sum and average in one statement.
SELECT SUM(SubTotal) AS SumOfSubTotal,
       AVG(SubTotal) AS AverageOfSubTotal
FROM INVOICE;

-- Group 4: Changing data
-- O. Change the VK004 price to 34.95.
UPDATE PRODUCT
SET UnitPrice = 34.95
WHERE ProductNumber = 'VK004';
-- Check O: VK004 should now have UnitPrice 34.95.
SELECT ProductNumber, UnitPrice
FROM PRODUCT
WHERE ProductNumber = 'VK004';

-- P. Restore the VK004 price to 24.95.
UPDATE PRODUCT
SET UnitPrice = 24.95
WHERE ProductNumber = 'VK004';
-- Check P: VK004 should now have UnitPrice 24.95 again.
SELECT ProductNumber, UnitPrice
FROM PRODUCT
WHERE ProductNumber = 'VK004';

-- Q. DO NOT RUN ON A REAL DATABASE. These five DELETE statements remove all rows
-- while keeping the table definitions. The order honors the non-cascading links.
-- DELETE FROM SEMINAR_CUSTOMER;
-- DELETE FROM INVOICE;   -- Cascades to LINE_ITEM.
-- DELETE FROM CUSTOMER; -- Cascades to CONTACT.
-- DELETE FROM SEMINAR;
-- DELETE FROM PRODUCT;
