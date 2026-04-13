#SQL Practice Questions (WHERE, ORDER BY,GROUP BY) – 20 Questions
#1. List all orders from the state of Germany.
 select * from superstore where country = 'germany';
 
#2. Find all orders where sales are greater than 500.
select * from superstore where sales>500 order by sales;

#3. Retrieve all orders where profit is negative.
select * from superstore where profit<0;

#4. Show all products that belong to the Technology category.
select * from superstore where category = 'technology';

#5. List all customers whose name starts with the letter A.
select * from superstore where customer_name like 'a%';

#6. Show orders placed after 1st January 2019.
select * from superstore where order_date > "2019-01-01";

#7. Find orders with a discount greater than 20%.
# no column named discount

#8. Display orders from the Consumer segment.
select * from superstore where segment = 'consumer';

#9. Sort all orders by highest sales.
select * from superstore order by sales desc;

#10. Sort customers in alphabetical order.
select * from superstore order by customer_name;

#11. Sort orders by most recent order date.
select * from superstore order by order_date desc;

#12. Sort orders by category, then by sales descending.
SELECT * FROM Superstore ORDER BY Category, Sales DESC;

#13. Find total sales for each state.
SELECT State,SUM(Sales)total_sales FROM Superstore GROUP BY State;

#14. Group orders by category and find total profit.
SELECT Category,SUM(Profit)total_profit FROM Superstore GROUP BY Category;

#15. Find the number of orders placed in each city.
SELECT City,COUNT(distinct Order_ID)count_orders FROM Superstore GROUP BY City; 
#it counts unique order_id like if one order has 7 products then w/o distinct it will count as 7 but with distict just 1.

#16. Show average sales for each product sub-category.
SELECT Sub_Category,AVG(Sales)avg_sales FROM Superstore GROUP BY Sub_Category;

#17. List states where total profit is greater than 10,000.
SELECT State,SUM(Profit)total_profit FROM Superstore GROUP BY State HAVING total_profit > 10000;
#In aggregated query without GROUP BY, it will throw an error

# show total sales by the customer
SELECT Customer_Name,SUM(Sales)total_sales FROM Superstore GROUP BY Customer_Name;