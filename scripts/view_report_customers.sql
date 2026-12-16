
/*
===============================================================================
Customer Report
===============================================================================

Purpose:
    - This report consolidates key customer metrics and behaviors.

Highlights:
    1. Gathers essential fields such as names, ages, and transaction details.
    2. Segments customers into categories (VIP, Regular, New) and age groups.
    3. Aggregates customer-level metrics:
        - total orders
        - total sales
        - total quantity purchased
        - total products
        - lifespan (in months)
    4. Calculates valuable KPIs:
        - recency (months since last order)
        - average order value
        - average monthly spend

===============================================================================
*/
CREATE OR ALTER VIEW gold.report_customers AS
WITH base_query AS
(
    -- Retrieve customer and transaction details
    SELECT
        fs.order_number,
        fs.product_key,
        fs.order_date,
        fs.sales AS sales_amount,
        fs.quantity,
        c.customer_key,
        c.customer_number,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        DATEDIFF(YEAR, c.birth_date, GETDATE()) AS age
    FROM gold.fact_sales AS fs
    LEFT JOIN gold.dim_customers AS c
        ON fs.customer_key = c.customer_key
),

customer_aggregation AS
(
    -- Aggregate transaction data at the customer level
    SELECT
        customer_key,
        customer_number,
        customer_name,
        age,
        COUNT(DISTINCT order_number) AS total_orders,
        SUM(sales_amount) AS total_sales,
        SUM(quantity) AS total_quantity,
        COUNT(DISTINCT product_key) AS total_products,
        MAX(order_date) AS last_order,
        DATEDIFF(MONTH, MIN(order_date), MAX(order_date)) AS monthly_span
    FROM base_query
    GROUP BY
        customer_key,
        customer_number,
        customer_name,
        age
)

-- Calculate customer segments and KPIs
SELECT
    customer_key,
    customer_number,
    customer_name,
    age,

    -- Group customers by age
    CASE
        WHEN age < 20 THEN 'Under 20'
        WHEN age BETWEEN 20 AND 29 THEN '20-29'
        WHEN age BETWEEN 30 AND 39 THEN '30-39'
        WHEN age BETWEEN 40 AND 49 THEN '40-49'
        ELSE '50 and above'
    END AS age_group,

    -- Classify customers based on lifespan and total spending
    CASE
        WHEN monthly_span >= 12 AND total_sales > 5000 THEN 'VIP'
        WHEN monthly_span >= 12 AND total_sales <= 5000 THEN 'Regular'
        ELSE 'New'
    END AS customer_segment,

    -- Calculate customer activity and spending KPIs
    DATEDIFF(MONTH, last_order, GETDATE()) AS recency,
    total_orders,
    total_sales,
    total_quantity,
    total_products,
    monthly_span,

    -- Calculate average order value
    CASE
        WHEN total_orders = 0 THEN 0
        ELSE total_sales / total_orders
    END AS avg_order_value,

    -- Calculate average monthly spending
    CASE
        WHEN monthly_span = 0 THEN 0
        ELSE total_sales / monthly_span
    END AS avg_monthly_spending

FROM customer_aggregation;
