# Heather Sweeney Designs Database Case Study

A database project for the Heather Sweeney Designs (HSD) case study. It includes complete MySQL and Microsoft SQL Server versions. Each version models customers, seminar attendance, customer contacts, products, invoices, and invoice line items, then answers the case questions with SQL queries, aggregates, updates, a stored function, and views.

## Project layout

    Database_CaseStudy/
    ├── .gitattributes
    ├── .gitignore
    ├── README.md
    ├── HSD-Database/
    │   ├── HSD-Create-Tables.sql
    │   ├── HSD-Insert-Data.sql
    │   ├── HSD-Queries.sql
    │   └── HSD-Create-Views-and-Functions.sql
    ├── HSD-Database-SQL-Server/
    │   ├── HSD-Create-Tables.sql
    │   ├── HSD-Insert-Data.sql
    │   ├── HSD-Queries.sql
    │   └── HSD-Create-Views-and-Functions.sql
    └── docs/
        ├── HSD-Database-Case-Study.pdf
        └── HSD-ER-Diagram.png

Each dialect has a separate four-script set. Questions A-D are documented as comments in each HSD-Queries.sql, as requested by the brief. The row-clearing statements for Q are also comments and will not execute.

## Requirements

- MySQL 8.0.16 or newer, or MariaDB 10.11, for the MySQL edition. These versions support the CHECK constraints used here.
- Microsoft SQL Server 2012 or newer for the T-SQL edition.
- A database account with permission to create a database, tables, views, and stored functions.
- MySQL Workbench or SQL Server Management Studio (SSMS) is optional; command-line alternatives are included below.

### Recommended workstation

- Windows: Windows 11, 64-bit. This is the easiest setup if you want SSMS and MySQL Workbench.
- Linux: Ubuntu 24.04 LTS is a supported choice for SQL Server 2025 and MySQL 8.4 LTS. SQL Server 2025 also supports RHEL 9.x and 10.x.
- Practical hardware for a local engine and GUI: 64-bit, 2-core CPU at 2 GHz or faster, 8 GB RAM, and 20 GB of free disk space. This is a project recommendation, not a vendor minimum.
- For a new install, use SQL Server 2025 or 2022, or MySQL 8.4 LTS. The scripts' syntax compatibility floors remain SQL Server 2012+, MySQL 8.0.16+, or MariaDB 10.11; these floors are not recommendations to install old unsupported releases.
- Microsoft lists SQL Server 2025's processor minimum as 1.4 GHz x64, and its memory minimum as 1 GB for most editions (512 MB for Express); Microsoft recommends 2 GHz or faster and at least 4 GB RAM for non-Express editions. Storage needs depend on selected features.

Official platform references: [SQL Server 2025 hardware and Windows requirements](https://learn.microsoft.com/en-us/sql/sql-server/install/hardware-and-software-requirements-for-installing-sql-server-2025?view=sql-server-ver17), [SQL Server on Linux supported platforms](https://learn.microsoft.com/en-us/sql/linux/sql-server-linux-setup?view=sql-server-ver17), [MySQL supported platform matrix](https://www.mysql.com/support/supportedplatforms/database.html), and [MySQL 8.4 on Windows](https://dev.mysql.com/doc/refman/8.4/en/windows-installation.html).

The MySQL edition uses ISO date and 24-hour time values. Table names are uppercase to match the case study and to behave consistently on case-sensitive MySQL installations. In that edition, SQL Server IDENTITY columns become AUTO_INCREMENT columns, the invoice sequence starts with the INVOICE table's AUTO_INCREMENT option, generated keys use explicit insert column lists, and the scalar function is declared DETERMINISTIC. The SQL Server edition uses IDENTITY(1,1) for customer and seminar keys, IDENTITY(35000,1) for invoice numbers, T-SQL batches separated with GO, and a scalar-valued function.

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

### SQL Server Management Studio

1. Connect to your SQL Server instance.
2. Open and execute HSD-Database-SQL-Server/HSD-Create-Tables.sql. It creates HSD if needed, then creates the seven tables in the dbo schema.
3. Open and execute HSD-Database-SQL-Server/HSD-Insert-Data.sql once to load the sample records.
4. Open and execute HSD-Database-SQL-Server/HSD-Queries.sql for questions E-P. Questions A-D are comments; the destructive statements in Q are commented out.
5. Open and execute HSD-Database-SQL-Server/HSD-Create-Views-and-Functions.sql to create and demonstrate the views and scalar function.

### SQL Server command line

From the HSD-Database-SQL-Server directory, use sqlcmd. Replace localhost with your instance name. For Windows authentication:

    sqlcmd -S localhost -E -i HSD-Create-Tables.sql
    sqlcmd -S localhost -E -i HSD-Insert-Data.sql
    sqlcmd -S localhost -E -i HSD-Queries.sql
    sqlcmd -S localhost -E -i HSD-Create-Views-and-Functions.sql

For SQL Server authentication, use -U with your login and allow sqlcmd to prompt for the password. The T-SQL files use GO batch separators, so run them through SSMS or sqlcmd.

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

### Supplied ER diagram

![HSD entity-relationship diagram](docs/HSD-ER-Diagram.png)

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
| HSD-Create-Tables.sql | In each dialect folder: creates HSD and the seven tables, keys, defaults, CHECK constraints, and referential actions |
| HSD-Insert-Data.sql | In each dialect folder: inserts 12 customers, 6 seminars, 14 attendance links, 42 contacts, 10 products, 17 invoices, and 50 line items |
| HSD-Queries.sql | In each dialect folder: answers A-Q with listings, filters, subquery and join versions, distinct lists, aggregates, price changes and checks, and commented cleanup SQL |
| HSD-Create-Views-and-Functions.sql | In each dialect folder: creates InvoiceSummaryView, FirstNameFirst, and CustomerInvoiceSummaryView, with sample SELECTs |

Both view/function scripts create FirstNameFirst before CustomerInvoiceSummaryView because that view calls the function. They drop dependent objects before recreating them, so their DDL can be rerun.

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

The results below are the reference outputs printed in Part 2 of the case study. They are included for comparison and are not a claim that these scripts were run in this workspace.

| Question | Reference output |
| --- | --- |
| E | The seven tables return the row counts shown above. |
| F | Kathy Foxtrot (972-233-6234), Sally George (972-233-6345), Shawn Hullett (972-233-6456), and Jenny Tyler (972-233-6567). |
| G | Jenny Tyler (972-233-6567). |
| H and I | Invoice numbers 35002, 35003, 35004, 35005, 35007, 35012, and 35015. The subquery and join versions return the same set. |
| J | Joan Wayne (817-871-8245), Jenny Tyler (972-233-6567), Shawn Hullett (972-233-6456), Sally George (972-233-6345), and Kathy Foxtrot (972-233-6234), in the requested descending name order. |
| K | 23 unique customer/video pairs. The customer/video number combinations are listed below. |
| L | SumOfSubTotal = 940.89. |
| M | AverageOfSubTotal = 55.346471. |
| N | SumOfSubTotal = 940.89 and AverageOfSubTotal = 55.346471. |
| O | VK004 UnitPrice = 34.95 after the update. |
| P | VK004 UnitPrice = 24.95 after restoring the original price. |
| R | InvoiceSummaryView returns invoice line details; its sample SELECT displays the first 8 rows. |
| S | FirstNameFirst('Steve', 'Smith') returns Steve Smith. |
| T | CustomerInvoiceSummaryView returns invoice/customer details; its sample SELECT displays the first 6 rows. |

The reference sample rows shown for R are:

| Invoice | Date | Line | Product | Description | Unit price |
| ---: | --- | ---: | --- | --- | ---: |
| 35000 | 2017-10-15 | 1 | VK001 | Kitchen Remodeling Basics | 14.95 |
| 35000 | 2017-10-15 | 2 | VB001 | Kitchen Remodeling Basics | 7.99 |
| 35001 | 2017-10-25 | 1 | VK001 | Kitchen Remodeling Basics | 14.95 |
| 35001 | 2017-10-25 | 2 | VB001 | Kitchen Remodeling Basics | 7.99 |
| 35001 | 2017-10-25 | 3 | BK001 | Kitchen Remodeling Basics For Everyone | 24.95 |
| 35002 | 2017-12-20 | 1 | VK004 | Heather Sweeney Seminar Live in Dallas on 25-OCT-16 | 24.95 |
| 35003 | 2018-03-25 | 1 | VK002 | Advanced Kitchen Remodeling | 14.95 |
| 35003 | 2018-03-25 | 2 | BK002 | Advanced Kitchen Remodeling For Everyone | 24.95 |

The reference sample rows shown for T are:

| Invoice | Date | Customer | Email | Total |
| ---: | --- | --- | --- | ---: |
| 35000 | 2017-10-15 | Ralph Able | Ralph.Able@somewhere.com | 30.20 |
| 35001 | 2017-10-25 | Susan Baker | Susan.Baker@elsewhere.com | 56.57 |
| 35002 | 2017-12-20 | Sally George | Sally.George@somewhere.com | 32.32 |
| 35003 | 2018-03-25 | Susan Baker | Susan.Baker@elsewhere.com | 74.50 |
| 35004 | 2018-03-27 | Kathy Foxtrot | Kathy.Foxtrot@somewhere.com | 106.14 |
| 35005 | 2018-03-27 | Sally George | Sally.George@somewhere.com | 106.15 |

### Question K customer/video combinations

The output is sorted by last name descending, first name descending, and product number descending. Product numbers map to these descriptions: VK004 is Heather Sweeney Seminar Live in Dallas on 25-OCT-16; VK003 is Kitchen Remodeling Dallas Style; VK002 is Advanced Kitchen Remodeling; VK001 is Kitchen Remodeling Basics. Product descriptions are repeated on each matching output row.

| Customer | Video product numbers |
| --- | --- |
| Joan Wayne | VK004, VK003, VK002 |
| Jenny Tyler | VK004, VK003, VK002 |
| Bobbi Pearson | VK002, VK001 |
| Nancy Jacobs | VK001 |
| Shawn Hullett | VK004, VK003 |
| Sally George | VK004, VK003, VK002 |
| Kathy Foxtrot | VK004, VK003, VK002 |
| Sam Eagleton | VK001 |
| Susan Baker | VK004, VK002, VK001 |
| Ralph Able | VK002, VK001 |

The UPDATE examples in O and P run in sequence: O changes VK004 to 34.95, then P restores its original 24.95 price.

## Data-quality note

Invoice 35005 is reproduced exactly as supplied in the case study. Its invoice SubTotal is 94.80, while its four line items add to 84.80. The aggregate queries use the stored INVOICE.SubTotal value, so the discrepancy remains reflected in the reported sum and average. A production system should validate invoice totals against their line items.

## Cleanup question safety

Question Q asks for the minimum DELETE statements that empty all tables while keeping the schema. The five statements are commented out in HSD-Queries.sql to prevent accidental execution. If you intentionally need to clear a disposable copy, use the order shown in the comments: SEMINAR_CUSTOMER, INVOICE, CUSTOMER, SEMINAR, then PRODUCT. Invoice and customer deletions remove their line items and contacts through the configured cascades.

## Repository

The public GitHub repository is [HSD-Database-Case-Study](https://github.com/Omarnagyafifi1/HSD-Database-Case-Study). The PDF report is [docs/HSD-Database-Case-Study.pdf](docs/HSD-Database-Case-Study.pdf), and the supplied diagram is [docs/HSD-ER-Diagram.png](docs/HSD-ER-Diagram.png).

This directory is initialized as a local Git repository on the main branch. To commit later edits, run:

    git add README.md HSD-Database HSD-Database-SQL-Server docs
    git commit -m "Describe your change"
