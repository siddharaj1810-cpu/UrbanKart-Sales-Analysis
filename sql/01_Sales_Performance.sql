USE SalesAnalytics;

-- 1. Which months and years generate the highest revenue and gross profit?
SELECT 
	YEAR(o.order_date) AS Years,
    MONTH(o.order_date) AS Months,
    ROUND(SUM(oi.unit_price * oi.quantity * (1 - oi.discount_pct / 100)),2) AS Monthly_revenue,
    ROUND(SUM(p.cost_price * oi.quantity),2) AS Total_cost,
    ROUND(SUM(oi.unit_price * oi.quantity * (1 - oi.discount_pct / 100)) - SUM(p.cost_price * oi.quantity),2) AS Gross_profit
FROM orders o 
INNER JOIN order_items oi
ON o.order_id = oi.order_id
INNER JOIN products p
ON p.product_id = oi.product_id
WHERE oi.quantity_issue = 'Valid' AND o.order_status <> 'Cancelled'
GROUP BY 
	YEAR(o.order_date),
    MONTH(o.order_date)
ORDER BY 
	Monthly_revenue DESC;
	
-- 2. Which cities bring the highest revenue and number of orders?
SELECT 
	c.city,
    COUNT(DISTINCT o.order_id) AS Total_orders,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)),2) AS Total_revenue,
    ROUND(SUM(oi.unit_price * oi.quantity * (1 - oi.discount_pct / 100)) - SUM(p.cost_price * oi.quantity),2) AS Gross_profit
FROM customers c
INNER JOIN orders o 
ON o.customer_id = c.customer_id
INNER JOIN order_items oi
ON oi.order_id = o.order_id
INNER JOIN products p
ON p.product_id = oi.product_id
WHERE o.order_status <> 'Cancelled' AND oi.quantity_issue = 'Valid'
GROUP BY c.city
ORDER BY Total_revenue DESC;

