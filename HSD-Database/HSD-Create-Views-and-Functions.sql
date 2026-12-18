-- Heather Sweeney Designs (HSD) views and function, questions R-T
-- Run after HSD-Create-Tables.sql. Load sample data before running the test SELECTs.

USE HSD;

-- Remove dependent objects first so this script can be run again.
DROP VIEW IF EXISTS CustomerInvoiceSummaryView;
DROP VIEW IF EXISTS InvoiceSummaryView;
DROP FUNCTION IF EXISTS FirstNameFirst;

-- R. Invoice line summary view.
CREATE VIEW InvoiceSummaryView AS
SELECT I.InvoiceNumber,
       I.InvoiceDate,
       L.LineNumber,
       L.ProductNumber,
       P.ProductDescription,
       L.UnitPrice
FROM INVOICE AS I
JOIN LINE_ITEM AS L ON I.InvoiceNumber = L.InvoiceNumber
JOIN PRODUCT AS P ON L.ProductNumber = P.ProductNumber;

SELECT *
FROM InvoiceSummaryView
ORDER BY InvoiceNumber, LineNumber
LIMIT 8;

-- S. Format a person's full name with first name first.
CREATE FUNCTION FirstNameFirst (FirstName CHAR(25), LastName CHAR(25))
RETURNS VARCHAR(51)
DETERMINISTIC
RETURN CONCAT(RTRIM(FirstName), ' ', RTRIM(LastName));

SELECT FirstNameFirst('Steve', 'Smith') AS FullName;

-- T. Customer invoice summary view; the function above must exist first.
CREATE VIEW CustomerInvoiceSummaryView AS
SELECT I.InvoiceNumber,
       I.InvoiceDate,
       FirstNameFirst(C.FirstName, C.LastName) AS CustomerName,
       C.EmailAddress,
       I.Total
FROM INVOICE AS I
JOIN CUSTOMER AS C ON I.CustomerID = C.CustomerID;

SELECT *
FROM CustomerInvoiceSummaryView
ORDER BY InvoiceNumber
LIMIT 6;
