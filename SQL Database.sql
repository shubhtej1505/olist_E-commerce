create database ecommerce;

use ecommerce;

-- Weekday Vs Weekend (order_purchase_timestamp) Payment Statistics

Create View Weekdays_Weekends_Payments as
select
case 
when weekday(o.order_purchase_timestamp) IN (5,6) then "Weekend"
else "Weekday"
end as day_type,
concat(round(sum(p.payment_value)/
(select sum(payment_value) 
from olist_order_payments_dataset),2)*100, '%') as Payment_Prop	
from olist_orders_dataset o
JOIN olist_order_payments_dataset p 
on o.order_id = p.order_id
group by day_type;

select * from Weekday_Weekends_Payments;

-- 2)Number of Orders with review score 5 and payment type as credit card

select * from olist_order_reviews_dataset_Updated;
select * from olist_order_payments_dataset;

select 
p.payment_type,
count(distinct o.order_id) as count_orders
from olist_orders_dataset o
left join olist_order_reviews_dataset_Updated r 
on o.order_id = r.order_id
left join olist_order_payments_dataset p
on o.order_id = p.order_id
where r.review_score = 5
group by p.payment_type
ORDER BY count_orders DESC;

-- 3)Average number of days taken for order_delivered_customer_date for pet_shop
select avg(datediff(o.order_delivered_customer_date, o.order_purchase_timestamp)) as avg_delivery_days
from olist_orders_dataset o
join olist_order_items_dataset i 
on o.order_id = i.order_id
join olist_products_dataset pr
on i.product_id = pr.product_id
where pr.product_category_name = 'pet_shop'
and o.order_delivered_customer_date is not null;

-- 4) Average price and payment values from customers of sao paulo city

select * from Avg_prices_and_payment_of_customers_SaoPaulo;

Create view Avg_price_and_payment_of_customers_SaoPaulo as
with Average_Price as 
	(select round(Avg(i.price),2) as Average_Price
	from olist_order_items_dataset i
	join olist_orders_dataset o 
	on i.order_id = o.order_id
	join olist_customers_dataset c
	on o.customer_id = c.customer_id
	where c.customer_city = 'sao paulo')
select 
(select Average_Price from Average_Price) as Average_Price,
(select round(Avg(p.payment_value),2) as Average_Price
from olist_order_payments_dataset P
join olist_orders_dataset o 
on p.order_id = o.order_id
join olist_customers_dataset c
on o.customer_id = c.customer_id
where c.customer_city = 'sao paulo') as Average_payment;

select * from Avg_price_and_payment_of_customers_SaoPaulo;

-- 5)Relationship between shipping days (order_delivered_customer_date - order_purchase_timestamp) Vs review scores
select 
r.review_score,
round(avg(datediff(o.order_delivered_customer_date,o.order_purchase_timestamp)),2)as avg_shipping_days
from olist_orders_dataset o
join olist_order_reviews_dataset_updated r 
on o.order_id = r.order_id
where o.order_delivered_customer_date is not null
GROUP BY r.review_score
ORDER BY r.review_score;



