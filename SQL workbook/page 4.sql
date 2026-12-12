#Customer retention and repeat purchases
-- Business question: How many customers return to purchase again, and how long does it take
-- them to make another purchase? 
with customer_orders as (
    select
        customer_id,
        date,
        count(distinct transaction_id) as transactions
    from transactions
    group by customer_id, date
),
customer_sequence as (
    select
        customer_id,
        date,
        row_number() over (
            partition by customer_id
            order by date
        ) as order_number,
        datediff(
            date,
            lag(date) over (
                partition by customer_id
                order by date
            )
        ) as days_between_orders
    from customer_orders
)
select
    count(distinct customer_id) as total_customers,
    count(distinct case
        when order_number >= 2 then customer_id
    end) as repeat_customers,
    round(
        count(distinct case
            when order_number >= 2 then customer_id
        end) * 100.0 / count(distinct customer_id),
        2
    ) as repeat_purchase_rate,
    round(avg(days_between_orders), 2) as avg_days_between_orders
from customer_sequence;

-- total customer : 7977
-- repeat customer : 7855
-- repeat purchase rate : 98.47%
-- avg days b/w order : 73(approx)

-- high retentation rate