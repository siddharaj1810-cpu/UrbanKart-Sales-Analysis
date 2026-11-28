USE SalesAnalytics;

-- 13. Which acquisition channels bring the highest revenue and most profitable customers?
SELECT 
	c.acquisition_channel,
    COUNT(DISTINCT c.customer_id) AS Total_customers,
    COUNT(DISTINCT o.order_id) AS Total_orders,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)),2) AS Total_revenue,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) - SUM(oi.quantity * p.cost_price),2) AS Gross_profit,
	ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) / NULLIF(COUNT(DISTINCT c.customer_id),0),2) AS Avg_revenue_per_customer
FROM customers c
INNER JOIN orders o
ON o.customer_id = c.customer_id
INNER JOIN order_items oi
ON oi.order_id = o.order_id
INNER JOIN products p 
ON p.product_id = oi.product_id
WHERE o.order_status <> 'Cancelled' AND oi.quantity_issue = 'Valid'
GROUP BY c.acquisition_channel
ORDER BY Total_revenue DESC;

-- 14. Which acquisition channels bring more repeat customers and higher customer value?
WITH cte_customer_detail AS (
	SELECT 
		c.customer_id,
        c.acquisition_channel,
        COUNT(DISTINCT o.order_id) AS Total_orders,
        ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct /100)),2) Total_revenue
	FROM customers c
    INNER JOIN orders o
    ON o.customer_id = c.customer_id
    INNER JOIN order_items oi
    ON oi.order_id = o.order_id
    WHERE o.order_status <> 'Cancelled' AND oi.quantity_issue = 'Valid'
    GROUP BY 
		c.customer_id,
        c.acquisition_channel
)
SELECT 
	acquisition_channel,
	COUNT(customer_id) AS Total_customers,
	SUM(CASE WHEN Total_orders > 1 THEN 1 ELSE 0 END) AS Repeat_customers,
	SUM(CASE WHEN Total_orders = 1 THEN 1 ELSE 0 END) AS Onetime_customers,
	ROUND(SUM(CASE WHEN Total_orders > 1 THEN 1 ELSE 0 END) / NULLIF(COUNT(customer_id),0) * 100,2) AS Repeat_customer_percentage,
	ROUND(SUM(Total_revenue) / NULLIF(COUNT(customer_id),0),2) AS Avg_revenue_per_customer,
	ROUND(SUM(Total_orders) / NULLIF(COUNT(customer_id),0),2) AS Avg_orders_per_customer
FROM cte_customer_detail 
GROUP BY acquisition_channel;