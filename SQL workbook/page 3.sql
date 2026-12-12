#Page 3 : Inventory Analysis

#Current inventory position
select
    count(distinct product_id) as total_products,     #500 sku
    sum(stock_units) as total_stock_units,            #8820
    sum(stock_units <= reorder_point) as products_at_reorder_level,  #60
    sum(stock_units = 0) as out_of_stock_products                    #0
from inventory;

#Stock by category
select
    category,
    count(distinct product_id) as total_products,
    sum(stock_units) as total_stock,
    round(avg(stock_units), 2) as avg_stock
from inventory
group by category
order by total_stock desc;

#Supplier overview 
select
    supplier_name,
    count(distinct product_id) as products_supplied,
    round(avg(lead_time_days), 2) as avg_lead_time,
    round(avg(reliability_score), 2) as avg_reliability,
    round(avg(unit_cost_usd), 2) as avg_unit_cost
from supplier_costs
group by supplier_name
order by avg_reliability desc;

#Business question: Which products may run out of stock, and which products have excess
# inventory relative to sales?
with latest_date as (
    select max(date) as max_date
    from transactions
),
recent_sales as (
    select
        t.product_id,
        sum(t.quantity) as units_sold
    from transactions t
    cross join latest_date d
    where t.date > date_sub(d.max_date, interval 30 day)
      and t.date <= d.max_date
    group by t.product_id
),
product_status as (
    select
        i.product_id,
        case
            when i.stock_units = 0 then 'out of stock'
            when i.stock_units <= i.reorder_point then 'reorder required'
            when coalesce(s.units_sold, 0) = 0 then 'no recent sales'
            when i.stock_units / (s.units_sold / 30.0) <= i.supplier_lead_days
                then 'stockout risk'
            when i.stock_units / (s.units_sold / 30.0) > 90
                then 'possible overstock'
            else 'healthy'
        end as inventory_status
    from inventory i
    left join recent_sales s
        on i.product_id = s.product_id
)
select
    inventory_status,
    count(distinct product_id) as total_products
from product_status
group by inventory_status
order by
    case inventory_status
        when 'out of stock' then 1
        when 'reorder required' then 2
        when 'stockout risk' then 3
        when 'no recent sales' then 4
        when 'possible overstock' then 5
        when 'healthy' then 6
    end;
    
-- reorder required	60
-- stockout risk	91
-- no recent sales	1
-- possible overstock	28
-- healthy	320