#Part A – Basic Aggregates + GROUP BY
use dec_25;
# Show each Category and the total Sales for that category, sorted by total sales descending
select category, sum(sales)total_sales from superstore group by category order by total_sales desc;

#For each Region, find the sum of Profit. Sort regions by total profit descending.
select region, sum(profit)total_profit from superstore group by region order by total_profit desc;

#Display Segment and the average Sales for each segment.
select segment, avg(sales)avg_sales from superstore group by segment;

#For every Sub_Category, show the sum of Quantity.
select sub_category, sum(quantity)total_quan from superstore group by sub_category;

#For each Order_ID, show how many rows (line items) it has in the table.
select order_id, count(*)total_rows from superstore group by order_id;

#Show Country and total Sales per country, ordered by total sales descending.
select country, sum(sales)total_sales from superstore group by country order by total_sales desc;

# Part B – WHERE + GROUP BY
# Show Category and total Sales only for orders from France.
select country,category,sum(sales)total_sales from superstore where country ='france'
group by country,category;

# Show City and total Profit only for orders in Germany.
select city,sum(profit)total_profit from superstore where country ='germany'
group by city order by total_profit desc;

#For Category = 'Technology', show total Sales per State.
select state,category,sum(sales)total_sales from superstore where category = 'technology'
group by state,category order by total_sales;

# For orders with Order_Date >= '2022-01-01', show total Sales per City.
select city,order_date,sum(sales)total_sales from superstore where order_date >= '2022-01-01'
group by city,order_date;

# For Segment = 'Corporate', show total Sales and total Profit per Country.
select country,segment,sum(sales)total_sales,sum(profit)total_profit from superstore 
where segment ='corporate' group by country;

# For Sub_Category = 'Bookcases', show total Sales, total Profit per State.
select state,sub_category,sum(sales)total_sales,sum(profit)total_profit from superstore 
where sub_category ='bookcases' group by state;

#Part C – GROUP BY + HAVING
# How State and total Sales only for states where total sales > 2000.
select state, sum(sales)total_sales from superstore group by state having total_sales > 2000
order by total_sales;

# For each City, show City and count of distinct Order_ID
-- Keep only cities where number of orders > 3.
select city, count(distinct order_id)count_order from superstore group by city 
having count_order > 3 order by count_order;

# find the customer whose total sales are greater than the overall average sales of all customers
select customer_name,sum(sales)total_sales FROM superstore GROUP BY customer_name
HAVING total_sales > (select avg(sales)avg_sales from superstore) order by total_sales asc;

# For each Customer_Name, calculate total Sales.
-- Show only customers whose total sales are greater than the overall average customer total sales
SELECT customer_name, SUM(sales)total_sales FROM superstore GROUP BY customer_name 
HAVING SUM(sales) >(SELECT AVG(total_sales)
FROM 
(SELECT SUM(sales)total_sales FROM superstore GROUP BY customer_name) as T1)
ORDER BY total_sales;

# Show Sub_Category and total Profit for those sub-categories where sum of Profit < 0
select sub_category, sum(profit)total_profit from superstore group by sub_category
having total_profit < 0;

# Show Country and number of distinct Order_ID,Keep only countries having 5 or more orders.
select country, count(distinct order_id)count_order from superstore group by country
having count_order >= 5 order by count_order;

# Show Ship_Mode and total Sales where total sales per ship mode is more than 1500.
select ship_mode, sum(sales)total_sales from superstore group by ship_mode
having total_sales > 1500;

#Part D – ORDER BY Variations
#Show Customer_Name and total Profit per customer, ordered by total profit descending.
-- Limit result to top 10 customers (if your SQL supports LIMIT).
select customer_name, sum(profit)total_profit from superstore group by customer_name
order by total_profit desc limit 10;

#Show City and total Sales, ordered by total sales ascending.
select city, sum(sales)total_sales from superstore group by city order by total_sales;

#Show Sub_Category and count of rows (line items) per sub-category, ordered by count descending.
select sub_category, count(*)count_rows from superstore group by sub_category
order by count_rows desc;

#For each Order_ID, calculate average Sales (per row) in that order.
-- List orders sorted by that average descending.
select order_id, avg(sales)avg_sales from superstore group by order_id
order by avg_sales desc;

# Part E – Date-based Aggregates (with GROUP BY)
-- Use functions like YEAR(Order_Date), MONTH(Order_Date), DATE_FORMAT(Order_Date, '%Y-%m').

#Show YEAR(Order_Date) and total Sales per year, sorted by year.
select year(order_date), sum(sales)total_sales from superstore 
group by year(order_date) order by year(order_date);

#Show YEAR(Order_Date), MONTH(Order_Date), and total Sales.
-- Group by year and month, order by year then month.
select year(order_date),month(order_date), sum(sales)total_sales from superstore 
group by year(order_date),month(order_date) order by year(order_date),month(order_date);

#For each YEAR(Order_Date), compute the average days difference between Order_Date and 
-- Ship_Date using DATEDIFF(Ship_Date, Order_Date).
select year(order_date), avg(datediff(ship_date, order_date))avg_diff from superstore 
group by year(order_date) order by year(order_date);

#For each month-year (DATE_FORMAT(Order_Date, '%b-%Y')), show total Profit.
-- Order by total profit descending.
select date_format(order_date,'%b-%Y')diff_month_year, sum(profit)total_profit from superstore 
group by diff_month_year order by total_profit desc;
#b for short month name, #M for Full Month Name, #m for month number,Y for full year like 2026 and y for short year like 26 of 2026.


#Part F – Mixed Conditions (WHERE + GROUP BY + HAVING)
#For Category = 'Technology', show Country and total Profit.
-- Only include countries where total profit from Technology is greater than 500.
select country,sum(profit)total_profit from superstore where category = 'technology'
group by country having total_profit > 500 order by total_profit;

#For each City, calculate total Profit.
-- Show only cities where total Profit < 0 and order them by total profit ascending (most loss first).
select city,sum(profit)total_profit from superstore group by city having total_profit < 0
order by total_profit;

#For each Segment, show average Sales,Show only segments where average sales > 200.
select segment, avg(sales)avg_sales from superstore group by segment having avg_sales > 200
order by avg_sales;

#For each State, compute total Sales divided by number of distinct Order_ID 
-- (i.e., average sales per order).Show only states where this value is > 300.
select state, (sum(sales)/count(distinct order_id))avgsales_order  from superstore 
group by state having avgsales_order > 300 order by avgsales_order;

#For rows where Category = 'Office Supplies', group by Country and compute total Profit.
-- Keep only countries where total profit > 1000.
select country,sum(profit)total_profit from superstore where category = 'office supplies'
group by country having total_profit > 1000 order by total_profit;

use dec_25;
#Part G – Slightly Tricky / Thinking-based
#For each Country, find the customer with the highest total Sales.
-- (Hint: can be done with subquery using MAX(total_sales) per country.)

select customer_name,country,max_sales
from
(select *,max(total_sales) over(partition by country)max_sales
from
(select country,customer_name,sum(sales)total_sales from superstore group by country,customer_name) as T1) as T2
where max_sales = total_sales order by max_sales desc;

#Find orders with total sales above 90th percentile of all order totals
-- Step 1: Find total Sales per Order_ID.
-- Step 2: Filter orders whose total sales are in the top 10% 
-- (if you want a challenge; can start with “greater than some fixed threshold” instead).

select order_id,total_sales,percent_rank_value
from
(select *,percent_rank() over(order by total_sales)percent_rank_value
from
(select order_id, sum(sales)total_sales from superstore group by order_id) as T1) as T2
where percent_rank_value>=0.9;

#For each combination of Country and Segment, find total Sales and total Profit.
-- Order by Country, then by total profit descending.

select country,segment, sum(sales)total_sales, sum(profit)total_profit from superstore
group by country,segment order by country,total_profit desc;
