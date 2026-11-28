USE SalesAnalytics;

-- 9. Who are our most valuable customers based on their spending and purchase frequency?
SELECT
	customer_id,
    customer_name,
    Total_orders,
    Total_spending,
    Avg_order_value,
	RANK() OVER (ORDER BY Total_spending DESC) AS Customer_rank
FROM (
	SELECT 
		c.customer_id,
		c.customer_name,
		COUNT(DISTINCT o.order_id) AS Total_orders,
		ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)),2) AS Total_spending,
		ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) / COUNT(DISTINCT o.order_id),2) AS Avg_order_value 
	FROM customers c
	INNER JOIN orders o
	ON o.customer_id = c.customer_id
	INNER JOIN order_items oi
	ON oi.order_id = o.order_id
	WHERE o.order_status <> 'Cancelled' AND oi.quantity_issue = 'Valid'
	GROUP BY 
		c.customer_id,
		c.customer_name
)t;	

-- 10. How much revenue and profit do repeat customers generate compared with one-time customers?
WITH cte_customer_orders AS (
	SELECT 
		c.customer_id,
        COUNT(DISTINCT o.order_id) AS Total_orders
	FROM customers c
	INNER JOIN orders o
	ON o.customer_id = c.customer_id
    WHERE o.order_status <> 'Cancelled'
    GROUP BY c.customer_id
)
, cte_customer_revenue AS (
	SELECT 
		c.customer_id,
        ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)),2) AS Total_revenue,
		ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) - SUM(oi.quantity * p.cost_price),2) AS Gross_profit
	FROM customers c
	INNER JOIN orders o
	ON c.customer_id = o.customer_id
	INNER JOIN order_items oi
	ON oi.order_id = o. order_id
	INNER JOIN products p
	ON p.product_id = oi.product_id
	WHERE o.order_status <> 'Cancelled' AND oi.quantity_issue = 'Valid'
    GROUP BY c.customer_id
)
SELECT
	CASE 
		WHEN cco.Total_orders = 1 THEN 'One-time'
        ELSE 'Repeat'
	END AS customer_segment,
    SUM(cco.Total_orders) Total_orders,
    COUNT(DISTINCT cco.customer_id) AS Total_customers,
    ROUND(SUM(ccr.Total_revenue),2) AS Total_revenue,
    ROUND(SUM(ccr.Gross_profit),2) AS Gross_profit,
    ROUND(SUM(ccr.Total_revenue) / COUNT(DISTINCT cco.customer_id),2) AS Avg_revenue_per_customer
FROM cte_customer_orders cco
INNER JOIN cte_customer_revenue ccr
ON cco.customer_id = ccr.customer_id
GROUP BY	
	CASE 
		WHEN cco.Total_orders = 1 THEN 'One-time'
        ELSE 'Repeat'
	END
ORDER BY Total_revenue DESC; 

-- 11. Are loyalty members more valuable than non-loyalty members?
SELECT 
	c.loyalty_member,
    COUNT(DISTINCT c.customer_id) AS Total_customers,
    COUNT(DISTINCT o.order_id) AS Total_orders,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)),2) Total_revenue,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) - SUM(oi.quantity * p.cost_price),2) AS Gross_profit,
    ROUND(
		NULLIF(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)),0) / (COUNT(DISTINCT c.customer_id)),2
		) AS Avg_revenue_per_customer
FROM customers c 
INNER JOIN orders o
ON o.customer_id = c.customer_id
INNER JOIN order_items oi
ON oi.order_id = o.order_id
INNER JOIN products p
ON p.product_id = oi.product_id
WHERE o.order_status <> 'Cancelled' AND oi.quantity_issue = 'Valid'
GROUP BY 
	c.loyalty_member
ORDER BY 
	Total_revenue DESC;

-- 12. Which customers have stopped purchasing or are at risk of becoming inactive?
WITH cte_customer_detail AS (
	SELECT 
		c.customer_id,
		c.customer_name, 
		MAX(o.order_date) AS Last_order,
		DATEDIFF((SELECT MAX(order_date) FROM orders WHERE order_status <> 'Cancelled'),MAX(o.order_date)) AS days_since_last_order,
		COUNT(DISTINCT o.order_id) AS Total_orders
	FROM customers c
	INNER JOIN orders o
	ON o.customer_id = c.customer_id
	WHERE o.order_status <> 'Cancelled'
	GROUP BY 
		c.customer_id,
		c.customer_name
)
SELECT 
	customer_id,
    customer_name,
    Last_order,
    days_since_last_order,
    Total_orders,
	CASE 
		WHEN days_since_last_order <= 30 THEN 'Active'
		WHEN days_since_last_order <= 90 THEN 'At risk'
		ELSE 'Inactive'
	END AS Activity_status
FROM cte_customer_detail;