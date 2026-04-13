-- Level 1 — Warm-Up but Tricky
/*Top 2 customers per country by revenue
Exclude customers with fewer than 3 orders
Rank customers within each country
Return only top 2 per country*/

select customername,country,total_revenue,rn
from
(select *,DENSE_RANK() OVER (partition by country ORDER BY total_revenue DESC)rn
from
(select customername,country,SUM(quantityordered*priceeach)total_revenue,count(distinct ordernumber)total_orders
from customers join orders using(customernumber) join orderdetails using(ordernumber) 
group by customername,country having total_orders>=3) as T1) as T2 where rn<=2;

/*Orders whose value exceeds the customer’s average order value
Compute order total
Compare with customer’s average order value using window functions
Exclude cancelled orders */

select customername,order_total,avg_cust_value
from
(select *,avg(order_total) over(partition by customername)avg_cust_value
from
(select customername,ordernumber,sum(quantityordered*priceeach)order_total,status
from customers join orders using(customernumber) join orderdetails using(ordernumber) where status != "cancelled" 
group by customername,ordernumber,status) as T1) as T2 where order_total > avg_cust_value;

/*Employees who outperform their office average
Compute total revenue per employee
Compare with office average using window functions
Exclude offices with total revenue < 200,000 */

select employee_name,total_revenue,avg_office_value
from
(select *,avg(total_revenue) over(partition by officecode)avg_office_value
from
(select concat(firstname,' ',lastname)employee_name,officecode,sum(quantityordered*priceeach)total_revenue
from offices join employees using(officecode) join customers on employeenumber = salesrepemployeenumber
join orders using(customernumber)join orderdetails using(ordernumber) group by employee_name,officecode
having total_revenue >= 200000) as T1) as T2 where total_revenue > avg_office_value;

-- Level 2 — Real Interview Logic
/*Customers contributing more than 30% of their country’s revenue
Compute customer revenue
Compute country revenue
Compute contribution percentage using window aggregates */

select customername,country,cust_revenue,contribution_pct
from
(select *,ROUND(cust_revenue / SUM(cust_revenue) OVER(PARTITION BY country) * 100,2)contribution_pct
from
(select customername,country,sum(quantityordered*priceeach)cust_revenue from customers join orders
using(customernumber) join orderdetails using(ordernumber) group by
customername,country) as T1) as T2 where contribution_pct > 30;

/*Products whose sales are above both their product line average
and overall product average */

select productname,productline,product_sales,prod_line_avg,overall_avg
from
(select *,avg(product_sales) over()overall_avg,
avg(product_sales) over(partition by productline)prod_line_avg
from
(select productname,productline,sum(quantityordered*priceeach)product_sales from products join
orderdetails using(productcode) group by productname,productline) as T1) as T2 
where product_sales > prod_line_avg + overall_avg;

/*Customers whose most recent order is their highest-value order
Use window functions to identify latest and highest order */
select customername
from
(SELECT *,
ROW_NUMBER() OVER (PARTITION BY customername ORDER BY orderdate DESC,ordernumber DESC)rn_latest,
ROW_NUMBER() OVER (PARTITION BY customername ORDER BY order_value DESC)rn_highest
FROM 
(SELECT customername,ordernumber,orderdate,SUM(quantityordered*priceeach)order_value
FROM customers JOIN orders USING (customernumber) JOIN orderdetails USING (ordernumber)
GROUP BY customername,ordernumber,orderdate) as T1) as T2 WHERE rn_latest = 1 AND rn_highest = 1;


-- Level 3 — Time + Windows + Business Logic
/*Year-over-year declining customers
Compute yearly sales per customer
Identify customers whose sales declined for 2 consecutive years */

select customername,prev_sales2,prev_sales,yearly_sales
from
(select *,lag(yearly_sales,1) over(partition by customername order by order_year)prev_sales,
lag(yearly_sales,2) over(partition by customername order by order_year)prev_sales2
from
(select customername,year(orderdate)order_year,sum(quantityordered*priceeach)yearly_sales from customers
join orders using(customernumber) join orderdetails using(ordernumber) group by customername,order_year)
as T1) as T2 where prev_sales2 > prev_sales and prev_sales > yearly_sales;

/*Employees with inconsistent sales performance
Compute monthly revenue per employee
Detect fluctuation using LAG()
Rank employees by instability */
 
 # Needed to use average to show fluctuations or instability becoz its better way on an avg this much fluctuation
 select employee_name,instability_score,dense_rank() over(order by instability_score desc)rn
 from
 (SELECT employee_name,avg(abs(total_revenue - prev_revenue))instability_score
 from
 (select *,lag(total_revenue,1) over(partition by employee_name order by order_year,order_month)prev_revenue
 from
(select concat(firstname,' ',lastname)employee_name,year(orderdate)order_year,month(orderdate)order_month,
sum(quantityordered*priceeach)total_revenue from employees join customers 
on employeenumber = salesrepemployeenumber join orders using(customernumber) join orderdetails 
using(ordernumber) group by employee_name,order_year,order_month) as T1) as T2
group by employee_name) as T3;

/*Monthly sales spikes
Identify months where sales increased by more than 40% compared to previous month */

select order_year,order_monthname,prev_month,current_month
from
(select *,lag(current_month ,1) over(order by order_year,order_month,order_monthname)prev_month
from
(select year(orderdate)order_year,month(orderdate)order_month,monthname(orderdate)order_monthname,
sum(quantityordered*priceeach)current_month from orders join orderdetails using(ordernumber) 
group by order_year,order_month,order_monthname) as T1) as T2 where current_month > 1.4*prev_month;

-- Level 4 — Dependency & Risk Analysis
/*Customers dependent on a single product
Identify customers where one product contributes more than 60% of total revenue */

SELECT customername
FROM 
(select *,sum(product_revenue) OVER(PARTITION BY customername)total_customer_revenue
FROM 
(SELECT customername,productcode,SUM(quantityordered*priceeach)product_revenue
FROM customers JOIN orders USING(customernumber) JOIN orderdetails USING(ordernumber)
GROUP BY customername,productcode) as T1) as T2 WHERE product_revenue / total_customer_revenue > 0.6;


/*Offices dependent on one employee
Offices where one employee contributes more than 50% of office revenue*/

SELECT officecode,employee_name
FROM 
(SELECT *,sum(employee_revenue) OVER(partition by officecode)total_office_revenue 
FROM 
(select concat(firstname,' ',lastname)employee_name,officecode,sum(quantityordered*priceeach)employee_revenue
from employees join customers on employeenumber = salesrepemployeenumber join orders 
using(customernumber) join orderdetails using(ordernumber) group by employee_name,officecode) as T1) as T2 
WHERE employee_revenue / total_office_revenue > 0.5;

/*Product lines dependent on a single country
Product lines where one country contributes more than 70% of sales */

SELECT country,productline
FROM 
(SELECT *,sum(country_sales) OVER(partition by productline)total_productline_sales
FROM 
(select productline,country, sum(quantityordered*priceeach)country_sales from customers 
join orders using(customernumber) join orderdetails using(ordernumber) join products using(productcode)
group by productline,country) as T1) as T2 where country_sales / total_productline_sales > 0.7;

#Level 5 — LEFT JOIN + Missing Data
/*Inactive but valuable customers
Customers with no orders in the last year
But lifetime revenue > 100,000 */

SELECT customername,SUM(quantityordered*priceeach)lifetime_revenue from customers left join orders 
using(customernumber) left join orderdetails using(ordernumber) group by customername
having max(orderdate) < CURDATE() - INTERVAL 1 YEAR AND lifetime_revenue > 100000;

/*Products with declining demand
Products whose quantity sold declined year-over-year
Include products with no sales in latest year */

SELECT productname,order_year,prev_year2,prev_year,current_year
FROM 
(SELECT *,LAG(current_year,1) OVER(PARTITION BY productname ORDER BY order_year)prev_year,
LAG(current_year,2) OVER(PARTITION BY productname ORDER BY order_year)prev_year2
FROM 
(SELECT productname,order_year,MAX(current_year)current_year
FROM 
(SELECT productname,YEAR(orderdate)order_year,SUM(quantityordered)current_year
FROM products LEFT JOIN orderdetails USING(productcode) LEFT JOIN orders USING(ordernumber)
GROUP BY productname,order_year
UNION ALL
SELECT productname,(SELECT MAX(YEAR(orderdate)) FROM orders) as order_year,0 AS current_year
FROM products) as T3 GROUP BY productname,order_year) as T1) as T2
WHERE prev_year2 > prev_year AND prev_year > current_year;

/*Employees managing dormant customers
Rank employees by number of inactive customers */
/* LEFT JOIN keeps all customers
If a customer has NO matching order
All columns from orders become NULL */
SELECT employee_name,inactive_customers,rn
from
(select *, DENSE_RANK() OVER (ORDER BY inactive_customers DESC)rn
FROM 
(SELECT CONCAT(firstname,' ',lastname)employee_name,COUNT(distinct customernumber)inactive_customers
FROM employees LEFT JOIN customers ON employeenumber = salesRepEmployeeNumber
LEFT JOIN orders o USING(customernumber) where o.customernumber is null GROUP BY employee_name) as T1) as T2 order by rn;

#Level 6 — Ranking Inside Ranking (Hard)
/*Top product per customer per year
For each customer & year, find top product by revenue*/

select distinct productname,customername,total_revenue,rn
from
(select *,dense_rank() over(partition by customername,order_year order by total_revenue desc)rn
from
(select productname,customername,year(orderdate)order_year,sum(quantityordered*priceeach)total_revenue
from customers join orders using(customernumber) join orderdetails using(ordernumber) 
join products using(productcode) group by productname,customername,order_year) as T1) as T2 
where rn=1;

/*For each year, which product was the highest-revenue product 
among each customer’s top product*/

select productname,customername,total_revenue,rn1,rn2
from
(select *,dense_rank() over(partition by order_year order by total_revenue desc)rn2
from
(select *,dense_rank() over(partition by customername order by total_revenue desc)rn1
from
(select productname,customername,year(orderdate)order_year,sum(quantityordered*priceeach)total_revenue
from customers join orders using(customernumber) join orderdetails using(ordernumber) 
join products using(productcode) group by productname,customername,order_year) as T1) as T2 
where rn1=1) as T3 where rn2=1;

-- For each year, rank the revenues of each customer’s top product

select productname,customername,total_revenue,rn1,rn2
from
(select *,dense_rank() over(partition by order_year order by total_revenue desc)rn2
from
(select *,dense_rank() over(partition by customername order by total_revenue desc)rn1
from
(select productname,customername,year(orderdate)order_year,sum(quantityordered*priceeach)total_revenue
from customers join orders using(customernumber) join orderdetails using(ordernumber) 
join products using(productcode) group by productname,customername,order_year) as T1) as T2 where rn1=1) as T3;

/*Top customer per employee
For each employee, find their highest-revenue customer*/

select employee_name,customername,total_revenue,rn
from
(select *, dense_rank() over(partition by employee_name order by total_revenue desc)rn
from
(select concat(firstname,' ',lastname)employee_name,customername,
sum(quantityordered*priceeach)total_revenue from employees
join customers on employeenumber = salesrepemployeenumber join orders using(customernumber)
join orderdetails using(ordernumber) group by employee_name,customername) as T1) as T2 where rn=1;

/*Top office per country per year
count total orders
Multi-level grouping + ranking*/

select order_year,country,officecode,total_orders,rn1
from
(select *,dense_rank() over(partition by country,order_year order by total_orders desc)rn1
from
(select year(orderdate)order_year,country,officecode,count(distinct ordernumber)total_orders from employees join customers 
on employeenumber = salesrepemployeenumber join orders using(customernumber)
group by order_year,country,officecode) as T1) as T2 where rn1=1;

#Level 7 — Cumulative & Distribution
/*Pareto customers (80/20)
Identify customers contributing first 80% of company revenue*/

select customername
from
(select *,SUM(total_revenue) OVER(ORDER BY total_revenue DESC)cum_revenue,
SUM(total_revenue) OVER ()overall_revenue
from
(select customername, sum(quantityordered*priceeach)total_revenue from customers join orders
using(customernumber) join orderdetails using(ordernumber) group by customername) as T1) as T2
where cum_revenue / overall_revenue < 0.8;

/*Cumulative order value milestone
For each customer, Identify the order where cumulative sales crossed 50,000 */

select customername,ordernumber,orderdate,cum_sales
from
(select *,SUM(total_sales) OVER(partition by customername order by ordernumber,orderdate)cum_sales
from
(select customername,ordernumber,orderdate,sum(quantityordered*priceeach)total_sales from customers join orders
using(customernumber) join orderdetails using(ordernumber) 
group by customername,ordernumber,orderdate) as T1) as T2 where cum_sales > 50000;

/*For each customer, 
identify the order where cumulative sales crossed(the transition point here you use lag and comapre too with orders prev_cum_sales) 50,000 .
or
find the first order where cumulative sales changes from below 50,000 to ≥ 50,000.
or
Identify the exact order that caused cumulative sales to cross the 50,000 threshold. */

select customername,ordernumber,orderdate,cum_sales
from
(SELECT *,LAG(cum_sales,1,0) OVER(PARTITION BY customername ORDER BY orderdate, ordernumber)prev_cum_sales
from
(select *,SUM(total_sales) OVER(partition by customername order by orderdate, ordernumber)cum_sales
from
(select customername,ordernumber,orderdate,sum(quantityordered*priceeach)total_sales from customers join orders
using(customernumber) join orderdetails using(ordernumber) 
group by customername,ordernumber,orderdate) as T1) as T2) as T3 
WHERE prev_cum_sales < 50000 AND cum_sales >= 50000;

/*Here LAG(cum_sales,1,0) extra 0 added Because for the first order of each customer, 
there is no previous row ,if we dnt use 0 then prev row will be discarded and we need that row to compare less than 50000 cum sales */

/*For each customer, 
find the first order where cumulative sales became ≥ 50,000 */

select customername,ordernumber,orderdate,cum_sales
from
(SELECT *, ROW_NUMBER() OVER (PARTITION BY customername ORDER BY cum_sales) rn
from
(select *,SUM(total_sales) OVER(partition by customername order by ordernumber,orderdate)cum_sales
from
(select customername,ordernumber,orderdate,sum(quantityordered*priceeach)total_sales from customers join orders
using(customernumber) join orderdetails using(ordernumber) 
group by customername,ordernumber,orderdate) as T1) as T2 where cum_sales >= 50000) as T3 where rn=1;

/*Running average order value
Compute running average order value per customer over time*/

select customername,orderdate,avg_order_value
from
(select *, avg(total_value) over(partition by customername order by orderdate)avg_order_value
from
(select customername,orderdate, sum(quantityordered*priceeach)total_value from customers join orders
using(customernumber) join orderdetails using(ordernumber) 
group by customername,orderdate) as T1) as T2;

#Level 8 — Payments vs Sales (ClassicModels Favorite)
/*Customers with payment delays
Compare total sales vs total payments
Rank customers by outstanding balance*/

SELECT customername,outstanding_balance, DENSE_RANK() OVER (ORDER BY outstanding_balance) AS rn
FROM 
(SELECT c.customername,COALESCE(total_payments, 0) - COALESCE(total_sales, 0)outstanding_balance
FROM customers c
LEFT JOIN 
(SELECT customernumber,SUM(quantityordered*priceeach)total_sales FROM customers 
JOIN orders USING(customernumber) join orderdetails using(ordernumber) 
GROUP BY customernumber) as T1 on c.customernumber = T1.customernumber
LEFT JOIN 
(SELECT customernumber,SUM(amount)total_payments FROM payments join customers using(customernumber) 
GROUP BY customernumber) as T2 on c.customernumber = T2.customernumber) as T3 ORDER BY rn;

/*we put 0 in coalesce if total sales null then we cant substract 1000-null = null,
it shoiuld be 1000-0 = 0 or vice-versa or both null*/

/*High sales, low payments
Customers in top 25% of sales but bottom 25% of payments*/
select customername,total_sales,total_payments
from
(select c.customername,COALESCE(total_sales,0)total_sales,COALESCE(total_payments,0)total_payments,
PERCENT_RANK() OVER(ORDER BY total_sales)pr1,PERCENT_RANK() OVER(ORDER BY total_payments)pr2
from customers c
LEFT JOIN
(select customernumber,sum(quantityordered*priceeach)total_sales from customers join orders
using(customernumber) join orderdetails using(ordernumber) group by customernumber) as T1
ON c.customernumber = T1.customernumber
LEFT JOIN
(select customernumber,sum(amount)total_payments from customers join payments 
using(customernumber) group by customernumber) as T2 on c.customernumber = T2.customernumber) 
as T3 where pr1>=0.75 and pr2<=0.25;

/*Employee exposure risk
Employees whose customers have large unpaid balances*/

SELECT employee_name,unpaid_balance,DENSE_RANK() OVER(ORDER BY unpaid_balance DESC)rn
FROM 
(SELECT CONCAT(firstname,' ',lastname)employee_name,
SUM(COALESCE(total_sales,0) - COALESCE(total_payments,0))unpaid_balance FROM employees e
JOIN customers c ON e.employeenumber = c.salesrepemployeenumber
LEFT JOIN 
(SELECT customernumber,SUM(quantityordered*priceeach)total_sales FROM orders JOIN orderdetails 
USING(ordernumber) GROUP BY customernumber) as T1 ON c.customernumber = T1.customernumber
LEFT JOIN 
(SELECT customernumber,SUM(amount)total_payments FROM payments GROUP BY customernumber) as T2
ON c.customernumber = T2.customernumber GROUP BY e.employeenumber, employee_name) as T3
WHERE unpaid_balance > 0;
#or
select employee_name,unpaid_balance,DENSE_RANK() OVER (ORDER BY unpaid_balance DESC)rn
from
(select CONCAT(firstname,' ',lastname)employee_name,sum(coalesce(total_sales,0)-coalesce(total_payments,0))unpaid_balance
from employees e JOIN customers c ON e.employeenumber = c.salesrepemployeenumber
LEFT JOIN
(select customernumber,sum(quantityordered*priceeach)total_sales from employees 
join customers ON employeenumber = salesrepemployeenumber join orders using(customernumber) 
join orderdetails using(ordernumber) group by customernumber) as T1 on c.customernumber = T1.customernumber
LEFT JOIN
(select customernumber,sum(amount)total_payments from employees 
join customers ON employeenumber = salesrepemployeenumber join payments 
using(customernumber) group by customernumber) as T2 on c.customernumber = T2.customernumber 
GROUP BY e.employeenumber, employee_name) as T3 where unpaid_balance > 0;

#Level 9 — Multi-Constraint Brain-Twisters
/*Customers profitable but shrinking
Total revenue > average customer revenue But sales declined year-over-year*/







/*Products ordered frequently but low revenue
High order count but below-average revenue*/

/*Countries with strong growth but weak profitability
Sales increasing year-over-year
Profit margins declining*/

#Level 10 — Ultimate Interview Questions
/*Best customer lifecycle
Combine:order frequency, revenue, active years
Rank customers*/



/*Hidden churn
Customers active in earlier years but missing in recent periods
Still among top revenue contributors*/



