/*
    =====================================================
            Project: Advanced Data Analytics
    =====================================================
*/
-- Analyze Sales Performance Over time
SELECT   YEAR(fs.order_date) AS year,
         MONTH(fs.order_date) AS month,
         SUM(fs.sales) AS total_sales
FROM     gold.fact_sales AS fs
WHERE    fs.order_date IS NOT NULL
GROUP BY YEAR(fs.order_date), MONTH(fs.order_date)
ORDER BY YEAR(fs.order_date), MONTH(fs.order_date);

--Calculate the total sales per month and the running total sales over time
SELECT t.order_date,
       t.total_sales,
       SUM(t.total_sales) OVER (PARTITION BY t.order_date ORDER BY t.order_date) AS running_total_sales
FROM   (SELECT   DATETRUNC(month, fs.order_date) AS order_date,
                 SUM(fs.sales) AS total_sales
        FROM     gold.fact_sales AS fs
        WHERE    order_date IS NOT NULL
        GROUP BY DATETRUNC(month, fs.order_date)) AS t;

--Analyze the yearly performance of the products by comparing 
--each product's sales to both its average sales performance and the 
--previous year's sales
WITH     yearly_product_sales
AS       (SELECT   YEAR(f.order_date) AS order_year,
                   p.product_name,
                   SUM(f.sales) AS current_sales
          FROM     gold.fact_sales AS f
                   LEFT OUTER JOIN
                   gold.dim_products AS p
                   ON f.product_key = p.product_key
          WHERE    f.order_date IS NOT NULL
          GROUP BY YEAR(f.order_date), p.product_name)
SELECT   yps.order_year,
         yps.product_name,
         yps.current_sales,
         AVG(yps.current_sales) OVER (PARTITION BY yps.product_name) AS avg_sales,
         yps.current_sales - AVG(yps.current_sales) OVER (PARTITION BY yps.product_name) AS difference_in_avg,
         CASE WHEN yps.current_sales - AVG(yps.current_sales) OVER (PARTITION BY yps.product_name) > 0 THEN 'Above Avg' WHEN yps.current_sales - AVG(yps.current_sales) OVER (PARTITION BY yps.product_name) < 0 THEN 'Below Avg' ELSE 'At the Avg' END AS avg_change,
         LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) AS py_sales,
         current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) AS diff_py,
         CASE WHEN current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) > 0 THEN 'Increase' WHEN current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) < 0 THEN 'Decrease' ELSE 'Same' END AS py_change
FROM     yearly_product_sales AS yps
ORDER BY product_name, order_year;

--Which Category contribute the most to the overall sales
WITH     cateogries_sales
AS       (SELECT   p.category,
                   SUM(fs.sales) AS total_sales_by_category
          FROM     gold.fact_sales AS fs
                   LEFT OUTER JOIN
                   gold.dim_products AS p
                   ON fs.product_key = p.product_key
          GROUP BY p.category)
SELECT   cs.category,
         cs.total_sales_by_category,
         SUM(cs.total_sales_by_category) OVER () AS total_sales,
         CONCAT(CAST (ROUND((CAST (cs.total_sales_by_category AS FLOAT) / SUM(cs.total_sales_by_category) OVER ()) * 100, 2) AS VARCHAR), '%') AS category_contribution
FROM     cateogries_sales AS cs
ORDER BY cs.total_sales_by_category DESC;

--Segment Products into cost ranges & count how many products
--fall into each segment
WITH     product_segments
AS       (SELECT product_key,
                 product_name,
                 product_cost,
                 CASE WHEN product_cost < MIN(product_cost) OVER () + (MAX(product_cost) OVER () - MIN(product_cost) OVER ()) / 3.0 THEN 'Low Cost' WHEN product_cost < MIN(product_cost) OVER () + 2.0 * (MAX(product_cost) OVER () - MIN(product_cost) OVER ()) / 3.0 THEN 'Medium Cost' ELSE 'High Cost' END AS cost_range
          FROM   gold.dim_products)
SELECT   cost_range AS category,
         COUNT(cost_range) AS products_count
FROM     product_segments
GROUP BY cost_range;

/*
    =====================================================
            Project: Exploratory Data Analysis (EDA)
    =====================================================
*/
--Find total customers by countries
SELECT   c.country,
         COUNT(*) AS total_customers
FROM     gold.dim_customers AS c
GROUP BY c.country
ORDER BY total_customers DESC;

--Find total customers by gender
SELECT   c.gender,
         COUNT(*) AS total_customers
FROM     gold.dim_customers AS c
GROUP BY c.gender
ORDER BY total_customers DESC;

--Find total products by category
SELECT   p.category,
         COUNT(p.product_key) AS total_products
FROM     gold.dim_products AS p
GROUP BY p.category
ORDER BY total_products DESC;

--What is the average costs in each category?
SELECT   p.category,
         AVG(p.product_cost) AS average_cost
FROM     gold.dim_products AS p
GROUP BY p.category
ORDER BY average_cost DESC;

--What is the total revenue generated for each category?
SELECT   p.category,
         SUM(fs.sales) AS total_revenue
FROM     gold.fact_sales AS fs
         LEFT OUTER JOIN
         gold.dim_products AS p
         ON p.product_key = fs.product_key
GROUP BY p.category;

--Find total revenue is generated by each customer
SELECT   c.customer_key,
         c.first_name,
         c.last_name,
         SUM(fs.sales) AS total_revenue
FROM     gold.fact_sales AS fs
         LEFT OUTER JOIN
         gold.dim_customers AS c
         ON c.customer_key = fs.customer_key
GROUP BY c.customer_key, c.first_name, c.last_name
ORDER BY total_revenue DESC;

--What is the distribution of sold items across countries?
SELECT   c.country,
         SUM(fs.quantity) AS total_sold_items
FROM     gold.fact_sales AS fs
         LEFT OUTER JOIN
         gold.dim_customers AS c
         ON c.customer_key = fs.customer_key
GROUP BY c.country
ORDER BY total_sold_items DESC;

--Which 5 products generate the highest revenue ? 
SELECT   TOP 5 p.product_name,
               SUM(fs.sales) AS total_revenue
FROM     gold.fact_sales AS fs
         LEFT OUTER JOIN
         gold.dim_products AS p
         ON p.product_key = fs.product_key
GROUP BY p.product_name
ORDER BY total_revenue DESC;

--Which 5 products generate the lowest revenue ? 
SELECT   TOP 5 p.product_name,
               SUM(fs.sales) AS total_revenue
FROM     gold.fact_sales AS fs
         LEFT OUTER JOIN
         gold.dim_products AS p
         ON p.product_key = fs.product_key
GROUP BY p.product_name
ORDER BY total_revenue;

-- Group customers into three segments based on their spending behavior:
-- VIP: At least 12 months of history and spending more than €5,000.
-- Regular: At least 12 months of history but spending €5,000 or less.
-- New: Lifespan less than 12 months.
-- And find the total number of customers by each group.
WITH customers_history AS (
    SELECT
        c.customer_key,
        CONCAT(c.first_name, ' ', c.last_name) AS full_name,
        MIN(fs.order_date) AS first_order,
        MAX(fs.order_date) AS last_order,
        DATEDIFF(MONTH, MIN(fs.order_date), MAX(fs.order_date)) AS month_diff,
        SUM(fs.sales) AS total_spending
    FROM gold.fact_sales AS fs
    LEFT JOIN gold.dim_customers AS c
        ON fs.customer_key = c.customer_key
    GROUP BY
        c.customer_key,
        CONCAT(c.first_name, ' ', c.last_name)
),
customer_segments AS (
    SELECT
        customer_key,
        CASE
            WHEN month_diff >= 12 AND total_spending > 5000 THEN 'VIP'
            WHEN month_diff >= 12 AND total_spending <= 5000 THEN 'Regular'
            WHEN month_diff < 12 THEN 'New'
        END AS customer_category
    FROM customers_history
)
SELECT
    customer_category,
    COUNT(customer_key) AS total_customers
FROM customer_segments
GROUP BY customer_category;

