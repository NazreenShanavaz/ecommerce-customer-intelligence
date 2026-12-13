# E-commerce Customer Intelligence: Sales, Customer Behaviour & Delivery Analytics

## Project Overview

This project explores the Olist Brazilian E-Commerce dataset to analyse marketplace performance across sales, customer purchasing behaviour, payment patterns, delivery operations and customer satisfaction.

The project uses Python for data understanding, cleaning and exploratory data analysis, alongside SQL for database validation, business analysis and dimensional modelling.

The objective is to identify meaningful business patterns, evaluate operational performance and translate analytical findings into data-informed recommendations.

**Project Type:** End-to-End Data Analytics

**Domain:** E-commerce and Business Intelligence

**Tools:** Python, Pandas, NumPy, Matplotlib, Seaborn, MySQL, Jupyter Notebook, Git and GitHub, PowerBI

---

## Business Problem

An e-commerce marketplace needs to understand how its sales, customers, sellers, payment methods and delivery operations perform.

Although sales figures provide an overview of business activity, they do not independently explain customer purchasing behaviour, repeat purchases, delivery performance or customer satisfaction.

This project investigates these areas to identify opportunities for improving customer experience, marketplace operations and business performance.

## Project Objectives

- Analyse overall sales performance and monthly revenue trends.
- Identify high-performing product categories and sellers.
- Understand customer purchasing frequency and geographical distribution.
- Examine customer spending patterns across Brazilian states.
- Analyse payment methods, payment values and installment behaviour.
- Evaluate order delivery times and late-delivery patterns.
- Investigate the relationship between delivery performance and customer review scores.
- Perform data-quality checks and validate relationships across datasets.
- Develop SQL queries to answer practical business questions.
- Build a dimensional data model to support structured analytical reporting.

---

## Dataset

**Dataset:** Olist Brazilian E-Commerce Public Dataset

**Source:** [Olist Brazilian E-Commerce Dataset — Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

The dataset contains approximately 100,000 orders placed between 2016 and 2018 and includes information about customers, orders, products, sellers, payments, reviews and geolocation.

### Dataset files

| Dataset | Description |
|---|---|
| `olist_orders_dataset.csv` | Order status and purchase, approval and delivery timestamps |
| `olist_order_items_dataset.csv` | Products, sellers, item prices and freight values |
| `olist_customers_dataset.csv` | Customer identifiers and geographical information |
| `olist_order_payments_dataset.csv` | Payment methods, values and installments |
| `olist_order_reviews_dataset.csv` | Customer review scores and comments |
| `olist_products_dataset.csv` | Product categories and physical attributes |
| `olist_sellers_dataset.csv` | Seller identifiers and locations |
| `olist_geolocation_dataset.csv` | Geographical coordinates associated with postal-code prefixes |
| `product_category_name_translation.csv` | Portuguese-to-English product category translations |

### Main dataset dimensions

| Dataset | Rows |
|---|---:|
| Orders | 99,441 |
| Order items | 112,650 |
| Customers | 99,441 |
| Payments | 103,886 |
| Reviews | 99,224 |
| Products | 32,951 |
| Sellers | 3,095 |
| Geolocation | 1,000,163 |
| Category translation | 71 |

---

## Project Structure

```text
ecommerce-customer-intelligence/
│
├── data/
│   └── README.md
│
├── notebooks/
│   ├── 01_data_understanding.ipynb
│   ├── 02_data_cleaning.ipynb
│   └── 03_sales_performance_analysis.ipynb
│
├── sql/
│   ├── 01_database_setup_and_validation.sql
│   ├── 02_business_analysis.sql
│   └── 03_dimensional_model.sql
│
├── dashboard/
│   └── screenshots/
│
├── README.md
└── .gitignore
```

Raw CSV files are excluded from Git tracking. Download the dataset from the source above and place the nine CSV files inside the `data/` directory before running the notebooks.

---

## Tools and Technologies

| Tool | Purpose |
|---|---|
| Python | Data analysis and processing |
| Pandas | Data cleaning, transformation and aggregation |
| NumPy | Numerical operations |
| Matplotlib | Data visualization |
| Seaborn | Statistical visualization |
| MySQL | Database creation, validation and analytical queries |
| SQL | Joins, CTEs, aggregations, window functions and business analysis |
| Jupyter Notebook | Exploratory analysis and documentation |
| Git and GitHub | Version control and project management |
| Power BI | Planned interactive dashboard development |

---

## Methodology

### 1. Data Understanding

The initial analysis focused on understanding the structure and quality of the available datasets.

Activities included:

- Loading and inspecting the datasets.
- Examining dimensions, column names and data types.
- Reviewing summary statistics and category distributions.
- Investigating missing values.
- Checking unique identifiers and duplicate records.
- Examining chronological consistency across order timestamps.
- Understanding relationships between the datasets.

### 2. Data Cleaning and Validation

Data cleaning was performed through systematic investigation rather than automatically deleting incomplete or unusual records.

Key activities included:

**Orders**
- Investigated missing approval, carrier handover and customer delivery timestamps.
- Converted timestamp columns into datetime format.
- Identified chronological inconsistencies.
- Checked duplicate order IDs.
- Retained missing timestamps without arbitrary imputation.

**Order Items**
- Checked composite key uniqueness using `(order_id, order_item_id)`.
- Validated numerical values for price and freight.
- Investigated zero freight charges and unusually high values.
- Retained unusual observations when no evidence established that they were invalid.

**Payments**
- Investigated payment records and multiple payments per order.
- Checked missing values, duplicates, negative values and zero-value records.
- Examined undefined payment types and installment values.

**Reviews**
- Investigated missing review titles and messages.
- Validated review scores.
- Checked review identifiers and relationships with orders.
- Retained missing text fields rather than treating them as invalid records.

**Customers, Products and Sellers**
- Checked identifier uniqueness and missing values.
- Examined repeated customer identities.
- Investigated missing product categories and physical attributes.
- Translated product category names using the provided translation dataset.
- Standardized seller and customer postal-code prefix formats where appropriate.

**Geolocation**
- Identified and removed exact duplicate records for the cleaned geolocation analysis.
- Validated latitude and longitude ranges.
- Investigated coordinates outside approximate mainland Brazil boundaries.
- Retained geographically unusual records when their validity could not be conclusively established.

### 3. Cross-Dataset Validation

Relationships between the datasets were checked using their corresponding identifiers.

Examples included:

- Orders to customers.
- Order items to orders.
- Order items to products.
- Order items to sellers.
- Payments to orders.
- Reviews to orders.

The validation process also examined primary-key uniqueness, composite keys and unmatched records.

### 4. Exploratory Data Analysis

The EDA was organised into five main business areas.

**A. Sales and Product Performance**
- Monthly revenue trends.
- Monthly order volume.
- Revenue by order status.
- Average order value.
- Product category revenue.
- Product sales volume.
- Average selling price.
- Seller revenue and performance.

**B. Customer Behaviour**
- Customer purchase frequency.
- One-time versus repeat customers.
- Customer distribution across Brazilian states.
- Revenue by customer state.
- Average revenue per customer.
- Customer spending patterns.

**C. Payment Behaviour**
- Payment method distribution.
- Payment value by payment method.
- Credit-card installment patterns.
- Average payment value by installment count.
- Single versus multiple payment records per order.

**D. Delivery and Logistics**
- Actual delivery duration.
- Long delivery durations.
- Actual versus estimated delivery dates.
- Late-delivery rates by state.
- Average delivery duration by state.
- Monthly delivery trends.

**E. Customer Satisfaction**
- Review score distribution.
- Average review score.
- Review scores by delivery status.
- Average review scores across Brazilian states.

---

## Key Business Findings

The following findings are based on the exploratory analysis. Revenue figures represent product item prices unless otherwise specified.

### 1. Sales and Product Performance

- Total product item revenue was approximately **R$13.59 million**.
- Health & Beauty generated the highest category revenue at approximately **R$1.26 million**.
- Watches & Gifts ranked second, generating approximately **R$1.21 million**.
- Bed, Bath & Table recorded the highest item sales volume, with **11,115 items**.
- November 2017 recorded the highest monthly revenue at approximately **R$1.01 million**.
- Revenue and average order value did not necessarily move together because order volume also affects total revenue.

### 2. Customer Behaviour

- The dataset contains **96,096 unique customer identities**.
- Approximately **93,099 customers (96.88%)** placed only one order during the observed period.
- Approximately **2,997 customers (3.12%)** made repeat purchases.
- One customer recorded as many as 17 purchases.
- São Paulo accounted for the largest customer base, with approximately 40,302 unique customers.
- São Paulo generated the highest product revenue at approximately **R$5.20 million**.
- Paraíba recorded the highest average revenue per customer at approximately **R$223.39**.

### 3. Payment Behaviour

- Credit cards accounted for approximately **73.92% of payment records**.
- Credit cards contributed approximately **77.35% of total payment value**.
- Approximately **66.85% of credit-card payment records** involved more than one installment.
- Approximately **2.98% of orders** had multiple payment records.

### 4. Delivery and Logistics

- Average actual delivery duration was approximately **12.09 days**.
- Median delivery duration was **10 days**.
- Approximately **91.88%** of delivered orders with valid estimated delivery dates arrived earlier than estimated.
- Approximately **1.34%** arrived on the estimated date.
- Approximately **6.77%** arrived later than estimated.
- Alagoas recorded the highest late-delivery rate at approximately **21.41%**.
- Roraima recorded the longest average delivery duration at approximately **28.98 days**, based on a comparatively small order volume.

### 5. Customer Satisfaction

- The overall average review score was approximately **4.09 out of 5**.
- Approximately **77.07% of reviews** received scores of 4 or 5.
- Early deliveries received an average review score of approximately **4.29**.
- On-time deliveries received an average score of approximately **4.03**.
- Late deliveries received a lower average score of approximately **2.27**.
- Customer satisfaction varied across Brazilian states.

---

## Business Recommendations

Based on the observed patterns, the following opportunities could be investigated.

### 1. Improve Customer Retention

The low proportion of repeat customers suggests an opportunity to investigate customer retention.

Potential actions include loyalty programmes, personalised communication and targeted re-engagement campaigns.

### 2. Investigate Regional Performance

São Paulo contributes a substantial proportion of marketplace revenue, while some smaller states show higher average revenue per customer.

The business could investigate regional purchasing behaviour and opportunities for customer acquisition and expansion.

### 3. Maintain a Convenient Payment Experience

Credit cards contribute the largest share of payment value. The marketplace should continue to provide a reliable credit-card experience while maintaining convenient alternative payment options.

### 4. Improve Delivery Reliability

States with higher late-delivery rates could be prioritised for logistics investigation.

Both late-delivery percentages and order volumes should be considered when prioritising operational improvements.

### 5. Investigate the Delivery and Satisfaction Relationship

Late deliveries are associated with substantially lower customer review scores.

The business could investigate logistics issues, communication during delays and delivery partner performance to identify opportunities to improve customer experience.

### 6. Monitor Seller Performance

Seller revenue, order volumes and cancellation rates can support further investigation into seller performance and marketplace operations.

---

## SQL Analysis

SQL was used to investigate practical business questions, including:

- Who are the highest-value customers?
- Which customers have made repeat purchases?
- Which sellers generate the highest revenue?
- Which products are frequently purchased together?
- What proportion of orders have multiple payment records?
- Which customers make a second purchase within 30 days?
- Which product categories have the highest sales and average selling prices?
- How much revenue is generated across customer states?
- Which customers contribute to the highest cumulative share of revenue?
- Which sellers have higher order cancellation rates?

The SQL work demonstrates:

- Joins across multiple related tables.
- Aggregations and grouping.
- Common Table Expressions (CTEs).
- Subqueries.
- Window functions.
- Ranking and cumulative calculations.
- Data validation and relationship checks.

---

## Dimensional Modelling

A dimensional model was developed in MySQL to organise the marketplace data for analytical reporting.

The model includes the following dimension tables:

- `dim_customers`
- `dim_products`
- `dim_sellers`
- `dim_orders`

And fact tables:

- `fact_order_items`
- `fact_payments`
- `fact_reviews`

The model uses primary keys, composite keys and foreign-key relationships to organise the data and support structured business analysis.

---

## Limitations

- The analysis is based on historical data from 2016–2018 and does not represent current marketplace performance.
- Product item revenue is calculated using item prices and does not represent profit or complete marketplace revenue including freight and operating costs.
- Repeat purchase behaviour is measured only within the available observation period.
- Some order records contain missing timestamps or chronological inconsistencies.
- Some states have relatively small order or review counts, which can make comparisons less stable.
- Geolocation records contain repeated postal-code prefixes and exact duplicate coordinates.
- The analysis is descriptive and identifies associations rather than establishing causal relationships.
- Customer and seller recommendations are suggested opportunities for investigation, not proven business outcomes.

---

## Conclusion

This project demonstrates an end-to-end analytical workflow using a multi-table e-commerce dataset.

The analysis covers data understanding, data cleaning, cross-dataset validation, exploratory analysis, SQL business queries and dimensional modelling.

The findings highlight patterns in product sales, customer purchasing behaviour, payment preferences, delivery performance and customer satisfaction.

The project provides a foundation for further business intelligence reporting and interactive dashboard development.

---

## Future Improvements

- Develop an interactive Power BI dashboard to present the key marketplace KPIs and findings.
- Add customer segmentation and cohort retention analysis.
- Extend seller performance analysis with additional operational metrics.
- Build a more detailed delivery performance dashboard.
- Explore customer lifetime value and repeat purchase behaviour.
- Add additional analytical measures and business-focused reporting.

---

## How to Run the Project

### Prerequisites

- Python 3.x
- Jupyter Notebook or Visual Studio Code
- MySQL
- Git

### Install Python dependencies

```bash
pip install pandas numpy matplotlib seaborn jupyter
```

### Set up the dataset

1. Download the Olist Brazilian E-Commerce Public Dataset from Kaggle.
2. Extract the CSV files.
3. Place all nine CSV files inside the project's `data/` directory.
4. Open the project folder in Visual Studio Code.

### Run the Python notebooks

Run the notebooks in the following order:

1. `01_data_understanding.ipynb`
2. `02_data_cleaning.ipynb`
3. `03_sales_performance_analysis.ipynb`

Run each notebook from top to bottom.

The notebooks use relative paths to access the CSV files from the `data/` directory.

### Run the SQL scripts

1. Create the MySQL database and import the required source tables.
2. Run the database setup and validation queries.
3. Execute the business analysis queries.
4. Create and populate the dimensional model.

The SQL scripts use MySQL syntax. Update local file-import paths and database settings to match your environment before executing the setup script.

---

## Author

**Nazreen Shanavaz**

B.Tech Computer Science and Engineering

Areas of interest: Data Analytics, Data Science, Python, SQL and Business Intelligence.

This project is part of my data analytics portfolio and demonstrates practical experience in analysing multi-table business data, identifying patterns and translating findings into business recommendations.