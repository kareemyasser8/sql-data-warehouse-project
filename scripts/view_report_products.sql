/*
===============================================================================
Product Report
===============================================================================

Purpose:
    - This report consolidates key product metrics and behaviors.

Highlights:
    1. Gathers essential fields such as product name, category, subcategory, and cost.
    2. Segments products by revenue to identify High-Performers, Mid-Range, or Low-Performers.
    3. Aggregates product-level metrics:
        - total orders
        - total sales
        - total quantity sold
        - total customers (unique)
        - lifespan (in months)
    4. Calculates valuable KPIs:
        - recency (months since last sale)
        - average order revenue (AOR)
        - average monthly revenue

===============================================================================
*/

CREATE OR ALTER VIEW gold.report_products
AS

WITH base_query AS
(
    -- Retrieve product and transaction details
    SELECT
        p.product_key,
        p.product_name,
        p.category,
        p.subcategory,
        p.product_cost,
        fs.customer_key,
        fs.order_number,
        fs.sales,
        fs.quantity,
        fs.order_date
    FROM gold.fact_sales AS fs
    LEFT JOIN gold.dim_products AS p
        ON fs.product_key = p.product_key
    WHERE fs.order_date IS NOT NULL
),

product_aggregations AS
(
    -- Aggregate sales metrics at the product level
    SELECT
        product_key,
        product_name,
        category,
        subcategory,
        product_cost,
        DATEDIFF(MONTH, MIN(order_date), MAX(order_date)) AS life_span,
        MAX(order_date) AS last_order,
        COUNT(DISTINCT order_number) AS total_orders,
        COUNT(DISTINCT customer_key) AS total_customers,
        SUM(sales) AS total_sales,
        SUM(quantity) AS total_quantity
    FROM base_query
    GROUP BY
        product_key,
        product_name,
        category,
        subcategory,
        product_cost
)

-- Calculate product segments and KPIs
SELECT
    product_key,
    product_name,
    category,
    subcategory,
    product_cost,
    total_orders,
    total_sales,

    -- Classify products based on total revenue
    CASE
        WHEN total_sales >= 10000 THEN 'High-Performers'
        WHEN total_sales >= 1000 THEN 'Mid-Range'
        ELSE 'Low-Performers'
    END AS product_group,

    total_quantity,
    total_customers,
    life_span,
    last_order,

    -- Calculate product activity and revenue KPIs
    DATEDIFF(MONTH, last_order, GETDATE()) AS recency,

    -- Calculate average order revenue
    CASE
        WHEN total_orders = 0 THEN 0
        ELSE total_sales / total_orders
    END AS avg_order_revenue,

    -- Calculate average monthly revenue
    CASE
        WHEN life_span = 0 THEN total_sales
        ELSE total_sales / life_span
    END AS avg_month_revenue,

    -- Calculate average selling price per unit
    CASE
        WHEN total_quantity = 0 THEN 0
        ELSE total_sales / total_quantity
    END AS product_avg_price

FROM product_aggregations;
