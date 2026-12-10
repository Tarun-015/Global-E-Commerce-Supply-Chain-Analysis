# Page 2: Business Performance & KPI

select
    count(distinct transaction_id) as total_transactions,   #100000
    count(distinct customer_id) as total_customers,         #7977
    sum(quantity) as total_units_sold,                      #232044
    round(sum(revenue_usd), 2) as total_revenue,            #52871960.04
    round(sum(cost_usd), 2) as total_cost,                  #34972173.30
    round(sum(profit_usd), 2) as total_profit,              #17899786.74
    round(avg(revenue_usd), 2) as avg_transaction_revenue,  #528.72
    round(sum(profit_usd) / nullif(sum(revenue_usd), 0) * 100, 2) as profit_margin_pct #33.85
from transactions;

select count(distinct(country)) from customers;  #10
select
    count(*) as total_customers,                        #8000
    sum(is_premium = 'True') as premium_customers,      #1749 
    sum(is_premium = 'False') as non_premium_customers  #6251
from customers;

select
    country,
    count(*) as total_customers
from customers
group by country
order by total_customers desc;
#country-wise share
-- USA: 2,451 (30.64%), UK: 1,214 (15.18%)
-- Germany: 945 (11.81%), France: 828 (10.35%), Canada: 605 (7.56%), Italy: 543 (6.79%)
-- Spain: 478 (5.98%),Netherlands: 367 (4.59%), Australia: 353 (4.41%), Sweden: 216 (2.70%)

#top 10 highest-spending customers ranked by total revenue
select
    c.customer_id,
    concat(c.first_name, ' ', c.last_name) as customer_name,
    c.country,
    count(distinct t.transaction_id) as total_transactions,
    round(sum(t.revenue_usd), 2) as total_revenue,
    round(sum(t.profit_usd), 2) as total_profit
from customers c
join transactions t
on c.customer_id = t.customer_id
group by c.customer_id, customer_name, c.country
order by total_revenue desc
limit 10;

#Revenue by category
select
    category,
    count(distinct product_id) as total_products,
    sum(quantity) as units_sold,
    round(sum(revenue_usd), 2) as total_revenue,
    round(sum(profit_usd), 2) as total_profit
from transactions
group by category
order by total_revenue desc;

#Top 10 products by revenue
select
    p.product_id,
    p.name,
    p.category,
    sum(t.quantity) as units_sold,
    round(sum(t.revenue_usd), 2) as total_revenue,
    round(sum(t.profit_usd), 2) as total_profit
from transactions t
join products p
on t.product_id = p.product_id
group by p.product_id, p.name, p.category
order by total_revenue desc
limit 10;

#Bottom 10 products by profit
select
    p.name,
    p.category,
    round(sum(t.revenue_usd), 2) as total_revenue,
    round(sum(t.profit_usd), 2) as total_profit
from transactions t
join products p
on t.product_id = p.product_id
group by p.product_id, p.name, p.category
order by total_profit asc
limit 10;

#Month-over-month revenue growth
with monthly_sales as (
    select
        date_format(date, '%Y-%m') as month,
        sum(revenue_usd) as revenue
    from transactions
    group by date_format(date, '%Y-%m')
),
sales_growth as (
    select
        month,
        revenue,
        lag(revenue) over (order by month) as previous_month_revenue
    from monthly_sales
)
select
    month,
    round(revenue, 2) as revenue,
    round(previous_month_revenue, 2) as previous_month_revenue,
    round(
        (revenue - previous_month_revenue)
        / nullif(previous_month_revenue, 0) * 100, 2
    ) as growth_pct
from sales_growth
order by month;

#YOY revenue growth
WITH yearly_sales AS (
    SELECT
        YEAR(date) AS year,
        SUM(revenue_usd) AS revenue
    FROM transactions
    GROUP BY YEAR(date)
),
sales_growth AS (
    SELECT
        year,
        revenue,
        LAG(revenue) OVER (ORDER BY year) AS previous_year_revenue
    FROM yearly_sales
)
SELECT
    year,
    ROUND(revenue, 2) AS revenue,
    ROUND(previous_year_revenue, 2) AS previous_year_revenue,
    ROUND(
        (revenue - previous_year_revenue)
        / NULLIF(previous_year_revenue, 0) * 100, 2
    ) AS growth_pct
FROM sales_growth
ORDER BY year;
#2023 -> -0.13%
#2024 -> 0.29%


#Sales channel analysis
select
    channel,
    count(distinct transaction_id) as total_transactions,
    sum(quantity) as units_sold,
    round(sum(revenue_usd), 2) as revenue,
    round(sum(profit_usd), 2) as profit
from transactions
group by channel
order by revenue desc;

select count(distinct(payment_method)) from transactions; #5
#Payment method analysis
select
    payment_method,
    count(distinct transaction_id) as total_transactions,
    round(sum(revenue_usd), 2) as total_revenue,
    round(avg(revenue_usd), 2) as avg_transaction_value
from transactions
group by payment_method
order by total_revenue desc;

select
    count(distinct return_id) as total_returns,    #7126
    count(distinct transaction_id) as returned_transactions,  #7126
    round(sum(refund_amount_usd), 2) as total_refunds,        #3714216.25
    round(avg(refund_amount_usd), 2) as avg_refund            #521.22
from returns;