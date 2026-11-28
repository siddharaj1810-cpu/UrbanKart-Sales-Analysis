USE SalesAnalytics;

-- 6. Are discounts reducing our profit? Which discount levels are hurting the business?
SELECT 
    Discount_segments,
    Total_quantity,
    Total_revenue,
    Total_cost,
    Gross_profit,
    ROUND(Gross_profit / NULLIF(Total_revenue,0) * 100, 2) AS GP_margin
FROM (
	SELECT 
		CASE 
			WHEN oi.discount_pct >= 20 THEN 'High' 
			WHEN oi.discount_pct >= 5  THEN 'Medium'
			WHEN oi.discount_pct = 0 THEN 'No discount'
			ELSE 'Low'
		END AS Discount_segments,
		SUM(oi.quantity) AS Total_quantity,
		ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)),2) AS Total_revenue,
		ROUND(SUM(p.cost_price * oi.quantity),2) AS Total_cost,
		ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)) - SUM(p.cost_price * oi.quantity),2) AS Gross_profit
	FROM order_items oi
	INNER JOIN products p
	ON p.product_id = oi.product_id
	INNER JOIN orders o
	ON o.order_id = oi.order_id
    WHERE oi.quantity_issue = 'Valid'
	AND o.order_status <> 'Cancelled'
	GROUP BY 
		CASE 
			WHEN oi.discount_pct >= 20 THEN 'High' 
			WHEN oi.discount_pct >= 5  THEN 'Medium'
			WHEN oi.discount_pct = 0 THEN 'No discount'
			ELSE 'Low'
		END
)t
ORDER BY GP_margin DESC;