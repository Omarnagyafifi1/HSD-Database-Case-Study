-- Heather Sweeney Designs (HSD) database schema for Microsoft SQL Server
-- Compatible with SQL Server 2012 and newer.

IF DB_ID(N'HSD') IS NULL
    EXEC(N'CREATE DATABASE [HSD]');
GO

USE [HSD];
GO

CREATE TABLE dbo.CUSTOMER (
    CustomerID INT IDENTITY(1,1) NOT NULL,
    LastName CHAR(25) NOT NULL,
    FirstName CHAR(25) NOT NULL,
    EmailAddress VARCHAR(100) NOT NULL,
    EncryptedPassword VARCHAR(50) NULL,
    Phone CHAR(12) NOT NULL,
    StreetAddress CHAR(35) NULL,
    City CHAR(35) NULL CONSTRAINT CUSTOMER_City_Default DEFAULT ('Dallas'),
    State CHAR(2) NULL CONSTRAINT CUSTOMER_State_Default DEFAULT ('TX'),
    ZIP CHAR(10) NULL CONSTRAINT CUSTOMER_ZIP_Default DEFAULT ('75201'),
    CONSTRAINT CUSTOMER_PK PRIMARY KEY (CustomerID),
    CONSTRAINT CUSTOMER_EMAIL UNIQUE (EmailAddress)
);
GO

CREATE TABLE dbo.SEMINAR (
    SeminarID INT IDENTITY(1,1) NOT NULL,
    SeminarDate DATE NOT NULL,
    SeminarTime TIME NOT NULL,
    Location VARCHAR(100) NOT NULL,
    SeminarTitle VARCHAR(100) NOT NULL,
    CONSTRAINT SEMINAR_PK PRIMARY KEY (SeminarID)
);
GO

CREATE TABLE dbo.SEMINAR_CUSTOMER (
    SeminarID INT NOT NULL,
    CustomerID INT NOT NULL,
    CONSTRAINT S_C_PK PRIMARY KEY (SeminarID, CustomerID),
    CONSTRAINT S_C_SEMINAR_FK FOREIGN KEY (SeminarID)
        REFERENCES dbo.SEMINAR (SeminarID)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT S_C_CUSTOMER_FK FOREIGN KEY (CustomerID)
        REFERENCES dbo.CUSTOMER (CustomerID)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);
GO

CREATE TABLE dbo.CONTACT (
    CustomerID INT NOT NULL,
    ContactNumber INT NOT NULL,
    ContactDate DATE NOT NULL,
    ContactType VARCHAR(30) NOT NULL,
    SeminarID INT NULL,
    CONSTRAINT CONTACT_PK PRIMARY KEY (CustomerID, ContactNumber),
    CONSTRAINT CONTACT_ContactType CHECK (
        ContactType IN (
            'Seminar', 'FormLetterSeminar', 'WebAccountCreation',
            'WebPurchase', 'EmailAccountMessage', 'EmailSeminarMessage',
            'EmailPurchaseMessage', 'EmailExchangeMessage', 'PhoneConversation'
        )
    ),
    CONSTRAINT CONTACT_SEMINAR_FK FOREIGN KEY (SeminarID)
        REFERENCES dbo.SEMINAR (SeminarID)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT CONTACT_CUSTOMER_FK FOREIGN KEY (CustomerID)
        REFERENCES dbo.CUSTOMER (CustomerID)
        ON UPDATE NO ACTION
        ON DELETE CASCADE
);
GO

CREATE TABLE dbo.PRODUCT (
    ProductNumber CHAR(35) NOT NULL,
    ProductType CHAR(24) NOT NULL,
    ProductDescription VARCHAR(100) NOT NULL,
    UnitPrice NUMERIC(9,2) NOT NULL,
    QuantityOnHand INT NOT NULL,
    CONSTRAINT PRODUCT_PK PRIMARY KEY (ProductNumber),
    CONSTRAINT PRODUCT_ProductType CHECK (
        ProductType IN ('Video', 'Video Companion', 'Book')
    )
);
GO

CREATE TABLE dbo.INVOICE (
    InvoiceNumber INT IDENTITY(35000,1) NOT NULL,
    InvoiceDate DATE NOT NULL,
    CustomerID INT NOT NULL,
    PaymentType CHAR(25) NOT NULL CONSTRAINT INVOICE_PaymentType_Default DEFAULT ('Cash'),
    SubTotal NUMERIC(9,2) NULL,
    Shipping NUMERIC(9,2) NULL,
    Tax NUMERIC(9,2) NULL,
    Total NUMERIC(9,2) NULL,
    CONSTRAINT INVOICE_PK PRIMARY KEY (InvoiceNumber),
    CONSTRAINT INVOICE_PaymentType CHECK (
        PaymentType IN ('VISA', 'MasterCard', 'American Express', 'PayPal', 'Check', 'Cash')
    ),
    CONSTRAINT INVOICE_CUSTOMER_FK FOREIGN KEY (CustomerID)
        REFERENCES dbo.CUSTOMER (CustomerID)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);
GO

CREATE TABLE dbo.LINE_ITEM (
    InvoiceNumber INT NOT NULL,
    LineNumber INT NOT NULL,
    ProductNumber CHAR(35) NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice NUMERIC(9,2) NULL,
    Total NUMERIC(9,2) NULL,
    CONSTRAINT LINE_ITEM_PK PRIMARY KEY (InvoiceNumber, LineNumber),
    CONSTRAINT L_I_INVOICE_FK FOREIGN KEY (InvoiceNumber)
        REFERENCES dbo.INVOICE (InvoiceNumber)
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT L_I_PRODUCT_FK FOREIGN KEY (ProductNumber)
        REFERENCES dbo.PRODUCT (ProductNumber)
        ON UPDATE CASCADE
        ON DELETE NO ACTION
);
GO
