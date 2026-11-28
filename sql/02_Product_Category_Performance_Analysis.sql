USE SalesAnalytics;

-- 1. Which product categories generate the most revenue and gross profit?
SELECT 
	p.category,
    ROUND(SUM(oi.unit_price * oi.quantity * (1 - oi.discount_pct / 100)),2) AS Total_revenue,
    ROUND(SUM(p.cost_price * oi.quantity),2) AS Total_cost,
    ROUND(SUM(oi.unit_price * oi.quantity * (1 - oi.discount_pct / 100)) - SUM(p.cost_price * oi.quantity),2) AS Gross_profit,
    ROUND((SUM(oi.unit_price * oi.quantity * (1 - oi.discount_pct / 100)) - SUM(p.cost_price * oi.quantity)) / SUM(oi.unit_price * oi.quantity * (1 - oi.discount_pct / 100)) * 100,2) AS Gross_profit_margin
FROM orders o 
INNER JOIN order_items oi
ON o.order_id = oi.order_id
INNER JOIN products p
ON p.product_id = oi.product_id
WHERE oi.quantity_issue = 'Valid' AND o.order_status <> 'Cancelled'
GROUP BY 
	p.category
ORDER BY 
	Total_revenue DESC;
	
-- 2. Which products generate the highest and lowest gross profit?
SELECT 
	p.product_name,
    p.category,
	SUM(oi.quantity) AS Total_quantity_sold,
    ROUND(SUM(oi.unit_price * oi.quantity * (1 - oi.discount_pct / 100)),2) AS Total_revenue,
    ROUND(SUM(p.cost_price * oi.quantity),2) AS Total_product_cost,
    ROUND(SUM(oi.unit_price * oi.quantity * (1 - oi.discount_pct / 100)) - SUM(p.cost_price * oi.quantity),2) AS Gross_profit,
    ROUND((SUM(oi.unit_price * oi.quantity * (1 - oi.discount_pct / 100)) - SUM(p.cost_price * oi.quantity)) / NULLIF(SUM(oi.unit_price * oi.quantity * (1 - oi.discount_pct / 100)),0) * 100,2) AS Gross_profit_margin
FROM orders o 
INNER JOIN order_items oi
ON o.order_id = oi.order_id
INNER JOIN products p
ON p.product_id = oi.product_id
WHERE oi.quantity_issue = 'Valid' AND o.order_status <> 'Cancelled'
GROUP BY 
	p.product_name,
    p.category
ORDER BY Gross_profit DESC;

-- 3. Which products or categories are being sold at a loss? 
SELECT 
	p.product_name,
    p.category,
    ROUND(SUM(oi.unit_price * oi.quantity * (1 - oi.discount_pct / 100)),2) AS Total_revenue,
    ROUND(SUM(p.cost_price * oi.quantity),2) AS Total_product_cost,
    ROUND(SUM(oi.unit_price * oi.quantity * (1 - oi.discount_pct / 100)) - SUM(p.cost_price * oi.quantity),2) AS Gross_profit,
    ROUND((SUM(oi.unit_price * oi.quantity * (1 - oi.discount_pct / 100)) - SUM(p.cost_price * oi.quantity)) / NULLIF(SUM(oi.unit_price * oi.quantity * (1 - oi.discount_pct / 100)),0) * 100,2) AS Gross_profit_margin
FROM orders o 
INNER JOIN order_items oi
ON o.order_id = oi.order_id
INNER JOIN products p
ON p.product_id = oi.product_id
WHERE oi.quantity_issue = 'Valid' AND o.order_status <> 'Cancelled'
GROUP BY 
	p.product_name,
    p.category
HAVING 
	SUM(p.cost_price * oi.quantity) > SUM(oi.unit_price * oi.quantity * (1 - oi.discount_pct / 100))
ORDER BY Gross_profit_margin;