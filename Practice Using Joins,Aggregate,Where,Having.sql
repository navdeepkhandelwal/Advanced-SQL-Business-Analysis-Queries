#PART A — Basic JOIN + AggregATES
#Show customer name and total number of orders placed.
select customername,count(ordernumber)total_orders from customers join orders using(customernumber)
group by customername;

#For each order, calculate total sales using quantity × price.
SELECT ordernumber, SUM(quantityordered * priceeach) total_sales FROM orders JOIN orderdetails 
USING (ordernumber) GROUP BY ordernumber ORDER BY total_sales DESC;

#Show customer name and total revenue generated.
SELECT customername, SUM(quantityordered*priceeach)total_sales FROM customers 
JOIN orders USING(customernumber) join orderdetails using(ordernumber)
group by customername order by total_sales desc;

#Show product name and total sales value.
select productname, SUM(quantityordered*priceeach)total_sales from products join orderdetails
using(productcode) group by productname order by total_sales desc;

#Show customer name and total payment amount received.
select customername,sum(amount)total_amount from customers 
join payments using(customernumber) group by customername order by total_amount desc;

#Show country and number of orders placed.
select country,count(ordernumber)total_orders from customers join orders using(customernumber)
group by country order by total_orders desc;

#PART B — JOIN + WHERE + GROUP BY

#Show order number and total order value for orders placed in 2004.
select ordernumber,sum(quantityordered*priceeach)total_order_value from orders join orderdetails
using(ordernumber) where year(orderdate) = 2004 group by ordernumber;

#Show customer name and total sales only for customers from USA.
select customername,sum(quantityordered*priceeach)total_sales from customers join orders
using(customernumber) join orderdetails using(ordernumber) where country = "USA" 
group by customername;

#Show product line and total sales.
select productline,sum(quantityordered*priceeach)total_sales from products 
join orderdetails using(productcode) group by productline;

#Show customer name and total payments where total payment > 50,000.
select customername, sum(amount)total_payment from customers join payments using(customernumber) 
group by customername having total_payment > 50000;

#Show order number and total sales for orders with status = 'Shipped'.
select ordernumber,sum(quantityordered*priceeach)total_sales from orders join orderdetails
using(ordernumber) where status = "shipped" group by ordernumber;

#Find total sales value of cancelled orders.
select ordernumber,sum(quantityordered*priceeach)total_sales from orders join orderdetails
using(ordernumber) where status = "cancelled" group by ordernumber;

#PART C — JOIN + HAVING (Filtering Aggregates)

#Customers whose total sales > 100,000.
select customername, sum(quantityordered*priceeach)total_sales from customers 
join orders using(customernumber) join orderdetails using(ordernumber) group by customername 
having total_sales > 100000;

#Products ordered more than 100 times.
select productname,sum(quantityordered)total_orders from products join orderdetails
using(productcode) group by productname having total_orders > 100 order by total_orders;

#Countries where total revenue > 500,000.
select country, sum(amount)total_revenue from customers join payments using(customernumber) 
group by country having total_revenue > 500000;

#Employees who manage more than 5 customers.
select concat(firstname,' ',lastname)employee,count(customernumber)total_customers from customers
join employees where employeenumber = salesrepemployeenumber group by employee
having total_customers > 5 order by total_customers;

#Orders where total order value > 50,000.
select ordernumber,sum(quantityordered*priceeach)total_order_value from orders join orderdetails
using(ordernumber) group by ordernumber having total_order_value > 50000;

#Product lines whose total sales < 50,000.
select productline,sum(quantityordered*priceeach)total_sales from products 
join orderdetails using(productcode) group by productline having total_sales < 50000;

#PART D — LEFT JOIN / RIGHT JOIN Thinking
#List customers who have never placed an order.
select customername,count(ordernumber)order_count from customers left join orders 
using(customernumber) group by customername having order_count = 0;

#"All customers even if no orders" → LEFT JOIN
#"All orders even if no customer match" → RIGHT JOIN

#Find products that never appeared in orderdetails.
select p.productname from products p left join orderdetails od on p.productcode = od.productcode
group by p.productname having count(od.productcode) = 0;
#or
select productname from products where productcode not in 
(select distinct productcode from orderdetails);

#Show employees who do not manage any customers.
select concat(firstname,' ',lastname)employee,count(customernumber)total_customers from employees
left join customers on employeenumber = salesrepemployeenumber group by employee
having total_customers = 0;

#Find offices that have no employees.
select city,count(employeenumber)total_employee from offices left join employees
using(officecode) group by city having total_employee = 0;

#List customers who have not made any payments.
select customername,count(checknumber)count_payment from customers left join payments 
using(customernumber) group by customername having count_payment = 0;


#PART E — Multi-Table JOIN Chains (3+ Tables)
#Show customer name, product name, and total revenue.
select customername,productname,sum(quantityordered*priceeach)total_revenue from customers 
join orders using(customernumber) join orderdetails using(ordernumber) join products 
using(productcode) group by customername,productname order by total_revenue desc;

#Show employee name and total sales generated by their customers.
select concat(firstname,' ',lastname)employee_name,sum(quantityordered*priceeach)total_sales
from orderdetails join orders using(ordernumber) join customers using(customernumber)
join employees on employeenumber = salesrepemployeenumber group by employee_name;

#Show office city and total sales handled by that office.
select o.city, sum(quantityordered*priceeach)total_sales from offices as o join employees using(officecode)
join customers on employeenumber = salesrepemployeenumber join orders using(customernumber)
join orderdetails using(ordernumber) group by o.city order by total_sales desc;

#Show country, product name, and total sales.
select country,productname,sum(quantityordered*priceeach)total_sales from customers 
join orders using(customernumber) join orderdetails using(ordernumber) join products 
using(productcode) group by country,productname order by total_sales desc;

#PART F — Date-Based JOIN + Aggregates
#Show year and total sales.
select year(orderdate)`year`, sum(quantityordered*priceeach)total_sales from orders join orderdetails
using(ordernumber) group by `year`;

#Show year-month and total sales.
select year(orderdate)`year`,month(orderdate)`month`,monthname(orderdate)`month name` ,
sum(quantityordered*priceeach)total_sales from orders join orderdetails using(ordernumber) 
group by `year`,`month`,`month name`;

#Number of distinct customers placing orders each year.
select year(orderdate)`year`,count(distinct customernumber)count_customers from customers
join orders using(customernumber) group by `year`;

#Orders where shipped date is later than required date.
select ordernumber, requiredDate,shippedDate from orders where shippeddate > requireddate;

#Show year and average order value.
select order_year,avg(order_total)avg_order_value
from 
(select ordernumber,year(orderdate)order_year,sum(quantityordered * priceeach)order_total
from orders join orderdetails using(ordernumber) group by ordernumber, order_year) as T1 group by order_year;

#PART G — Tricky / Analytical JOIN Questions
#For each country, find the customer with the highest total sales.
select country,customername,total_sales
from
(select *,dense_rank() over(partition by country order by total_sales desc) rn
from
(select country,customername, sum(quantityordered * priceeach)total_sales 
from customers join orders using(customernumber) join orderdetails using(ordernumber) 
group by country,customername) as T1) as T2 where rn=1;

#Product line with the highest total revenue.
select productline, sum(quantityordered * priceeach)total_revenue from products
join orderdetails using(productcode) group by productline order by total_revenue desc limit 1;

#Customers whose total payments are less than their total sales.
select T1.customername,total_sales,total_payment
from
(select customername,customernumber,sum(quantityordered * priceeach)total_sales
from customers join orders using(customernumber) join
orderdetails using(ordernumber) group by customername,customernumber) as T1
join
(select customernumber,sum(amount)total_payment
from payments group by customernumber) as T2 on T1.customernumber = T2.customernumber
where total_sales > total_payment;

#Employees whose customers’ total sales decreased year over year.
select distinct employee_name 
from
(select *,lag(total_sales) over (partition by employee_name order by order_year) as prev_year_sales
from
(select concat(firstname,' ',lastname)employee_name,
year(orderdate)order_year,sum(quantityordered*priceeach)total_sales
from orderdetails join orders using(ordernumber) join customers using(customernumber)
join employees on employeenumber = salesrepemployeenumber 
group by employee_name,order_year) as T1) as T2 where total_sales < prev_year_sales;
       
#Orders that include products from more than one product line.
select ordernumber,count(distinct productline)count_productline from orderdetails join products
using(productcode) group by ordernumber having count_productline > 1;

#Customers who purchased products from at least 3 different product lines.
select customername,count(distinct productline)count_productline from customers
join orders using(customernumber) join orderdetails using(ordernumber) join products
using(productcode) group by customername having count_productline >=3 order by count_productline;

#PART H — HARD / INTERVIEW-LEVEL
#Rank products within each product line by total sales.
select *, dense_rank() over (partition by productline order by total_sales desc)as rn
from
(select productname,productline, sum(quantityordered*priceeach)total_sales from products
join orderdetails using(productcode) group by productline,productname) as T1;

#Customers contributing more than 30% of total company revenue.
select distinct customername
from
(select customername,sum(quantityordered*priceeach)total_revenue from customers
join orders using(customernumber) join orderdetails using(ordernumber) group by customername) as T1 
where total_revenue > (select 0.3*sum(quantityordered*priceeach) from orderdetails);

#Customers who placed orders in the past but not in the last year.
select customername from customers join orders using(customernumber) 
group by customername having max(year(orderdate)) < 2024;

#Employees whose customer count is above company average.
select concat(firstname,' ',lastname)employee_name, count(customernumber)cust_count
from customers join employees on employeenumber = salesrepemployeenumber
group by employee_name having cust_count > 
(select avg(cust_cnt) 
from 
(select count(customernumber)cust_cnt from customers
group by salesrepemployeenumber) as T1);

#Customers with high sales but delayed/low payments.
select T1.customername from
(select customernumber,customername,sum(quantityordered*priceeach)total_sales from customers join orders
using(customernumber) join orderdetails using(ordernumber) group by customernumber,customername) as T1
join
(select customernumber,sum(amount)total_payments from payments 
group by customernumber) as T2 on T1.customernumber = T2.customernumber
where total_sales > total_payments;

#Offices where one employee contributes more than 50% of office revenue.
select distinct T2.city from
(SELECT CONCAT(firstname,' ',lastname)employee_name,sum(quantityordered*priceeach)employee_sales
FROM employees JOIN customers ON employeenumber = salesrepemployeenumber
JOIN orders USING(customernumber) join orderdetails using(ordernumber) GROUP BY employee_name) as T1
join
(SELECT o.city,sum(quantityordered*priceeach)office_revenue
FROM offices as o JOIN employees USING(officecode) JOIN customers ON employeenumber = salesrepemployeenumber
JOIN orders USING(customernumber) join orderdetails using(ordernumber) 
GROUP BY o.city) as T2 where employee_sales > 0.5 * office_revenue;
