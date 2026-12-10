#Page 1: Data Cleaning & Schema Understanding
create database lenskart_proj;
use lenskart_proj;
show tables;

describe customers;
describe transactions;
describe products;
describe inventory;
describe supplier_costs;
describe returns;


select * from customers limit 5;
select * from transactions limit 5;
select * from products limit 5;
select * from inventory limit 5;
select * from supplier_costs limit 5;
select * from returns limit 5;

alter table customers
modify customer_id varchar(50),
modify registration_date date,
modify email varchar(255);

alter table products
modify product_id varchar(50),
modify unit_price_usd decimal(12,2),
modify unit_cost_usd decimal(12,2),
modify weight_kg decimal(10,3),
modify launch_date date;

alter table inventory
modify product_id varchar(50),
modify last_restock_date date;

alter table supplier_costs
modify product_id varchar(50),
modify unit_cost_usd decimal(12,2),
modify ordering_cost_usd decimal(12,2),
modify annual_holding_cost_usd decimal(12,2),
modify holding_cost_pct decimal(6,2),
modify reliability_score decimal(6,2);

alter table returns
modify return_id varchar(50),
modify transaction_id varchar(50),
modify customer_id varchar(50),
modify product_id varchar(50),
modify return_date date,
modify refund_amount_usd decimal(12,2);

alter table transactions
modify transaction_id varchar(50),
modify customer_id varchar(50),
modify product_id varchar(50),
modify date date,
modify unit_price_usd decimal(12,2),
modify discount_pct decimal(6,2),
modify revenue_usd decimal(12,2),
modify cost_usd decimal(12,2),
modify profit_usd decimal(12,2),
modify shipping_cost_usd decimal(12,2);

select 'customers' as table_name, count(*) as total_rows from customers    #8000
union all
select 'products', count(*) from products   #500
union all
select 'inventory', count(*) from inventory   #500
union all
select 'supplier_costs', count(*) from supplier_costs  #998
union all
select 'returns', count(*) from returns  #7126
union all
select 'transactions', count(*) from transactions;  #100000

#Info : 1.zero missing values in each tables
#       2.no dublicate records
#       3.no invalid/out-of-range numeric values

alter table products add primary key (product_id);
alter table customers add primary key (customer_id);
alter table transactions add primary key (transaction_id);
alter table returns add primary key (return_id);
alter table inventory add primary key (product_id);
alter table supplier_costs add primary key (product_id, supplier_rank);

alter table transactions
add foreign key (customer_id) references customers(customer_id),
add foreign key (product_id) references products(product_id);

alter table returns
add foreign key (transaction_id) references transactions(transaction_id),
add foreign key (customer_id) references customers(customer_id),
add foreign key (product_id) references products(product_id);

alter table inventory
add foreign key (product_id) references products(product_id);

alter table supplier_costs
add foreign key (product_id) references products(product_id);


