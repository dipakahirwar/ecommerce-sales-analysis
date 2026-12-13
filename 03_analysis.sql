-- Q1. Overall KPIs: orders, revenue, profit, average order value
WITH sales AS (SELECT o.order_id,o.customer_id,o.order_date,p.product_name,p.category,
 i.quantity*i.unit_price*(100-i.discount_pct)/100.0 AS revenue,
 i.quantity*(i.unit_price*(100-i.discount_pct)/100.0-p.unit_cost) AS profit, i.discount_pct
 FROM orders o JOIN order_items i ON i.order_id=o.order_id JOIN products p ON p.product_id=i.product_id WHERE o.status='Delivered')
SELECT COUNT(DISTINCT order_id) orders, ROUND(SUM(revenue)) revenue, ROUND(SUM(profit)) profit, ROUND(SUM(revenue)/COUNT(DISTINCT order_id)) aov FROM sales;

-- Q2. Monthly revenue and month-over-month growth
WITH sales AS (SELECT o.order_id,o.customer_id,o.order_date,p.product_name,p.category,
 i.quantity*i.unit_price*(100-i.discount_pct)/100.0 AS revenue,
 i.quantity*(i.unit_price*(100-i.discount_pct)/100.0-p.unit_cost) AS profit, i.discount_pct
 FROM orders o JOIN order_items i ON i.order_id=o.order_id JOIN products p ON p.product_id=i.product_id WHERE o.status='Delivered')
, m AS (SELECT substr(order_date,1,7) month, SUM(revenue) r FROM sales GROUP BY 1) SELECT month, ROUND(r) revenue, ROUND(100.0*(r-LAG(r) OVER(ORDER BY month))/LAG(r) OVER(ORDER BY month),1) mom_pct FROM m ORDER BY month;

-- Q3. Category revenue and profit margin
WITH sales AS (SELECT o.order_id,o.customer_id,o.order_date,p.product_name,p.category,
 i.quantity*i.unit_price*(100-i.discount_pct)/100.0 AS revenue,
 i.quantity*(i.unit_price*(100-i.discount_pct)/100.0-p.unit_cost) AS profit, i.discount_pct
 FROM orders o JOIN order_items i ON i.order_id=o.order_id JOIN products p ON p.product_id=i.product_id WHERE o.status='Delivered')
SELECT category, ROUND(SUM(revenue)) revenue, ROUND(SUM(profit)) profit, ROUND(100.0*SUM(profit)/SUM(revenue),1) margin_pct FROM sales GROUP BY 1 ORDER BY revenue DESC;

-- Q4. Top 3 products by revenue in each category
WITH sales AS (SELECT o.order_id,o.customer_id,o.order_date,p.product_name,p.category,
 i.quantity*i.unit_price*(100-i.discount_pct)/100.0 AS revenue,
 i.quantity*(i.unit_price*(100-i.discount_pct)/100.0-p.unit_cost) AS profit, i.discount_pct
 FROM orders o JOIN order_items i ON i.order_id=o.order_id JOIN products p ON p.product_id=i.product_id WHERE o.status='Delivered')
, t AS (SELECT category,product_name,SUM(revenue) r, RANK() OVER(PARTITION BY category ORDER BY SUM(revenue) DESC) rnk FROM sales GROUP BY 1,2) SELECT category,product_name,ROUND(r) revenue,rnk FROM t WHERE rnk<=3 ORDER BY category,rnk;

-- Q5. City performance
WITH sales AS (SELECT o.order_id,o.customer_id,o.order_date,p.product_name,p.category,
 i.quantity*i.unit_price*(100-i.discount_pct)/100.0 AS revenue,
 i.quantity*(i.unit_price*(100-i.discount_pct)/100.0-p.unit_cost) AS profit, i.discount_pct
 FROM orders o JOIN order_items i ON i.order_id=o.order_id JOIN products p ON p.product_id=i.product_id WHERE o.status='Delivered')
SELECT c.city, COUNT(DISTINCT s.customer_id) buyers, ROUND(SUM(s.revenue)) revenue, ROUND(SUM(s.revenue)/COUNT(DISTINCT s.customer_id)) revenue_per_buyer FROM sales s JOIN customers c ON c.customer_id=s.customer_id GROUP BY 1 ORDER BY revenue DESC;

-- Q6. Repeat customer rate
WITH sales AS (SELECT o.order_id,o.customer_id,o.order_date,p.product_name,p.category,
 i.quantity*i.unit_price*(100-i.discount_pct)/100.0 AS revenue,
 i.quantity*(i.unit_price*(100-i.discount_pct)/100.0-p.unit_cost) AS profit, i.discount_pct
 FROM orders o JOIN order_items i ON i.order_id=o.order_id JOIN products p ON p.product_id=i.product_id WHERE o.status='Delivered')
, t AS (SELECT customer_id, COUNT(DISTINCT order_id) n FROM sales GROUP BY 1) SELECT COUNT(*) buyers, SUM(CASE WHEN n>1 THEN 1 ELSE 0 END) repeat_buyers, ROUND(100.0*SUM(CASE WHEN n>1 THEN 1 ELSE 0 END)/COUNT(*),1) repeat_pct FROM t;

-- Q7. Revenue share of top 20% customers
WITH sales AS (SELECT o.order_id,o.customer_id,o.order_date,p.product_name,p.category,
 i.quantity*i.unit_price*(100-i.discount_pct)/100.0 AS revenue,
 i.quantity*(i.unit_price*(100-i.discount_pct)/100.0-p.unit_cost) AS profit, i.discount_pct
 FROM orders o JOIN order_items i ON i.order_id=o.order_id JOIN products p ON p.product_id=i.product_id WHERE o.status='Delivered')
, t AS (SELECT customer_id,SUM(revenue) r FROM sales GROUP BY 1), n AS (SELECT r, NTILE(5) OVER(ORDER BY r DESC) q FROM t) SELECT ROUND(100.0*SUM(CASE WHEN q=1 THEN r END)/SUM(r),1) top20_share_pct FROM n;

-- Q8. Margin by discount level
WITH sales AS (SELECT o.order_id,o.customer_id,o.order_date,p.product_name,p.category,
 i.quantity*i.unit_price*(100-i.discount_pct)/100.0 AS revenue,
 i.quantity*(i.unit_price*(100-i.discount_pct)/100.0-p.unit_cost) AS profit, i.discount_pct
 FROM orders o JOIN order_items i ON i.order_id=o.order_id JOIN products p ON p.product_id=i.product_id WHERE o.status='Delivered')
SELECT discount_pct, COUNT(*) line_items, ROUND(100.0*SUM(profit)/SUM(revenue),1) margin_pct FROM sales GROUP BY 1 ORDER BY 1;

-- Q9. Return and cancellation rate by category (line items)
SELECT p.category, ROUND(100.0*SUM(CASE WHEN o.status='Returned' THEN 1 ELSE 0 END)/COUNT(*),1) return_pct, ROUND(100.0*SUM(CASE WHEN o.status='Cancelled' THEN 1 ELSE 0 END)/COUNT(*),1) cancel_pct FROM orders o JOIN order_items i ON i.order_id=o.order_id JOIN products p ON p.product_id=i.product_id GROUP BY 1 ORDER BY return_pct DESC;

-- Q10. RFM-style customer segments
WITH sales AS (SELECT o.order_id,o.customer_id,o.order_date,p.product_name,p.category,
 i.quantity*i.unit_price*(100-i.discount_pct)/100.0 AS revenue,
 i.quantity*(i.unit_price*(100-i.discount_pct)/100.0-p.unit_cost) AS profit, i.discount_pct
 FROM orders o JOIN order_items i ON i.order_id=o.order_id JOIN products p ON p.product_id=i.product_id WHERE o.status='Delivered')
, t AS (SELECT customer_id, CAST(julianday('2025-12-31')-julianday(MAX(order_date)) AS INT) recency, COUNT(DISTINCT order_id) freq, SUM(revenue) money FROM sales GROUP BY 1), s AS (SELECT *, CASE WHEN recency<=60 AND freq>=8 THEN 'Champions' WHEN freq>=5 AND recency<=120 THEN 'Loyal' WHEN recency>120 THEN 'At risk' ELSE 'Regular' END segment FROM t) SELECT segment, COUNT(*) customers, ROUND(SUM(money)) revenue FROM s GROUP BY 1 ORDER BY revenue DESC;
