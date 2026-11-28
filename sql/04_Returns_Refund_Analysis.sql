USE SalesAnalytics;

-- 7. How much money are we losing because of product returns and refunds?
SELECT
	COUNT(return_id) AS Total_returned_items,
    ROUND(SUM(refund_amount),2) AS Total_recorded_refund_amount,
    ROUND(AVG(refund_amount),2) AS Avg_refund_amount,
    (
	SELECT 
		COUNT(return_id)
	FROM returns
    WHERE refund_status = 'Available'
    ) AS No_available_refunds,
    (
	SELECT 
		COUNT(return_id)
	FROM returns
    WHERE refund_status = 'Unknown'
    ) AS No_missing_refunds
FROM returns;

-- 8. Which products and categories have the highest return rates?
WITH cte_quantity_sold AS (
	SELECT 	
		p.product_id,
		p.product_name,
		p.category,
		SUM(oi.quantity) AS Total_quantity_sold
	FROM products p 
	INNER JOIN order_items oi
	ON oi.product_id = p.product_id
	INNER JOIN orders o
	ON o.order_id = oi.order_id
	WHERE oi.quantity_issue = 'Valid' AND o.order_status <> 'Cancelled'
	GROUP BY 
		p.product_id,
		p.product_name,
		p.category
),
cte_returned_items AS (
	SELECT 
		p.product_id,
		p.product_name,
		p.category,
        SUM(oi.quantity) AS Total_returned_items
	FROM products p 
	INNER JOIN order_items oi
	ON oi.product_id = p.product_id
	INNER JOIN returns r
	ON r.order_item_id = oi.order_item_id
	INNER JOIN orders o
	ON o.order_id = oi.order_id
	WHERE oi.quantity_issue = 'Valid' AND o.order_status <> 'Cancelled'
	GROUP BY 
		p.product_id,
		p.product_name,
		p.category
)

SELECT 
	cqs.product_name,
    cqs.category,
    cqs.Total_quantity_sold,
    cri.Total_returned_items,
    ROUND(cri.Total_returned_items / NULLIF(cqs.Total_quantity_sold,0) * 100,2) AS Return_rate
FROM cte_quantity_sold cqs
LEFT JOIN cte_returned_items cri
ON cqs.product_id = cri.product_id
ORDER BY return_rate DESC;