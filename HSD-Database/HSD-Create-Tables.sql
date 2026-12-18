-- Heather Sweeney Designs (HSD) database schema
-- MySQL 8.0.16+ / MariaDB 10.11+

CREATE DATABASE IF NOT EXISTS HSD;
USE HSD;

CREATE TABLE CUSTOMER (
    CustomerID INT NOT NULL AUTO_INCREMENT,
    LastName CHAR(25) NOT NULL,
    FirstName CHAR(25) NOT NULL,
    EmailAddress VARCHAR(100) NOT NULL,
    EncryptedPassword VARCHAR(50) NULL,
    Phone CHAR(12) NOT NULL,
    StreetAddress CHAR(35) NULL,
    City CHAR(35) NULL DEFAULT 'Dallas',
    State CHAR(2) NULL DEFAULT 'TX',
    ZIP CHAR(10) NULL DEFAULT '75201',
    CONSTRAINT CUSTOMER_PK PRIMARY KEY (CustomerID),
    CONSTRAINT CUSTOMER_EMAIL UNIQUE (EmailAddress)
);

CREATE TABLE SEMINAR (
    SeminarID INT NOT NULL AUTO_INCREMENT,
    SeminarDate DATE NOT NULL,
    SeminarTime TIME NOT NULL,
    Location VARCHAR(100) NOT NULL,
    SeminarTitle VARCHAR(100) NOT NULL,
    CONSTRAINT SEMINAR_PK PRIMARY KEY (SeminarID)
);

CREATE TABLE SEMINAR_CUSTOMER (
    SeminarID INT NOT NULL,
    CustomerID INT NOT NULL,
    CONSTRAINT S_C_PK PRIMARY KEY (SeminarID, CustomerID),
    CONSTRAINT S_C_SEMINAR_FK FOREIGN KEY (SeminarID)
        REFERENCES SEMINAR (SeminarID)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT S_C_CUSTOMER_FK FOREIGN KEY (CustomerID)
        REFERENCES CUSTOMER (CustomerID)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

CREATE TABLE CONTACT (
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
        REFERENCES SEMINAR (SeminarID)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT CONTACT_CUSTOMER_FK FOREIGN KEY (CustomerID)
        REFERENCES CUSTOMER (CustomerID)
        ON UPDATE NO ACTION
        ON DELETE CASCADE
);

CREATE TABLE PRODUCT (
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

CREATE TABLE INVOICE (
    InvoiceNumber INT NOT NULL AUTO_INCREMENT,
    InvoiceDate DATE NOT NULL,
    CustomerID INT NOT NULL,
    PaymentType CHAR(25) NOT NULL DEFAULT 'Cash',
    SubTotal NUMERIC(9,2) NULL,
    Shipping NUMERIC(9,2) NULL,
    Tax NUMERIC(9,2) NULL,
    Total NUMERIC(9,2) NULL,
    CONSTRAINT INVOICE_PK PRIMARY KEY (InvoiceNumber),
    CONSTRAINT INVOICE_PaymentType CHECK (
        PaymentType IN ('VISA', 'MasterCard', 'American Express', 'PayPal', 'Check', 'Cash')
    ),
    CONSTRAINT INVOICE_CUSTOMER_FK FOREIGN KEY (CustomerID)
        REFERENCES CUSTOMER (CustomerID)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
) AUTO_INCREMENT = 35000;

CREATE TABLE LINE_ITEM (
    InvoiceNumber INT NOT NULL,
    LineNumber INT NOT NULL,
    ProductNumber CHAR(35) NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice NUMERIC(9,2) NULL,
    Total NUMERIC(9,2) NULL,
    CONSTRAINT LINE_ITEM_PK PRIMARY KEY (InvoiceNumber, LineNumber),
    CONSTRAINT L_I_INVOICE_FK FOREIGN KEY (InvoiceNumber)
        REFERENCES INVOICE (InvoiceNumber)
        ON UPDATE NO ACTION
        ON DELETE CASCADE,
    CONSTRAINT L_I_PRODUCT_FK FOREIGN KEY (ProductNumber)
        REFERENCES PRODUCT (ProductNumber)
        ON UPDATE CASCADE
        ON DELETE NO ACTION
);
