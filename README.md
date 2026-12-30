# End-to-End E-Commerce Sales & Customer Churn Pipeline

![Python](https://img.shields.io/badge/Python-ETL-3776AB?logo=python&logoColor=white) ![MySQL](https://img.shields.io/badge/MySQL-Analytics-4479A1?logo=mysql&logoColor=white) ![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811?logo=powerbi&logoColor=black) ![Excel](https://img.shields.io/badge/Excel-Data%20Cleaning-217346?logo=microsoftexcel&logoColor=white)

## Project Overview

An end-to-end data analytics project using approximately **100,000+ orders** from the Brazilian E-Commerce (Olist) dataset. The pipeline transforms raw relational CSV files into a MySQL analytical layer and an interactive Power BI report to explore **monthly sales performance, delivery reliability, customer churn, and retention opportunities**.

The goal is to support business decisions by identifying revenue trends, examining potential churn drivers, and surfacing **high-value at-risk customers** for targeted retention campaigns.

## Business Questions

- How do revenue and order volumes change month over month?
- Which product categories and Brazilian states contribute the most revenue?
- How frequently do deliveries arrive later than estimated?
- How are delivery delays and review scores associated with customer churn segments?
- Which high-spending customers are currently at risk of churning?

## Tech Stack

| Layer | Tools | Purpose |
| --- | --- | --- |
| Data inspection & cleaning | Microsoft Excel | Standardize source tables and maintain a data-quality audit log |
| ETL automation | Python, `mysql-connector-python` | Reload local CSV data into MySQL |
| Data storage & modeling | MySQL | Relational schema and four analytical SQL views |
| Reporting & analysis | Power BI Desktop, DAX | Calendar-based star schema, measures, and two-page executive dashboard |

## Pipeline Overview

**Olist CSV files → Excel cleaning & quality log → Python ETL (`auto_sync.py`) → MySQL tables & analytical views → Power BI executive dashboard**

## Project Workflow

### 1. Data Inspection & Cleaning

Five core relational CSV tables were inspected and standardized:

- Orders
- Customers
- Products
- Order items
- Order reviews

Key cleaning steps:

- Replaced **610 missing product categories** with `uncategorized`.
- Preserved missing numeric product dimensions as `NULL` rather than introducing potentially misleading values.
- Standardized timestamps to `YYYY-MM-DD HH:MM:SS`.
- Recorded row counts and cleaning actions in `Data_Quality_Log.csv`.

### 2. Automated ETL with Python & MySQL

The `auto_sync.py` script uses `mysql-connector-python` to automate loading the cleaned local CSV files into MySQL through `TRUNCATE` and `LOAD DATA LOCAL INFILE` operations.

The database provides four reusable analytical views:

| SQL view | Analytical purpose |
| --- | --- |
| `vw_sales_summary` | Monthly revenue, freight, and order counts by category and order status |
| `vw_customer_churn` | Customer segmentation based on recency |
| `vw_delivery_performance` | Comparison of actual and estimated delivery dates, classified as on-time or late |
| `vw_churn_drivers` | Churn cohort analysis alongside delivery delays and review-score groups |

**Customer recency segments**

| Segment | Days since last order |
| --- | --- |
| Active | 0–90 days |
| At-Risk | 91–180 days |
| Churned | More than 180 days |

**Review-score groups:** Low (1–2 stars), Neutral (3 stars), and High (4–5 stars).

> **Analytical note:** Churn is defined using a recency-based business rule. Relationships between delivery delays, review scores, and churn are exploratory associations, not proof of causation.

### 3. Power BI Executive Dashboard

The Power BI report uses a custom calendar-based star schema and DAX measures across two pages.

#### Page 1: Sales & Revenue Overview

- KPI cards: **Total Revenue**, **Total Orders**, **Month-over-Month Revenue Growth %**, and **Late Delivery Rate %**
- Chronological monthly revenue trend
- Top 10 product categories
- Revenue distribution by Brazilian state

#### Page 2: Customer Churn & Delivery Root-Cause Analysis

- Customer churn cohort distribution
- Comparison of churn segments with delivery delays and review-score groups
- Filterable **High-Value At-Risk Customers** table, ranked by total spend

The second page is designed to help prioritize customers for potential retention outreach.

## Repository Structure

```text
.
├── README.md
├── Olist_Ecommerce_Dashboard.pbix
├── auto_sync.py
├── create_log.py
├── Data_Quality_Log.csv
├── olist_customers_dataset.csv
├── olist_order_items_dataset.csv
├── olist_order_reviews_dataset.csv
├── olist_orders_dataset.csv
├── olist_products_dataset.csv
├── Query_1.sql
├── Query_2.sql
├── Query_3.sql
├── Query_4.sql
└── Query_5.sql
```

### Key Files

- **`Olist_Ecommerce_Dashboard.pbix`**: Interactive two-page Power BI report.
- **`auto_sync.py`**: Python ETL script for syncing local CSV data to MySQL.
- **`create_log.py`**: Supporting Python script included in the repository.
- **`Data_Quality_Log.csv`**: Data-cleaning audit log.
- **`Query_1.sql`–`Query_5.sql`**: SQL scripts for database definitions and analytical views.
- **`olist_*_dataset.csv`**: Five source tables used by the pipeline.

## Getting Started: Installation & Setup

Follow these steps to run the project locally.

### Prerequisites

- **Python 3** installed and available from your terminal
- **MySQL Server** running locally or on an accessible host
- **Power BI Desktop** to open the dashboard
- The five Olist CSV files included in this repository
- MySQL credentials with permissions to create tables/views and load data

### Step 1: Clone the Repository

```bash
 git clone https://github.com/YOUR_USERNAME/YOUR_REPOSITORY.git
 cd YOUR_REPOSITORY
```

Replace `YOUR_USERNAME` and `YOUR_REPOSITORY` with your actual GitHub repository details. Alternatively, download the repository ZIP and extract it.

### Step 2: Set Up Python

Create and activate a virtual environment (recommended):

**Windows (PowerShell):**

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
```

**macOS / Linux:**

```bash
python3 -m venv .venv
source .venv/bin/activate
```

Install the MySQL connector used by the ETL script:

```bash
python -m pip install mysql-connector-python
```

### Step 3: Prepare the MySQL Database

1. Start MySQL Server and connect using MySQL Workbench or another MySQL client.
2. Review `Query_1.sql` through `Query_5.sql` to identify the database, table definitions, view dependencies, and correct execution order.
3. Run the schema/table-creation SQL before loading CSV data. Create dependent analytical views after their source tables are available.
4. Check that the MySQL client and server permit `LOAD DATA LOCAL INFILE`, which `auto_sync.py` uses.

> **Important:** The exact database name and SQL execution order depend on the included SQL scripts. Do not assume all five scripts can be run in filename order without reviewing them.

### Step 4: Configure the ETL Script

Open `auto_sync.py` and review its configuration for:

- MySQL host, port, username, password, and database name
- Local paths to the five source CSV files
- CSV loading settings and table names

Update these values for your machine. **Never commit real database passwords or other secrets to GitHub.** If the script contains hard-coded credentials, remove them before publishing the repository.

### Step 5: Run the ETL Pipeline

From the repository directory, run:

```bash
python auto_sync.py
```

The script is designed to reload CSV data into MySQL using `TRUNCATE` and `LOAD DATA LOCAL INFILE`.

> **Data safety:** `TRUNCATE` removes existing rows from its target tables. Use a dedicated project database and back up any data you need to preserve before running the ETL.

### Step 6: Verify the Data and Analytical Views

After loading the data and creating the views, you can run the following checks in MySQL:

```sql
SHOW FULL TABLES WHERE Table_type = 'VIEW';

SELECT * FROM vw_sales_summary LIMIT 10;
SELECT * FROM vw_customer_churn LIMIT 10;
SELECT * FROM vw_delivery_performance LIMIT 10;
SELECT * FROM vw_churn_drivers LIMIT 10;
```

Confirm that all four views exist and return the expected columns and records.

### Step 7: Open the Power BI Dashboard

1. Open `Olist_Ecommerce_Dashboard.pbix` in Power BI Desktop.
2. If prompted, update the MySQL data-source connection to point to your database.
3. Provide the appropriate database credentials and refresh the report data.
4. Explore both report pages:
   - **Sales & Revenue Overview**
   - **Customer Churn & Delivery Root-Cause Analysis**

> **Note:** These instructions are based on the documented project workflow. Exact configuration fields and SQL dependencies should be checked against your actual `auto_sync.py` and SQL files.

## Business Value

- **Sales visibility:** Monitor revenue growth and category-level performance.
- **Operational insights:** Track late deliveries and examine their relationship with customer feedback.
- **Retention prioritization:** Segment customers by recency and identify high-value at-risk accounts.
- **Repeatable reporting:** Reduce manual data-loading work through a Python-to-MySQL pipeline and reusable SQL views.

## Potential Enhancements

- Add incremental ETL updates instead of full-table reloads.
- Add automated data-quality tests and pipeline logging.
- Explore cohort retention and customer lifetime value analysis.
- Validate churn definitions against repeat-purchase behavior.

## Dataset

<img width="1157" height="635" alt="Screenshot 2026-12-30 104930" src="https://github.com/user-attachments/assets/53639587-679b-4bee-8332-beb52aa5baf9" />


<img width="1153" height="645" alt="Screenshot 2026-12-30 104830" src="https://github.com/user-attachments/assets/d75e3919-9c96-4594-b32f-4214dbbdb579" />

**Brazilian E-Commerce (Olist) dataset.** This project uses five relational tables covering customers, orders, order items, products, and reviews.

## Project Summary

This project demonstrates an end-to-end analytics workflow combining **data cleaning, Python ETL automation, relational SQL modeling, DAX, and Power BI storytelling** to turn transactional e-commerce data into actionable sales and customer-retention insights.

