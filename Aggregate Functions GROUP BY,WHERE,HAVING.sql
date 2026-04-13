# Aggregate Fucntions
# sum()   : addition of all numbers in the number column
# avg()   : average of all numbers in the number column
# min()   : number : smallest number  date: first date text: alphabetically first value
# max()   : number : largest number   date: last date  text: alphabetically last value
# count() : count all not null values in the column
-- note : all agrregate fucntions ignore null values

use day4;
select sum(salary),avg(salary),min(salary),max(salary),count(salary),count(*) from myemp;
select count(emp_id),count(distinct job_id), count(distinct dep_id) from myemp;
select count(emp_id),count(email)count_email, sum(isnull(email))missing_count,
(count(*)-count(email)) from myemp;

 -- rows count
 select count(*) from myemp;

# Clause GROUP BY: Summary Tables
-- department wise total salary
select dep_id , sum(salary)total_salary from myemp group by dep_id order by dep_id;

-- total salary by job_id
select job_id , sum(salary)total_salary from myemp group by job_id order by job_id;

-- total employees by dep_id
select dep_id , count(emp_id)total_employee from myemp group by dep_id order by dep_id;

-- total employees and total managers by dep_id
select dep_id, count(emp_id)total_employee, count(distinct mgr_id)total_managers
from myemp group by dep_id;

-- total employees hired by hire year and department
select year(hire_date)hire_year,dep_id,count(emp_id)emp_count from myemp 
group by hire_year,dep_id order by hire_year;

-- total employees by dep_id and mgr_id
select dep_id,mgr_id, count(emp_id) from myemp group by dep_id,mgr_id order by dep_id;

-- employees hired per month name
select monthname(hire_date)hire_month,count(emp_id) from myemp 
group by hire_month order by hire_month;

-- find avg, min, and max salary per department
select dep_id,avg(salary),min(salary),max(salary) from myemp
group by dep_id order by dep_id;

# HAVING Clause: filter on aggregated column
select dep_id, sum(salary)total_salary from myemp group by dep_id having total_salary > 100000;

select dep_id, sum(salary)total_salary from myemp where dep_id in (50,60,70) group by dep_id
order by dep_id;

# departments having more than 10 employees
select dep_id, count(emp_id)total_emp from myemp group by dep_id having total_emp > 10
order by dep_id;

# avg salary & avg commission for job_id earning commission
select job_id,avg(salary),avg(commission_pct) from myemp where commission_pct > 0
group by job_id;

# count of employees hired per department after year 2000
SELECT dep_id,COUNT(emp_id)emp_count FROM myemp WHERE YEAR(hire_date) > 2000
GROUP BY dep_id;

# departments with most hired employees after year 2000
SELECT dep_id,COUNT(emp_id)emp_count FROM myemp WHERE YEAR(hire_date) > 2000
GROUP BY dep_id order by emp_count desc limit 1;

# find department wise emp-to-mgr ratio (= emp count/mgr count)
SELECT dep_id,ROUND(COUNT(emp_id)/COUNT(distinct mgr_id))ratioemp_mgr FROM myemp 
GROUP BY dep_id order by dep_id;

#if mgr_id = 0 in any of the departments then
SELECT dep_id,
       CASE 
         WHEN COUNT(DISTINCT mgr_id) = 0 THEN NULL
         ELSE ROUND(COUNT(emp_id) / COUNT(DISTINCT mgr_id))
       END AS ratioemp_mgr
FROM myemp GROUP BY dep_id ORDER BY dep_id;


