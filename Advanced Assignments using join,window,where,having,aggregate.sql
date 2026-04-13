#PART A — Ranking & Aggregation with JOINs

#1)Top 3 customers by sales per country
/*Join customers → orders → orderdetails
Calculate total sales per customer
Rank customers within each country
Show only top 3 per country
Exclude customers with total sales < 50,000 */

select * from
(select *,dense_rank() over (partition by country order by total_sales desc) rn
from
(select customername, country,sum(quantityordered*priceeach)total_sales from customers join orders
using(customernumber) join orderdetails using(ordernumber) group by
customername,country having total_sales > 50000) as T1) as T2 where rn <=3;

#2)Top products per product line
/* Join products → orderdetails → productlines
Calculate total sales per product
Rank products within each product line
Display only the highest-selling product per product line
Exclude products with fewer than 10 order lines */
select * from
(select productname,productline,count(productline)total_count, sum(quantityordered*priceeach)total_sales,
dense_rank() over (partition by productline order by sum(quantityordered*priceeach) desc) rn 
from productlines join products using(productline) join orderdetails using(productcode)
group by productname,productline having total_count >= 10) as T1 where rn = 1;


#3)Employees ranked by revenue contribution
/*Join employees → customers → orders → orderdetails
  Calculate total sales handled by each employee
  Rank employees within their office
  Show only top 2 employees per office
  Exclude offices with total revenue < 200,000 */

select employee_name,T1.officecode,total_sales,rn 
from  
(select concat(firstname,' ',lastname)employee_name,officecode,sum(quantityordered*priceeach)total_sales,
dense_rank() over (partition by officecode order by sum(quantityordered*priceeach) desc) as rn 
from employees join customers on employeenumber = salesrepemployeenumber join orders 
using(customernumber) join orderdetails using(ordernumber) group by employee_name,officecode) as T1
JOIN 
(select officecode,sum(quantityordered*priceeach)office_sales
from employees join customers on employeenumber = salesrepemployeenumber
join orders using(customernumber) join orderdetails using(ordernumber) group by officecode
having office_sales >= 200000) as T2 on T1.officecode = T2.officecode where rn <= 2;

#PART B — Window Aggregates & Comparisons

#4) Customers beating country average
/*Compute total sales per customer
Compute average customer sales per country using window functions
Return customers whose sales exceed their country average
Exclude customers with fewer than 2 orders */

select customername,total_sales,country_avg_sales 
from
(select *,avg(total_sales) over (partition by country)country_avg_sales
from
(select customername,country, sum(quantityordered*priceeach)total_sales,count(ordernumber)total_orders from customers join orders
using(customernumber) join orderdetails using(ordernumber) group by customername,country) as T1) as T2
where total_sales > country_avg_sales and total_orders >= 2;


#5)Orders larger than monthly average /*
/*Compute total order value per order
Compute average order value per month
Return orders whose value exceeds their monthly average
Exclude cancelled orders */

select ordernumber,total_order_value,month_avg_value
from
(select *,avg(total_order_value) over(partition by order_year,order_month)month_avg_value
from
(select ordernumber,year(orderdate)order_year,month(orderdate)order_month,status,sum(quantityordered*priceeach)total_order_value 
from orders join orderdetails using(ordernumber) group by ordernumber,year(orderdate),month(orderdate),status) as T1) as T2
where total_order_value > month_avg_value and status != "cancelled";

#6)Product performance vs product line
/*Compute total sales per product
Compute average sales per product line (window)
Return products whose sales exceed their product line average
Exclude products with total sales < 20,000 */

select productname from
(select productname,productline, sum(quantityordered*priceeach)total_sales,
avg(sum(quantityordered*priceeach)) over (partition by productline)avg_sales 
from products join orderdetails using(productcode) group by productname,productline) as T1
where total_sales > avg_sales and total_sales > 20000;

#PART C — Time-Based Window Analysis
/*Year-over-year customer growth
Compute yearly sales per customer
Use LAG() to compute year-over-year change
Return only years where sales decreased
Exclude customers active in only one year */

select customername,order_year,count_year,total_sales,YoY_Change from
(select *,Lag(total_sales,1) over (partition by customername order by order_year)YoY_Change,
count(order_year) over(partition by customername)count_year
from
(select customername,year(orderdate)order_year,sum(quantityordered*priceeach)total_sales
from customers join orders using(customernumber) join orderdetails using(ordernumber)
group by customername,order_year) as T1) as T2
where YoY_Change > total_sales and count_year > 1;


/* Employees with declining performance 
Compute yearly revenue per employee
Use LAG() to detect decline year-over-year
Return employees with consecutive declines
Exclude employees with total sales < 100,000 */

select employee_name from
(select *,Lag(total_sales,1) over (partition by employee_name order by order_year)prev_year_sales,
Lag(total_sales,2) over (partition by employee_name order by order_year)prev_2yr_sales,
sum(total_sales) over (partition by employee_name)lifetime_sales
from
(select concat(firstname,' ',lastname)employee_name,year(orderdate)order_year,
sum(quantityordered*priceeach)total_sales from employees join customers 
on employeenumber = salesrepemployeenumber join orders using(customernumber) join orderdetails 
using(ordernumber) group by employee_name,order_year) as T1) as T2
where total_sales < prev_year_sales and prev_year_sales < prev_2yr_sales and lifetime_sales >= 100000;

/* Monthly sales momentum
Compute monthly sales totals
Use LAG() to compare with previous month
Return months where sales grew by more than 20% */

select order_monthname,prev_month_sales,current_month_sales from
(select *,Lag(current_month_sales,1) over (order by order_year,order_month)prev_month_sales
from
(select year(orderdate)order_year,month(orderdate)order_month,monthname(orderdate)order_monthname,
sum(quantityordered*priceeach)current_month_sales
from orders join orderdetails using(ordernumber) group by order_year,order_month,order_monthname) as T1) as T2
where current_month_sales > 1.2*prev_month_sales;

#PART D — Distribution & Contribution Analysis

/*Customer revenue share
Compute total company revenue
Compute customer revenue
Compute customer % contribution using window SUM()
Return customers contributing more than 5%
Exclude customers with fewer than 3 orders */

select customername
from
(select customername, sum(quantityordered*priceeach)customer_revenue,
sum(sum(quantityordered*priceeach)) over ()company_revenue,
count(distinct ordernumber)total_orders from customers join orders using(customernumber) join orderdetails 
using(ordernumber) group by customername) as T1
where customer_revenue > 0.05*company_revenue and total_orders >= 3;

/*Product dependency risk
Compute total sales per product per customer
Compute customer total sales
Return cases where a single product contributes more than 40% of a customer’s revenue */

select T1.customername,T1.productname
from
(select customername,customernumber,productname, sum(quantityordered*priceeach)total_sales from customers
join orders using(customernumber) join orderdetails using(ordernumber) join products
using(productcode) group by customername,customernumber,productname) as T1
JOIN
(select customernumber, sum(quantityordered*priceeach)cust_revenue from customers join orders
using(customernumber) join orderdetails using(ordernumber) group by customernumber) as T2
on T1.customernumber = T2.customernumber where total_sales > 0.4*cust_revenue;


/*Office dependency
Compute employee sales per office
Compute office total sales
Return employees contributing more than 50% of office revenue */

select T1.employee_name
from
(select CONCAT(firstname,' ',lastname)employee_name,officecode,sum(quantityordered*priceeach)employee_sales
FROM employees JOIN customers ON employeenumber = salesrepemployeenumber join orders 
using(customernumber) join orderdetails using(ordernumber) group by employee_name,officecode) as T1
JOIN
(select officecode, sum(quantityordered*priceeach)office_sales from employees JOIN customers 
ON employeenumber = salesrepemployeenumber join orders using(customernumber) join orderdetails 
using(ordernumber) group by officecode) as T2
on T1.officecode = T2.officecode where employee_sales > 0.5*office_sales;
#or
select employee_name
from 
(select concat(firstname,' ',lastname) employee_name,officecode,sum(quantityordered*priceeach)employee_sales,
sum(sum(quantityordered*priceeach)) over (partition by officecode)office_sales from employees
join customers on employeenumber = salesrepemployeenumber join orders using(customernumber)
join orderdetails using(ordernumber) group by employee_name, officecode) as T1
where employee_sales > 0.5 * office_sales;

#PART E — LEFT JOIN + Missing Data + Windows
/* Customers with declining activity
Include customers with no orders using LEFT JOIN
Compute yearly order counts
Use window functions to compare year-over-year
Identify customers with declining order count*/

select customername,prev_year_order,current_year_order
from
(select *, lag(current_year_order,1) over(partition by customername order by order_year)prev_year_order
from
(select customername, year(orderdate)order_year, count(ordernumber)current_year_order from customers
left join orders using(customernumber) group by customername, order_year) as T1) as T2
where  prev_year_order > current_year_order;

/*Products losing popularity
Include products with no recent orders
Compute yearly order quantities
Detect decline using LAG()
Exclude products introduced less than 2 years ago*/

select productname,prev_year_order2,prev_year_order,current_year_order
from
(select *, lag(current_year_order,1) over (partition by productname order by order_year)prev_year_order,
lag(current_year_order,2) over (partition by productname order by order_year)prev_year_order2
from
(select productname, year(orderdate)order_year, count(ordernumber)current_year_order from products
left join orderdetails using(productcode) left join orders using(ordernumber) group by productname, order_year) as T1) as T2
where prev_year_order2 is not null;

/*Employees with inactive customers
Identify customers with no orders in the last year
Rank employees by count of inactive customers
Return top 3 employees with most inactive customers*/

SELECT employee_name,inactive_customers,rn
from
(select *, DENSE_RANK() OVER (ORDER BY inactive_customers DESC)rn
FROM 
(SELECT CONCAT(firstname,' ',lastname)employee_name, COUNT(c.customernumber)inactive_customers
FROM employees left JOIN customers c ON employeenumber = salesRepEmployeeNumber
LEFT JOIN orders o on o.customernumber = c.customernumber and 
orderdate >= CURDATE() - INTERVAL 1 YEAR  WHERE o.ordernumber IS NULL GROUP BY employee_name) as T1) as T2 WHERE rn <= 3;

#PART F — Advanced Ranking & Filtering
/*Top 2 products per customer
Compute product-wise sales per customer
Rank products per customer
Return top 2 products per customer
Exclude products with sales < 5,000 */

select customername,productname,productwise_sales,rn
from
(select *, dense_rank() over (partition by customername order by productwise_sales desc)rn
from
(select customername,productname, sum(quantityordered*priceeach)productwise_sales from customers
join orders using(customernumber) join orderdetails using(ordernumber) join products using(productcode)
group by customername,productname having productwise_sales >= 5000) as T1) as T2 where rn<=2;


#Top office per country
/*Compute total sales per office
Rank offices within each country
Return top office per country
Exclude offices with fewer than 2 employees */

select country,officecode,officewise_sales,rn
from
(select *, dense_rank() over (partition by country order by officewise_sales desc)rn
from
(select c.country,officecode, sum(quantityordered*priceeach)officewise_sales, count(distinct employeenumber)count_num from 
offices join employees using(officecode) join customers c on employeenumber = salesrepemployeenumber
join orders using(customernumber) join orderdetails using(ordernumber) group by c.country,officecode 
having count_num >= 2) as T1) as T2 where rn=1;

#Customers crossing cumulative thresholds
/*Compute customer sales ordered by date
Use running total window function
Identify the order where cumulative sales crossed 100,000 */ #asked just order where it crossed 100,000

select customername,orderdate,ordernumber,datewise_sales,cum_sales
from
(SELECT *,LAG(cum_sales) OVER (PARTITION BY customername ORDER BY orderdate, ordernumber)prev_cum_sales
FROM
(select *,sum(datewise_sales) OVER(Partition by customername ORDER BY orderdate,ordernumber)cum_sales
from
(select customername,orderdate,ordernumber,sum(quantityordered*priceeach)datewise_sales from customers join orders 
using(customernumber) join orderdetails using(ordernumber) group by customername,orderdate,ordernumber) as T1) as T2) as T3
where cum_sales > 100000 AND (prev_cum_sales < 100000 OR prev_cum_sales IS NULL);

#Customers crossing cumulative thresholds
/*Compute customer sales ordered by date
Use running total window function
Identify the orders where cumulative sales crossed 100,000 */ #asked orders where it crossed 100,000

select customername,orderdate,ordernumber,datewise_sales,cum_sales
from
(select *,sum(datewise_sales) OVER(Partition by customername ORDER BY orderdate,ordernumber)cum_sales
from
(select customername,orderdate,ordernumber,sum(quantityordered*priceeach)datewise_sales from customers join orders 
using(customernumber) join orderdetails using(ordernumber) group by customername,orderdate,ordernumber) as T1) as T2
where cum_sales > 100000;


#PART G — HARD / INTERVIEW-LEVEL
#Pareto analysis (80/20 rule)
/*Rank customers by total revenue
Compute cumulative revenue share
Identify customers contributing first 80% of revenue */

select customername,total_revenue,cum_revenue,rn
from 
(select *,SUM(total_revenue) OVER(ORDER BY total_revenue DESC)cum_revenue,SUM(total_revenue) OVER ()overall_revenue
from 
(select customername,SUM(quantityordered*priceeach)total_revenue FROM customers JOIN orders 
USING(customernumber) JOIN orderdetails USING (ordernumber) GROUP BY customername) as T1) as T2
WHERE cum_revenue / overall_revenue <= 0.80;

#Employee sales volatility
/*Compute monthly sales per employee
Compute standard deviation using window logic
Rank employees by volatility */

select employee_name,revenue_volatility, DENSE_RANK() OVER(ORDER BY revenue_volatility)volatility_rank
from
(select distinct employee_name,STDDEV_SAMP(total_revenue) OVER(partition by employee_name)revenue_volatility
from 
(select CONCAT(firstname,' ',lastname)employee_name,year(orderdate)order_year,month(orderdate)order_month,
SUM(quantityordered*priceeach)total_revenue FROM employees JOIN customers
ON employeenumber = salesrepemployeenumber JOIN orders USING(customernumber) join orderdetails 
using(ordernumber) GROUP BY employee_name,order_year,order_month) as T1) as T2;

#Customer loyalty score
/* Combine: number of orders,total sales,active years
Rank customers using weighted logic */

-- Weighted Logic
/*0.4 × orders_norm → Engagement
• More orders = repeat behavior
• Strong indicator of loyalty
• Less sensitive to one-time big purchases 
So we give it high weight
 
/*0.4 × sales_norm → Value
• Revenue matters to the business
• High spenders are valuable
• But can be one-time purchases
So it gets equal importance to engagement 

/*0.2 × years_norm → Tenure
• Longer relationship is good
• But alone it doesn’t guarantee activity
• Someone active for 1 year can outperform 5-year inactive customers */

select customername,loyalty_score,DENSE_RANK() OVER (ORDER BY loyalty_score DESC)loyalty_rank
from
(select customername,
0.4*(total_orders - MIN(total_orders) OVER()) / (MAX(total_orders) OVER() - MIN(total_orders) OVER())
+ 0.4*(total_sales - MIN(total_sales) OVER()) / (MAX(total_sales) OVER() - MIN(total_sales) OVER())
+ 0.2*(active_years - MIN(active_years) OVER()) / (MAX(active_years) OVER() - MIN(active_years) OVER()) as loyalty_score
from
(select customername, COUNT(DISTINCT ordernumber)total_orders,SUM(quantityordered*priceeach)total_sales,
COUNT(DISTINCT YEAR(orderdate))active_years FROM customers JOIN orders USING(customernumber) JOIN orderdetails
USING(ordernumber) GROUP BY customername) as T1) as T2;

/*Hidden loss detection - use left join in this kind of questions so customers who have no order or no payment dnt miss out,
out of 122 the 24 have no orders or paid.
/*Compare total payments vs total sales per customer
Use window aggregates to detect gaps
Rank customers by payment deficit */

SELECT customername,payment_deficit, DENSE_RANK() OVER (ORDER BY payment_deficit DESC) AS rn
FROM 
(SELECT c.customername,COALESCE(total_sales, 0) - COALESCE(total_payment, 0)payment_deficit
FROM customers c
LEFT JOIN 
(SELECT o.customernumber,SUM(quantityordered*priceeach)total_sales FROM orders o
JOIN orderdetails USING(ordernumber) GROUP BY o.customernumber) as T1 ON c.customernumber = T1.customernumber
LEFT JOIN 
(SELECT customernumber,SUM(amount)total_payment FROM payments GROUP BY customernumber) as T2 
ON c.customernumber = T2.customernumber) as T3 ORDER BY rn;