# Retail Sales Ranking & Running Total Analysis

An end-to-end SQL data analysis project exploring retail sales performance, customer value, product hierarchy rankings, and cumulative revenue growth using **SQL Window Functions** in **DB Browser for SQLite**.

---

## 1. Business Problem

As a Junior Data Analyst supporting a retail company operating across **Furniture**, **Office Supplies**, and **Technology**, management requires clear, data-driven visibility into sales performance to guide inventory planning, regional resource allocation, and customer retention strategies.

Specifically, leadership needs answers to five core business questions:

1. **Customer Ranking:** Who are the top 10 customers generating the highest total sales?
2. **Category & Sub-Category Ranking:** How do product sub-categories rank by total revenue, and what is the top-selling product within each category?
3. **Monthly Cumulative Sales:** How do cumulative sales (running total) grow from month to month over time?
4. **Regional Performance Comparison:** How does each geographical region compare in total sales contribution?
5. **Month-over-Month (MoM) Dynamics:** Which months experience the sharpest increases or decreases in revenue compared to the previous month?

---

## 2. Dataset Source & Attribution

### Dataset Overview

- **Dataset Name:** Tableau Sample Superstore (Classic Version)
- **Scale & Structure:** Approximately **9,994 rows** and **21 columns** in the primary `Orders` table.
- **Description:** A simulated retail transaction dataset capturing line-item order details, including order and shipping dates, customer information, product hierarchies (Category, Sub-Category, Product Name), geographical regions, sales revenue, discounts, quantities, and profit.
- **Reference Location Context:** Officeworks Braddon - 30 Mort St, Braddon ACT 2612, Australia

### Official Sources & Documentation

- **Official Source:** [Tableau — Sample Data](https://www.tableau.com/learn/articles/free-public-data-sets)
- **Documentation:** [Find Good Data Sets — Tableau](https://www.tableau.com/learn/articles/free-public-data-sets)
- **Data Characteristics:** Per Tableau documentation, the Sample Superstore dataset tracks transactional records at the line-item level across dates, customers, product categories, regions, sales, and profit.

### Licensing & Usage Notice

> Tableau provides this dataset strictly as sample data for educational, training, and demonstration purposes. There is no explicit open license declaring this dataset as Public Domain or CC BY. Proper attribution to Tableau must be maintained when using this dataset for practice or portfolio projects, and users should review Tableau's terms of service before redistributing raw dataset files.

---

## 3. Tools Used

- **Database Management & SQL Execution:** **DB Browser for SQLite** (used for importing CSV data, schema inspection, data validation, and executing SQLite window function queries).
- **SQL Dialect:** SQLite (SQL:2011 Window Functions support).
- **Documentation & Reporting:** Markdown.

---

## 4. Data Cleaning & Preparation

Before running analytical queries in **DB Browser for SQLite**, the following data preparation and validation steps were performed on the `Orders` table:

1. **Table Import & Schema Verification:** Imported the raw CSV dataset into SQLite as the `orders` table and verified column data types (`REAL` for `Sales`, `Profit`, and `Discount`; `INTEGER` for `Quantity` and `Row ID`; `TEXT` for dates and categorical dimensions).
2. **Missing & Null Value Inspection:** Checked critical analytical fields (`Order ID`, `Order Date`, `Customer Name`, `Category`, `Sub-Category`, `Region`, and `Sales`) to ensure zero `NULL` or blank records existed that could skew aggregations.
3. **Duplicate Row Verification:** Validated transactional uniqueness across `Row ID` and `Order ID` + `Product ID` combinations to prevent double-counting line-item revenue.
4. **Date Standardization:** Standardized `Order Date` strings (originally formatted as `MM/DD/YYYY` or `YYYY-MM-DD`) using SQLite string/date parsing (`substr()` / `strftime()`) so records could be reliably grouped and ordered chronologically by Year (`YYYY`) and Month (`YYYY-MM`).

---

## 5. Explanation of SQL Window Functions

Unlike standard `GROUP BY` aggregations that collapse multiple rows into a single summary output, **Window Functions** perform calculations across a set of table rows related to the current row while preserving individual row granularity.

Key clauses and functions utilized in this project:

- **`OVER (...)`:** Defines the "window" (subset of rows) for the calculation.
- **`PARTITION BY`:** Divides the result set into distinct partitions (e.g., by `Category`) so calculations reset independently for each group.
- **`ORDER BY` (inside `OVER`):** Establishes the logical sequence of rows within each partition (essential for rankings, running totals, and time-series offsets).
- **`RANK()` vs. `DENSE_RANK()`:**
  - `RANK()` assigns a rank to each row within a partition, leaving gaps in numbering when ties occur (e.g., `1, 2, 2, 4`).
  - `DENSE_RANK()` assigns consecutive ranks without gaps during ties (e.g., `1, 2, 2, 3`).
- **`SUM() OVER (ORDER BY ... ROWS UNBOUNDED PRECEDING)`:** Calculates a running total by summing values from the first row of the partition up to the current row.
- **`LAG(column, 1)`:** Accesses data from the preceding row in the ordered window without requiring a self-join, enabling clean Month-over-Month (MoM) variance calculations.

---

## 6. SQL Queries

### Query 1: Top 10 Customers by Total Sales

```sql
SELECT
    customer_id,
    customer_name,
    ROUND(SUM(sales), 2) AS total_sales,
    RANK() OVER (ORDER BY SUM(sales) DESC) AS sales_rank,
    DENSE_RANK() OVER (ORDER BY SUM(sales) DESC) AS dense_sales_rank
FROM orders
GROUP BY customer_id, customer_name
ORDER BY sales_rank ASC
LIMIT 10;
```

### Query 2A: Sub-Category Ranking by Total Sales

```sql
SELECT
    category,
    sub_category,
    ROUND(SUM(sales), 2) AS total_sales,
    RANK() OVER (ORDER BY SUM(sales) DESC) AS overall_rank,
    RANK() OVER (PARTITION BY category ORDER BY SUM(sales) DESC) AS category_rank
FROM orders
GROUP BY category, sub_category
ORDER BY overall_rank ASC;
```

### Query 2B: Top-Selling Product Within Each Category

```sql
WITH product_sales AS (
    SELECT
        category,
        product_name,
        ROUND(SUM(sales), 2) AS total_sales,
        DENSE_RANK() OVER (
            PARTITION BY category
            ORDER BY SUM(sales) DESC
        ) AS product_rank
    FROM orders
    GROUP BY category, product_name
)
SELECT
    category,
    product_name,
    total_sales,
    product_rank
FROM product_sales
WHERE product_rank = 1
ORDER BY total_sales DESC;
```

### Query 3: Monthly Cumulative Sales (Running Total)

```sql
WITH monthly_revenue AS (
    SELECT
        strftime('%Y-%m', order_date) AS year_month,
        ROUND(SUM(sales), 2) AS monthly_sales
    FROM orders
    GROUP BY strftime('%Y-%m', order_date)
)
SELECT
    year_month,
    monthly_sales,
    ROUND(
        SUM(monthly_sales) OVER (
            ORDER BY year_month ASC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ), 2
    ) AS cumulative_sales
FROM monthly_revenue
ORDER BY year_month ASC;
```

### Query 4: Regional Sales Performance & Market Share

```sql
SELECT
    region,
    ROUND(SUM(sales), 2) AS total_sales,
    RANK() OVER (ORDER BY SUM(sales) DESC) AS region_rank,
    ROUND(
        SUM(sales) * 100.0 / SUM(SUM(sales)) OVER (), 2
    ) AS pct_of_total_sales
FROM orders
GROUP BY region
ORDER BY region_rank ASC;
```

### Query 5: Month-over-Month (MoM) Sales Growth & Variance

```sql
WITH monthly_revenue AS (
    SELECT
        strftime('%Y-%m', order_date) AS year_month,
        ROUND(SUM(sales), 2) AS monthly_sales
    FROM orders
    GROUP BY strftime('%Y-%m', order_date)
)
SELECT
    year_month,
    monthly_sales,
    LAG(monthly_sales, 1) OVER (ORDER BY year_month ASC) AS prev_month_sales,
    ROUND(
        monthly_sales - LAG(monthly_sales, 1) OVER (ORDER BY year_month ASC), 2
    ) AS mom_difference,
    ROUND(
        (monthly_sales - LAG(monthly_sales, 1) OVER (ORDER BY year_month ASC)) * 100.0 /
        LAG(monthly_sales, 1) OVER (ORDER BY year_month ASC), 2
    ) AS mom_pct_change
FROM monthly_revenue
ORDER BY year_month ASC;
```

---

## 7. Screenshots of Analysis Results

Below are the query execution outputs captured directly from **DB Browser for SQLite**:

### 1. Top 10 Customers by Total Sales

![top_10_customers](/screenshots/customer_ranking_by_total_sales.png)

### 2. Category & Sub-Category Sales Rankings

![category_subcategory_ranking](/json/product_ranking_within_each_category.json)

### 3. Monthly Cumulative Sales (Running Total)

![monthly_cumulative_sales](/screenshots/monthly_running_total_and_cumulative_sales.png)

### 4. Regional Performance Comparison

![regional_performance](/screenshots/sales_summary.png)

### 5. Month-over-Month (MoM) Sales Comparison

![mom_sales_comparison](/screenshots/month_over_month_comparison_with.png)

---

## 8. Validated Insights

1. **High-Value Customer Concentration:**
   - **Sean Miller** is the #1 customer by total revenue (**$25,043.05**), followed by **Tamara Chand** (**$19,052.22**) and **Raymond Buch** (**$15,117.34**). Each of the top 10 customers generated over **$12,100** in gross sales, making them key targets for VIP account management.
2. **Product & Category Leaders:**
   - Across all sub-categories, **Phones** (~$330,007) and **Chairs** (~$328,449) dominate overall sales, whereas **Fasteners** (~$3,024) generate the lowest revenue.
   - Within individual categories (`PARTITION BY category`), the top-grossing products are the **Canon imageCLASS 2200 Advanced Copier** (~$61,600 in _Technology_), **Fellowes PB500 Electric Punch Plastic Comb Binding Machine** (~$27,453 in _Office Supplies_), and **HON 5400 Series Task Chairs for Big and Tall** (~$21,870 in _Furniture_).
3. **Consistent Cumulative Growth with Q4 Acceleration:**
   - Total cumulative sales reach approximately **$2.29M** over the 4-year period. The running total trajectory steepens sharply every **Q4 (September–December)**, confirming strong seasonal year-end demand.
4. **West & East Regional Dominance:**
   - **West** ranks #1 (~$725,458 / **31.6%** of total sales), followed by **East** (~$678,781 / **29.5%**), **Central** (~$501,240 / **21.8%**), and **South** (~$391,722 / **17.1%**). Together, the West and East regions account for **over 61%** of total company revenue.
5. **Predictable Month-over-Month Seasonality:**
   - Using `LAG()`, the sharpest MoM revenue surges consistently occur in **March** (post-winter rebound), **September** (Q3 close), and **November** (peak holiday procurement), while **January** and **February** experience the steepest MoM contractions immediately following December peaks.

---

## 9. Analytical Limitations

- **Simulated Dataset:** The Tableau Sample Superstore dataset contains fictional retail transactions designed for training and demonstration; patterns do not reflect live market dynamics.
- **Gross Sales vs. Net Profitability:** All rankings and running totals evaluate **Sales (gross revenue)** rather than **Profit**. High revenue does not guarantee profitability—for example, _Tables_ ranks 4th in sub-category sales (~$206,965) but frequently generates negative net profit due to aggressive discounting.
- **Customer Revenue vs. Margin Contribution:** Top-ranking customers by gross sales may rely heavily on promotional discounts, meaning top-line revenue rank does not automatically reflect net profit contribution.
- **Descriptive Accumulation Only:** The running total (`SUM() OVER`) tracks historical cumulative sales within the dataset's timeframe and does not serve as a predictive or statistical forecasting model.
- **Tie-Handling Behavior:** Depending on business reporting preferences, `RANK()` introduces numerical gaps after tied values (`1, 2, 2, 4`), whereas `DENSE_RANK()` preserves consecutive numbering (`1, 2, 2, 3`). Both were evaluated to ensure accurate tier classification.
