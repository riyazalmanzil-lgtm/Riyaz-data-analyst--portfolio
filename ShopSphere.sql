# PHASE-A QUESTIONS

 # Display all customers.
Select * from customers;
#Display all unique customer cities
select distinct city from customers;
#Find all products belonging to the Electronics category.
select * from products where category = "electronics";
#Find products with a price greater than ₹50,000.
select * from products where price > 50000;
#Find orders placed in March 2026.
select * from orders where monthname(order_date)= "march" and year(order_date) = 2026;
select * from  orders where order_date  between "2026-03-01 " and "2026-03-31 ";
#Display the 10 most expensive products.
select product_name, price from products order by price desc limit 10;
#Find orders paid using UPI or Credit Card.
select order_id , payment_method from orders  where payment_method = "UPI" or payment_method = "Credit card";
#Count the total number of customers.
select count(customer_id) from customers as total_customers;
#Count the total number of orders.
select count(order_id) from orders as total_orders;
#Calculate total revenue and total profit.
select sum(sales_amount) as total_revenue,sum(profit) as total_profit from order_details;

# Phase B — Aggregation and Business Analysis

#11.Find total sales by category.
select p.category , sum(o.sales_amount) as total_sales from products as p
inner join  order_details as o
on p.product_id = o.product_id group by category;

#12. Find total profit by category.
select p.category , sum(o.profit) as total_profit from products as p
inner join  order_details as o
on p.product_id = o.product_id group by category;

#13. Find the number of orders handled by each sales representative.
select sr.sales_rep_name ,count(o.order_id) as total_sales 
from sales_reps as sr
inner join orders as o
on sr.sales_rep_id = o.sales_rep_id 
group by sales_rep_name;

#14. Find the top 10 customers by revenue.
select c.customer_name,sum(od.sales_amount) as total_revenue
from customers as c
inner join orders as o
on c.customer_id = o.customer_id
inner join order_details as od 
on o.order_id = od.order_id
 group by customer_name  order by total_revenue desc limit 10;
 
#15. Find the top 10 products by revenue.
select p.product_name ,sum(od.sales_amount) as total_revenue
from products as p
inner join order_details as od
on p.product_id = od.product_id
group by product_name  order by total_revenue desc limit 10;

#16. Find the top 5 products by profit.
select p.product_name ,sum(od.profit) as total_profit 
from products as p
inner join order_details as od
on p.product_id = od.product_id
group by product_name  order by total_profit desc limit 5;

#17. Find total sales by city.
select c.city,sum(od.sales_amount) as total_sales
from customers as c
inner join orders as o
on c.customer_id = o.customer_id
inner join order_details as od 
on o.order_id = od.order_id
 group by city  order by total_sales;

#18. Find the city with the highest revenue.
select c.city,sum(od.sales_amount) as total_revenue
from customers as c
inner join orders as o
on c.customer_id = o.customer_id
inner join order_details as od 
on o.order_id = od.order_id
 group by city order by total_revenue desc limit 1;

#19. Calculate average order value.
select sum(od.sales_amount)/count(distinct  o.order_id ) as avg_order_value
from order_details as od
inner join orders as o 
on od.order_id = o.order_id;

#20. Find months with total revenue greater than ₹1,000,000.
select monthname(o.order_date) as month, sum(od.sales_amount) as total_revenue 
from order_details as od
inner join orders as o
on od.order_id=o.order_id 
group by month having total_revenue > 1000000;


#Phase C
#21. Display order ID, order date, customer name, product name, quantity and sales amount.
select o.order_id,
o.order_date,
c.customer_name,
p.product_name,
od.quantity,
od.sales_amount
from customers as c 
inner join orders as o
on c.customer_id = o.customer_id 
inner join order_details as od 
on o.order_id = od.order_id 
inner join products as p 
on od.product_id = p.product_id ;

#22. Find customers who have placed more than 5 orders.
select c.customer_name, count(o.order_id) as total_orders
from customers as c 
inner join orders as o 
on c.customer_id = o.customer_id 
group by customer_name having total_orders > 5;

#23. Find products whose sales are above the average product sales.
select p.product_name, sum(od.sales_amount) as product_sales
from products as p 
inner join order_details as od 
on p.product_id=od.product_id
group by product_name having sum(od.sales_amount)>(select avg(sales_amount) from order_details);

#24. Find customers whose total spending is above average customer spending.
select c.customer_name, sum(od.sales_amount) as total_spending
from customers as c
inner join orders as o
on c.customer_id = o.customer_id
inner join order_details as od
on o.order_id = od.order_id
group by c.customer_name
having sum(od.sales_amount) > (select avg(customer_spending) from (
select sum(od2.sales_amount) as customer_spending from orders o2
inner join order_details as od2
on o2.order_id = od2.order_id
group by o2.customer_id) as total_spending
);

#25. Find the highest-selling product in each category.
select p.category, p.product_name, sum(od.sales_amount) as total_sales
from products as p
inner join order_details as od
on p.product_id = od.product_id
group by p.category, p.product_name
having sum(od.sales_amount) = (select max(product_sales) from (
select p2.product_name, sum(od2.sales_amount) as product_sales from products p2
inner join order_details as od2
on p2.product_id = od2.product_id
where p2.category = p.category group by p2.product_name ) as x
);

#26. Find sales representatives whose revenue is above average sales-representative revenue.
select sr.sales_rep_name, sum(od.sales_amount) as total_revenue
from sales_reps as sr
inner join orders as o
on sr.sales_rep_id = o.sales_rep_id
inner join order_details as od
on o.order_id = od.order_id
group by sr.sales_rep_name
having sum(od.sales_amount) > (
select avg(rep_revenue) from (select sum(od2.sales_amount) as rep_revenue from sales_reps sr2
inner join orders as o2
on sr2.sales_rep_id = o2.sales_rep_id
inner join order_details as od2
on o2.order_id = od2.order_id
group by sr2.sales_rep_id ) as x
);



 #Phase D
 
#27. Using a CTE, calculate total revenue per customer and return customers whose revenue is above average customer revenue.

with cust_revenue as (
select o.customer_id,sum(od.sales_amount) as revenue 
from orders as o 
inner join order_details as od 
on o.order_id = od.order_id 
group by o.customer_id )
select c.customer_name,cr.revenue from cust_revenue as cr 
inner join customers as c 
on cr.customer_id = c.customer_id
where cr.revenue  > ( select avg(revenue) from cust_revenue);

#28. Using a CTE, calculate monthly sales and identify the best-performing month.
with monthly_sales as(
select month(o.order_date) as month, sum(od.sales_amount) as total_sales
from orders as o
inner join order_details as od
on o.order_id=od.order_id
group by month(o.order_date))
select month,total_sales from monthly_sales where total_sales = (select max(total_sales) from monthly_sales);
	
#29. Using a CTE, calculate category revenue and profit margin, then identify the category with the highest profit margin.
with category_data AS (
    select p.category,SUM(od.sales_amount) AS revenue,SUM(od.profit) AS profit
    from products as p
    inner join order_details as od
    on p.product_id = od.product_id
    group by p.category )
select category,revenue,profit,(profit / revenue) * 100 AS profit_margin
from category_data where (profit / revenue) * 100 = (
    select max((profit / revenue) * 100) from category_data );
    
   # Phase E
#30. Rank products by revenue.
select
p.product_name,
sum(od.sales_amount) as revenue,
rank() over (order by sum(od.sales_amount) desc) as product_rank
from products p
inner join order_details od
ON p.product_id = od.product_id
group by  p.product_name;

#31. Rank products within each category by revenue.
select
p.category,
p.product_name,
sum(od.sales_amount) as revenue,
rank() over (partition by  p.category order by  sum(od.sales_amount) desc) as  product_rank from products p
inner join  order_details od
ON p.product_id = od.product_id
group by p.category, p.product_name;

#32. Find the top 3 products in every category.
with ranked_products as (
select
p.category,
p.product_name,
sum(od.sales_amount) as revenue,
rank() over (partition by p.category order by sum(od.sales_amount) desc) as rnk
from products as p
inner join order_details od
on p.product_id = od.product_id
group by p.category, p.product_name)
select * from ranked_products where rnk <= 3;

#33. Calculate monthly revenue and previous-month revenue using LAG().
with monthly_sales as (
select
month(o.order_date) as month,sum(od.sales_amount) AS revenue
FROM orders o
inner join order_details od
on o.order_id = od.order_id
group by month(o.order_date)
)
select
month,
revenue,
lag(revenue) over (order by month) as previous_month_revenue from  monthly_sales;

#34. Calculate month-over-month revenue growth percentage.
with monthly_sales as (
select month(o.order_date) as month,
sum(od.sales_amount) AS revenue
from orders o
inner join order_details od
on o.order_id = od.order_id
group by month(o.order_date)
)
select 
month,
revenue,
lag(revenue) over (ORDER BY month) as previous_revenue,
round((revenue - lag(revenue) over (order by month))/ lag(revenue) over (order by month) * 100, 2) as growth_percentage
from  monthly_sales;

#35. Calculate cumulative revenue by month.
with monthly_sales as (
select month(o.order_date) as month,
sum(od.sales_amount) AS revenue
from orders o
inner join order_details od
on o.order_id = od.order_id
group by month(o.order_date)
)
select 
month,
revenue,
sum(revenue) over (order by month) as cumulative_revenue
from monthly_sales;

#36. Assign customers to revenue ranks based on total spending.
select 
c.customer_name,
sum(od.sales_amount) as total_spending,
rank() over (order by sum(od.sales_amount) desc) as revenue_rank
from customers c
inner join orders o
on c.customer_id = o.customer_id
inner join order_details od
on o.order_id = od.order_id
group by c.customer_name;


 #Phase F
#37. Identify customers who placed orders in January but not in February.
select distinct c.customer_name
from customers c
inner join  orders as o
on c.customer_id = o.customer_id
where month(o.order_date) = 1
and c.customer_id not in (
select customer_id
from orders
where (order_date) = 2);
  
#38. Find the percentage contribution of each category to total revenue.
select 
p.category,
sum(od.sales_amount) as revenue,
round(sum(od.sales_amount) * 100 /(select sum(sales_amount) from order_details), 2) as percentage
from products p
inner join order_details od
on p.product_id = od.product_id
group by p.category;

#39. Find each sales representative's percentage contribution to total company revenue.
select 
sr.sales_rep_name,sum(od.sales_amount) AS revenue,
round(sum(od.sales_amount) * 100 /(select sum(sales_amount) from order_details), 2) as percentage
from sales_reps sr
inner join  orders o
on sr.sales_rep_id = o.sales_rep_id
inner join order_details od
on o.order_id = od.order_id
group by sr.sales_rep_name;

#40. Identify the month with the highest revenue growth.
with monthly_sales as (
select
month(o.order_date) as month,
sum(od.sales_amount) as revenue
from orders o
inner join order_details od
on o.order_id = od.order_id
group by month(o.order_date)),
growth as (
select
month,
revenue,lag(revenue) over (order by month) as previous_revenue from monthly_sales
)
select 
month,
round((revenue - previous_revenue) / previous_revenue * 100, 2) as growth_percentage
from growth
where previous_revenue is not null
order by growth_percentage desc
limit 1;

#41. Find products with high revenue but low profit margin.
select 
p.product_name,
sum(od.sales_amount) as revenue,
sum(od.profit) as profit,
round(sum(od.profit) / sum(od.sales_amount) * 100, 2) as profit_margin
from products p
inner join  order_details od
on p.product_id = od.product_id
group by p.product_name
having  revenue > (select avg(product_revenue) from (
select sum(sales_amount) as product_revenue
from order_details group by product_id) x
) and profit_margin < (
select avg(product_margin) from (
select sum(profit) / sum(sales_amount) * 100 as product_margin
from  order_details group by product_id) y
);

#42. Identify the top 20% of customers by revenue.
with customer_revenue as (
select c.customer_id,c.customer_name,sum(od.sales_amount) as revenue
from customers c
inner join orders o
on c.customer_id = o.customer_id
inner join order_details od
on o.order_id = od.order_id
group by c.customer_id, c.customer_name),
ranked as (select *,ntile(5) over (order by revenue desc) as customer_group from customer_revenue)
select * from ranked where customer_group = 1;

##43. Find the best-performing city for each product category.
WITH city_category AS (
SELECT 
p.category,
c.city,
SUM(od.sales_amount) AS revenue,
RANK() OVER (PARTITION BY p.category ORDER BY SUM(od.sales_amount) DESC) AS rnk
FROM products p
INNER JOIN order_details od
ON p.product_id = od.product_id
INNER JOIN orders o
ON od.order_id = o.order_id
INNER JOIN customers c
ON o.customer_id = c.customer_id
GROUP BY p.category, c.city
)
SELECT category, city, revenue FROM city_category WHERE rnk = 1;


#44. Find each customer's first order date and latest order date.
SELECT 
c.customer_name,
min(o.order_date) as first_order_date,
max(o.order_date) as latest_order_date
from customers c
inner join orders o
on c.customer_id = o.customer_id
group by c.customer_name;

#45. Identify customers who have not purchased in the last 60 days of the dataset.
select
c.customer_name,max(o.order_date) as last_order_date
from customers c
inner join orders as o
on c.customer_id = o.customer_id
group by c.customer_id, c.customer_name
having MAX(o.order_date) < (select MAX(order_date)
from orders) - interval 60 day;
    
















