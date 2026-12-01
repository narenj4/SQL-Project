/* To check structure and available tables in the dataset*/
select 'customers' as name_of_the_table, count(*) as total_records
from olist_ecommerce.customers

union all

select 'geolocation'  as name_of_the_table, count(*) as total_records
from olist_ecommerce.geolocation

union all

select 'order_items' as name_of_the_table, count(*) as total_records
from olist_ecommerce.order_items

union all

select 'order_reviews' as name_of_the_table, count(*) as total_records
from olist_ecommerce.order_reviews

union all

select 'orders' as name_of_the_table, count(*) as total_records
from olist_ecommerce.orders

union all

select 'payments' as name_of_the_table, count(*) as total_records
from olist_ecommerce.payments

union all

select 'products' as name_of_the_table, count(*) as total_records
from olist_ecommerce.products

union all

select 'sellers' as name_of_the_table, count(*) as total_records
from olist_ecommerce.sellers;
----------------------------------------
/*To check sample columns and datatypes in customers table*/
select *
from olist_ecommerce.customers
limit 5;
-------------------------------------
/*To check missing values(NULLS)*/
select
count(*) as total_records,
count(case when customer_id is null then 1 end) as null_customer_id,
count(case when customer_unique_id is null then 1 end) as null_customer_unique_id,
count(case when customer_zip_code_prefix is null then 1 end) as null_zip_code,
count(case when customer_city is null then 1 end) as null_customer_city,
count(case when customer_state is null then 1 end) as null_customer_state
from olist_ecommerce.customers;
------------------------------------------
/*To check Duplicate customer_id*/
select
customer_id,
count(*) as total_records
from olist_ecommerce.customers
group by customer_id
having count(*) > 1;
------------------------------------------
/*To check Repeated customer_unique_id*/
select
customer_unique_id,
count(*) as total_records
from olist_ecommerce.customers
group by customer_unique_id
having count(*) > 1;
------------------------------------------
/*To check time range of orders*/
select
min(order_purchase_timestamp) as earliest_order,
max(order_purchase_timestamp) as latest_order
from olist_ecommerce.orders;
-------------------------------------
/*To check the number of unique customer cities and states in the customers table.*/
select
count(distinct customer_city) as total_distinct_customer_city,
count(distinct customer_state) as total_distinct_customer_state
from olist_ecommerce.customers;
---------------------------------------
/*To check number of orders placed over the years.*/
select
count(*) as total_records,
year(order_purchase_timestamp) as year_of_order
from olist_ecommerce.orders
group by year(order_purchase_timestamp)
order by year(order_purchase_timestamp) asc;
--------------------------------------------
/*Monthly seasonality in the number of orders.*/
Select
count(*) as total_records,
year(order_purchase_timestamp) as year_of_order,
month(order_purchase_timestamp) as month_of_order
from olist_ecommerce.orders
group by year(order_purchase_timestamp), month(order_purchase_timestamp)
order by year(order_purchase_timestamp) asc, month(order_purchase_timestamp) asc;
---------------------------------------------
/*To check the time of the day when Brazilian customers mostly place orders */
select
case
when hour_of_the_day >= 0 and hour_of_the_day < 6 then 'Dawn'
when hour_of_the_day >= 6 and hour_of_the_day < 12 then 'Morning'
when hour_of_the_day >= 12 and hour_of_the_day < 18 then 'Afternoon'
else 'Night' end as category,
sum(total_records) as total_orders
from
(
select
count(*) as total_records,
hour(order_purchase_timestamp) as hour_of_the_day
from olist_ecommerce.orders
group by hour(order_purchase_timestamp)
) as hourly_orders
group by category
order by case category
    when 'Dawn' then 1
    when 'Morning' then 2
    when 'Afternoon' then 3
    when 'Night' then 4 end;
 --------------------------------------------------------------------   
 /*Monthly orders by state*/
select
year(order_purchase_timestamp) as order_year,
month(order_purchase_timestamp) as order_month,
count(*) as total_orders,
customer_state
from olist_ecommerce.orders as o
left join customers as c
on o.customer_id = c.customer_id
group by
year(order_purchase_timestamp), month(order_purchase_timestamp),
customer_state
order by
order_year, order_month, customer_state;
-----------------------------------------------------
/*Total orders by state*/
select
customer_state,
sum(total_orders) as no_of_orders
from
(
select
year(order_purchase_timestamp) as order_year,
month(order_purchase_timestamp) as order_month,
customer_state,
count(*) as total_orders
from olist_ecommerce.orders as o
left join customers as c
on o.customer_id = c.customer_id
group by
year(order_purchase_timestamp), month(order_purchase_timestamp),
customer_state
) as t
group by customer_state
order by no_of_orders desc;
----------------------------------------------------------------------------------
/*To track unique customers across Brazilian states */
select
customer_state,
count(distinct customer_unique_id) as unique_customers
from olist_ecommerce.customers
group by customer_state
order by unique_customers desc;
---------------------------------------------------------------------------
/*Product prices and freight analysis*/
select
count(*) as total_item_records,
count(distinct order_id) as total_orders,
sum(price) as total_product_value,
sum(freight_value) as total_freight_value,
avg(price) as avg_product_price,
avg(freight_value) as avg_freight_value
from olist_ecommerce.order_items;
---------------------------------------------------------------
/*Total payment analysis*/
select
count(*) as total_payment_records,
count(distinct order_id) as total_orders,
sum(payment_value) as total_payment_value,
avg(payment_value) as avg_payment_value
from olist_ecommerce.payments;
-----------------------------------------------------------------
/*To calculate the percentage increase in the cost of orders from 2017 to 2018 (Jan-Aug).*/
select
cost_2017,
cost_2018,
round(((cost_2018 - cost_2017) / cost_2017) * 100, 2 ) as percentage_increase
from
(
select
sum( case when year(order_purchase_timestamp) = 2017 then 
               price + freight_value end) as cost_2017,
sum( case when year(order_purchase_timestamp) = 2018 then 
               price + freight_value end) as cost_2018
from olist_ecommerce.orders as o
left join olist_ecommerce.order_items as oi
on o.order_id = oi.order_id
where month(order_purchase_timestamp) between 1 and 8
) t;
-----------------------------------------------------------------------------------------------------------------
/*To calculate the total & average value of order prices and freight for each state*/
select
customer_state,
sum(price) as total_product_value,
sum(freight_value) as total_freight_value,
avg(price) as avg_product_price,
avg(freight_value) as avg_freight_value
from olist_ecommerce.orders as o
left join olist_ecommerce.order_items as oi
on o.order_id = oi.order_id
left join olist_ecommerce.customers as c
on o.customer_id = c.customer_id
group by customer_state
order by customer_state;
-----------------------------------------------------------------------
/*To calculate the actual delivery time */
select
order_id,
order_purchase_timestamp,
order_delivered_customer_date,
order_estimated_delivery_date,
datediff(order_delivered_customer_date, order_purchase_timestamp) as actual_delivery_time,
datediff(order_delivered_customer_date,order_estimated_delivery_date) as estimated_actual_delivery
from olist_ecommerce.orders
where order_delivered_customer_date is not null;
---------------------------------------------------------------------------------------------------------------------
/*To find top 5 states with the highest average freight values.*/
select
c.customer_state,
round(avg(oi.freight_value), 2) as average_freight
from olist_ecommerce.orders as o
left join olist_ecommerce.order_items as oi
on o.order_id = oi.order_id
left join olist_ecommerce.customers as c
on o.customer_id = c.customer_id
group by c.customer_state
order by average_freight desc
limit 5;
-----------------------------------------------------------------------------
/*To find top 5 states with the lowest average freight values.*/
select
c.customer_state,
round(avg(oi.freight_value), 2) as average_freight
from olist_ecommerce.orders as o
left join olist_ecommerce.order_items as oi
on o.order_id = oi.order_id
left join olist_ecommerce.customers as c
on o.customer_id = c.customer_id
group by c.customer_state
order by average_freight asc
limit 5;
----------------------------------------------------------------------------
/*To find the top 5 states with the highest average delivery times*/
select
c.customer_state,
round(avg(datediff(o.order_delivered_customer_date,
                                          o.order_purchase_timestamp)), 2) as avg_delivery_time
from olist_ecommerce.orders as o
left join olist_ecommerce.customers as c
on o.customer_id = c.customer_id
where o.order_delivered_customer_date is not null
group by customer_state
order by avg_delivery_time desc;
-----------------------------------------------------------------------------------
/*To find the top 5 states with the lowest average delivery times*/
select
c.customer_state,
round(avg(datediff(o.order_delivered_customer_date,
                                          o.order_purchase_timestamp)), 2) as avg_delivery_time
from olist_ecommerce.orders as o
left join olist_ecommerce.customers as c
on o.customer_id = c.customer_id
where o.order_delivered_customer_date is not null
group by customer_state
order by avg_delivery_time asc;
------------------------------------------------------------------------------------------
/*Top 5 states with the highest number of early-delivered orders*/
select
c.customer_state,
count(*) as no_of_orders
from olist_ecommerce.orders as o
left join olist_ecommerce.customers as c
on o.customer_id = c.customer_id
where
datediff(o.order_delivered_customer_date,
                   o.order_estimated_delivery_date) < 0
                   and o.order_delivered_customer_date is not null
group by customer_state
order by no_of_orders desc
limit 5;
--------------------------------------------------------------------------------------------
/*Top 5 states with the lowest number of early-delivered orders*/
select
c.customer_state,
count(*) as no_of_orders
from olist_ecommerce.orders as o
left join olist_ecommerce.customers as c
on o.customer_id = c.customer_id
where
datediff(o.order_delivered_customer_date,
                   o.order_estimated_delivery_date) < 0
                   and o.order_delivered_customer_date is not null
group by customer_state
order by no_of_orders asc
limit 5;
-----------------------------------------------------------------------------------------------
/*To analyse the monthly distribution of orders across different payment types */
select
year(order_purchase_timestamp) as order_year,
month(order_purchase_timestamp) as order_month,
p.payment_type,
count(distinct p.order_id) as order_count
from olist_ecommerce.orders as o
left join olist_ecommerce.payments as p
on o.order_id = p.order_id
where p.payment_type is not null
group by
year(order_purchase_timestamp), month(order_purchase_timestamp),
p.payment_type
order by
year(order_purchase_timestamp), month(order_purchase_timestamp);
-----------------------------------------------------------------------------------------------------
/*Number of orders based on payment installments*/
select
payment_installments,
count(distinct order_id) as order_count
from olist_ecommerce.payments
group by payment_installments
order by payment_installments asc;

