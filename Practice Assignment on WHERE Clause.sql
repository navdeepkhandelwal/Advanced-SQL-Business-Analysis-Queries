#List all orders from the state of California.
SELECT state FROM superstore WHERE state = "California";

#Find all orders where sales are greater than 500.
SELECT sales FROM superstore WHERE sales > 500;

#Retrieve all orders where profit is negative.
SELECT profit FROM superstore WHERE profit < 0;

#Show all products that belong to the Technology category.
SELECT product_name,category FROM superstore WHERE category = "technology";

#Show orders where the sub-category is Chairs.
SELECT order_id,sub_category FROM superstore WHERE sub_category = "chairs";

#List all orders from the Consumer segment.
SELECT order_id,segment FROM superstore WHERE Segment = "Consumer";

#Find all orders from the South region.
SELECT order_id,region FROM superstore WHERE region = "south";

#Show orders shipped using Second Class mode.
SELECT ship_date,ship_mode FROM superstore WHERE ship_mode = "second class";

#Find orders with a discount greater than 20%.
SELECT order_id,discount FROM superstore WHERE State = "California";

#Show orders where quantity is 5 or more.
#List all orders from the state of California.
SELECT state FROM superstore WHERE state = "California";

#Find all orders where sales are greater than 500.
SELECT sales FROM superstore WHERE sales > 500;

#Retrieve all orders where profit is negative.
SELECT profit FROM superstore WHERE profit < 0;

#Show all products that belong to the Technology category.
SELECT product_name,category FROM superstore WHERE category = "technology";

#Show orders where the sub-category is Chairs.
SELECT order_id,sub_category FROM superstore WHERE sub_category = "chairs";

#List all orders from the Consumer segment.
SELECT order_id,segment FROM superstore WHERE Segment = "Consumer";

#Find all orders from the South region.
SELECT order_id,region FROM superstore WHERE region = "south";

#Show orders shipped using Second Class mode.
SELECT ship_date,ship_mode FROM superstore WHERE ship_mode = "second class";

#Retrieve orders where profit is between 0 and 100.
SELECT order_id,profit FROM superstore WHERE profit between 0 and 100 order by profit;

#Show orders where sales fall between 100 and 300.
SELECT order_id,sales FROM superstore WHERE sales between 100 and 300 order by sales;

#List all customers whose names start with the letter A.
select distinct customer_name from superstore where customer_name like 'a%' order by customer_name;

#Show all orders from New York City.
select state,order_id from superstore where state = 'newyork';

#Retrieve orders placed after 1st January 2021
select order_id,order_date from superstore where order_date > "2021-01-01" order by order_date;

#Identify orders where ship date is earlier than order date.
select order_id,ship_date,order_date from superstore where ship_date < order_date;

#List all orders that do NOT belong to Office Supplies.
select order_id,category from superstore where category != 'office supplies';

#Find orders where profit is exactly zero.
select order_id,profit from superstore where profit = 0;

#Show orders from the United States only.
select order_id,country from superstore where country = 'united states';

#Find orders where sales are less than profit.
select order_id, sales, profit from superstore where sales < profit;