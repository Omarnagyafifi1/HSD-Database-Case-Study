-- Heather Sweeney Designs (HSD) views and function for Microsoft SQL Server
-- Run after HSD-Create-Tables.sql. Load sample data before running the test SELECTs.

USE [HSD];
GO

-- Remove dependent objects first so this script can be run again.
IF OBJECT_ID(N'dbo.CustomerInvoiceSummaryView', N'V') IS NOT NULL
    DROP VIEW dbo.CustomerInvoiceSummaryView;
GO
IF OBJECT_ID(N'dbo.InvoiceSummaryView', N'V') IS NOT NULL
    DROP VIEW dbo.InvoiceSummaryView;
GO
IF OBJECT_ID(N'dbo.FirstNameFirst', N'FN') IS NOT NULL
    DROP FUNCTION dbo.FirstNameFirst;
GO

-- R. Invoice line summary view.
CREATE VIEW dbo.InvoiceSummaryView AS
SELECT I.InvoiceNumber,
       I.InvoiceDate,
       L.LineNumber,
       L.ProductNumber,
       P.ProductDescription,
       L.UnitPrice
FROM dbo.INVOICE AS I
JOIN dbo.LINE_ITEM AS L ON I.InvoiceNumber = L.InvoiceNumber
JOIN dbo.PRODUCT AS P ON L.ProductNumber = P.ProductNumber;
GO

SELECT TOP (8) *
FROM dbo.InvoiceSummaryView
ORDER BY InvoiceNumber, LineNumber;
GO

-- S. Format a person's full name with first name first.
CREATE FUNCTION dbo.FirstNameFirst
(
    @FirstName CHAR(25),
    @LastName CHAR(25)
)
RETURNS VARCHAR(51)
AS
BEGIN
    RETURN CONCAT(RTRIM(@FirstName), ' ', RTRIM(@LastName));
END;
GO

SELECT dbo.FirstNameFirst('Steve', 'Smith') AS FullName;
GO

-- T. Customer invoice summary view; the function above must exist first.
CREATE VIEW dbo.CustomerInvoiceSummaryView AS
SELECT I.InvoiceNumber,
       I.InvoiceDate,
       dbo.FirstNameFirst(C.FirstName, C.LastName) AS CustomerName,
       C.EmailAddress,
       I.Total
FROM dbo.INVOICE AS I
JOIN dbo.CUSTOMER AS C ON I.CustomerID = C.CustomerID;
GO

SELECT TOP (6) *
FROM dbo.CustomerInvoiceSummaryView
ORDER BY InvoiceNumber;
GO
