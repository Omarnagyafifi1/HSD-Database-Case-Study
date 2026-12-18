# Heather Sweeney Designs Database Case Study

A MySQL project for the Heather Sweeney Designs (HSD) case study. It models customers, seminar attendance, customer contacts, products, invoices, and invoice line items, then answers the case questions with SQL queries, aggregates, updates, a stored function, and views.

## Project layout

    Database_CaseStudy/
    ├── README.md
    └── HSD-Database/
        ├── HSD-Create-Tables.sql
        ├── HSD-Insert-Data.sql
        ├── HSD-Queries.sql
        └── HSD-Create-Views-and-Functions.sql

Each SQL script handles the matching case-study part. Questions A-D are documented as comments in HSD-Queries.sql, as requested by the brief. The row-clearing statements for Q are also comments and will not execute.

## Requirements

- MySQL 8.0.16 or newer, or MariaDB 10.11. These versions support the CHECK constraints used here.
- A MySQL account with permission to create a database, tables, views, and stored functions.
- MySQL Workbench is optional; the scripts can also be run with the MySQL command-line client.

The scripts use standard MySQL syntax and ISO date and 24-hour time values. Table names are uppercase to match the case study and to behave consistently on case-sensitive MySQL installations.

## Setup and run order

Start with a fresh HSD database. The schema script creates the database if it does not exist, but it does not drop existing tables. The insert script is intended to run once on an empty schema; running it again will produce duplicate-key errors.

### MySQL Workbench

1. Connect to your MySQL server.
2. Open and execute HSD-Database/HSD-Create-Tables.sql. It creates HSD and all seven tables.
3. Open and execute HSD-Database/HSD-Insert-Data.sql to load the sample records.
4. Open and execute HSD-Database/HSD-Queries.sql to run questions E-P. Questions A-D are explanatory comments; question Q is intentionally commented out because it deletes all data.
5. Open and execute HSD-Database/HSD-Create-Views-and-Functions.sql to create and demonstrate the function and views. It drops and recreates its own objects so it can be rerun.

### MySQL command line

From the HSD-Database directory, run the following in Command Prompt, Git Bash, or another shell that supports input redirection:

    mysql -u root -p < HSD-Create-Tables.sql
    mysql -u root -p < HSD-Insert-Data.sql
    mysql -u root -p < HSD-Queries.sql
    mysql -u root -p < HSD-Create-Views-and-Functions.sql

Replace root with your MySQL username if needed. Enter the password when prompted. Run each command after the previous one finishes successfully.

## Database model

The schema contains seven tables:

| Table | Purpose | Key details |
| --- | --- | --- |
| CUSTOMER | Customer names, email, phone, and address | Auto-increment primary key; email is unique |
| SEMINAR | Seminar date, time, venue, and title | Auto-increment primary key |
| SEMINAR_CUSTOMER | Seminar attendance | Composite key links customers and seminars |
| CONTACT | Customer follow-up history | Composite key of customer and per-customer contact number |
| PRODUCT | Videos, video companions, and books | Product number primary key; product type is checked |
| INVOICE | Sales, payment, and totals | Auto-increment number starts at 35000 |
| LINE_ITEM | Products and quantities on invoices | Composite invoice/line key |

The main relationships are:

    SEMINAR ──< SEMINAR_CUSTOMER >── CUSTOMER
    SEMINAR ──< CONTACT >── CUSTOMER ──< INVOICE ──< LINE_ITEM >── PRODUCT

SEMINAR and CUSTOMER have a many-to-many attendance relationship through SEMINAR_CUSTOMER. A contact can optionally reference a seminar. Customers can have multiple contacts and invoices. Each invoice has line items, and each line item references a product.

### Referential actions

- Deleting a customer cascades to that customer's CONTACT records.
- Deleting an invoice cascades to its LINE_ITEM records.
- Updating a product number cascades to matching LINE_ITEM records.
- The other foreign-key updates and deletes use NO ACTION, so referenced parent rows cannot be removed or changed while dependent rows remain.

The CONTACT.ContactNumber and LINE_ITEM.LineNumber values restart within each customer or invoice. Their composite primary keys enforce uniqueness within that parent.

## Script guide

| Script | Contents |
| --- | --- |
| HSD-Create-Tables.sql | Creates HSD, seven tables, primary and foreign keys, defaults, and CHECK constraints |
| HSD-Insert-Data.sql | Inserts the 12 customers, 6 seminars, attendance, contacts, 10 products, 17 invoices, and 50 line items |
| HSD-Queries.sql | Answers A-Q: table listings, filters, subquery and join versions, distinct lists, aggregates, price updates, and commented cleanup SQL |
| HSD-Create-Views-and-Functions.sql | Creates InvoiceSummaryView, FirstNameFirst, and CustomerInvoiceSummaryView, with sample SELECTs |

The view/function script creates FirstNameFirst before CustomerInvoiceSummaryView because that view calls the function. The script drops these objects before recreating them, so its DDL can be rerun.

## Expected reference results

After loading the sample data, the table row counts should be:

| Table | Rows |
| --- | ---: |
| CUSTOMER | 12 |
| SEMINAR | 6 |
| SEMINAR_CUSTOMER | 14 |
| CONTACT | 42 |
| PRODUCT | 10 |
| INVOICE | 17 |
| LINE_ITEM | 50 |

The reference solutions report these aggregate results:

- SumOfSubTotal: 940.89
- AverageOfSubTotal: 55.346471
- The query for customers who purchased videos returns 23 unique customer/video pairs.
- The seminar video invoice lookup returns invoices 35002, 35003, 35004, 35005, 35007, 35012, and 35015.

The UPDATE examples in O and P run in sequence: O changes VK004 to 34.95, then P restores its original 24.95 price.

## Data-quality note

Invoice 35005 is reproduced exactly as supplied in the case study. Its invoice SubTotal is 94.80, while its four line items add to 84.80. The aggregate queries use the stored INVOICE.SubTotal value, so the discrepancy remains reflected in the reported sum and average. A production system should validate invoice totals against their line items.

## Cleanup question safety

Question Q asks for the minimum DELETE statements that empty all tables while keeping the schema. The five statements are commented out in HSD-Queries.sql to prevent accidental execution. If you intentionally need to clear a disposable copy, use the order shown in the comments: SEMINAR_CUSTOMER, INVOICE, CUSTOMER, SEMINAR, then PRODUCT. Invoice and customer deletions remove their line items and contacts through the configured cascades.

## Repository

This directory is intended to be the root of a local Git repository. Initialize it with:

    git init -b main

Then stage and commit the project files:

    git add README.md HSD-Database
    git commit -m "Add HSD database case study project"

To publish it on a hosting service, create an empty remote repository there and add its URL with git remote add origin <repository-url>.
