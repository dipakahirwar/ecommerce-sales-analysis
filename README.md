# E-commerce Sales Analysis (SQL)

Analysis of one year (2025) of orders for an online store: where revenue and profit come from, who buys, and what hurts margin.

> **Data note:** the dataset is synthetic (generated for practice). Customers, products and results are not from a real business.

## Tables
`customers` → `orders` → `order_items` ← `products` (400 customers, 40 products, 3,000 orders)

## Key findings
Revenue and profit count delivered orders only.
- 2,570 delivered orders, ₹69.3 lakh revenue, ₹22.8 lakh profit, average order value ₹2,697.
- October was the peak month (₹9.6 lakh, +59.9% over September).
- Electronics brought the most revenue (₹31.5 lakh) at a 24.1% margin; Beauty had the best margin (52.4%).
- Margin fell from 36.8% with no discount to 21.0% at 20% discount.
- The top 20% of customers gave 45.1% of revenue.

## Recommendations
- Test lower caps on deep discounts, watching order volume as well as margin.
- Promote high-margin Beauty and Fashion alongside Electronics.
- Plan stock and campaigns ahead of October.
- Build a retention offer for the "At risk" segment (37 customers).

## SQL used
Joins, CTEs, aggregations, CASE, window functions (LAG, RANK, NTILE), RFM-style segmentation.

## How to run (SQLite)
    sqlite3 shop.db < 01_schema.sql
    sqlite3 shop.db < 02_data.sql
    sqlite3 -header -column shop.db < 03_analysis.sql

Outputs are in [RESULTS.md](RESULTS.md).
