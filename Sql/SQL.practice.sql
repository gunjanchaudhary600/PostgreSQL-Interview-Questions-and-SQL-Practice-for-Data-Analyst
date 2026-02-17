create database gunjandb;

create table Employee(
EmpID int not null,
EmpName varchar,
Gender char,
Salary int,
City char(20)
);

insert into Employee
values(1,'Arjun','M',75000,'Pune'),
(2,'Sneha','F',60000,'Noida'),
(3,'Vikram','M',70000,'Kerala'),
(4,'Gunjan','F',80000,'Rajasthan'),
(5,'Sakshi','F',55000,'Delhi');

create table Employee_detail(
EmpID int not null,
project varchar,
EmpPosition char(20),
DOJ date
);

insert into Employee_detail
values(1,'P1','Executive','26-01-2019'),
(2,'P2','Executive','04-05-2020'),
(3,'P1','Lead','21-10-2021'),
(4,'P3','Manager','29-11-2019'),
(5,'P2','Manager','02-08-2020');

select * from Employee;

-- 1. Find the list of employees whose salary ranges between 50k to 7k.
select EmpName, Salary from employee
where Salary > 50000 and Salary < 70000;
-- unother method used
select EmpName , Salary from employee
where salary between 50000 and 70000;

-- 2. Write a query to retieve the list of employees from the same city.
select *
from Employee E1 , Employee E2
where E1.city = E2.city and E1.empid != E2.empid

-- 3. Query to find the null values in the Employee table.
select * from employee
where EmpId is null;

-- 4. Query to find the cumulative sum of employee's salary.
select empId, empname, salary, sum(salary) over (order by empid) as cumulative_slry
from employee

-- 5. What's the male and female employees ratio.
select 
(count(*) filter (where gender = 'M')* 100.0 / count(*)) as maleratio,
(count(*) filter(where gender ='F')* 100.0 / count(*)) as femaleratio
from employee;

-- 6. Write a query to fetch 50% records from the employee table.
select * from employee
where empid<=(select count(empid)/2 from employee);
-- unother method to use
select * from 
(select *, row_number() over(order by empid) as Rownumber from employee) as emp
where emp.rownumber <= (select count(empid)/2 from employee);

-- 7. Query to fetch the employee's salary but replace the last 2 digits with 'XX' i.e 12345 will be 123XX
select salary,
(substring(salary::text, 1, length(salary::text)-2),'XX') as masked_no
from Employee;
-- unother method
select salary,
concat(substring(Salary::text, 1, length(salary::text)-2), 'XX') as masked_no 
from Employee;
-- unother method 
select salary,
concat(left(cast(Salary as text), length(cast(Salary as text))-2),'XX') as masked_no
from employee

-- 8. Write a query to fatch even and odd rows from employee table.
-- Odd number
select * from
(select *, row_number() over(order by empid) as rownumber from employee) as emp
where emp.rownumber % 2 = 0

-- Even number
select * from
(select *, row_number() over(order by empid)as rownumber from employee) as emp
where emp.rownumber % 2 = 1
-- unother method
-- MODE()
-- Odd
select * from employee
where mod(empid,2)=0
-- even 
select * from employee
where mod(empid,2)=1

-- 9. Write a query to find all the Employee names whose name:
-- Begin with 'A'
-- Contains 'A' alphabet at second place
-- Contains 'Y' alphabet at second last place
-- Ends with 'L' and contains 4 alphabets before 'L'
-- Begins with 'V' and ends with 'A'
select * from Employee where EmpName like 'A%';
select * from Employee where EmpName like '%a';
select * from Employee where EmpName like '____l'
select * from Employee where EmpName like 'V%A'

-- 10. Write a query to find the list of Employee names which is:
-- starting with vowels (a,e,i,o,u), without duplicates
-- ending with vowels (a,e,i,o,u), without deplicates
-- starting & ending with vowels (a,e,i,o,u), without duplicates

select Distinct EmpName
from Employee
where lower(EmpName) similar to '[aeiou]%';

select distinct EmpName
from Employee
where lower(EmpName) similar to '%[aeiou]';

select distinct EmpName
from Employee
where lower(EmpName) similar to '[aeiou]%[aeiou]';

-- 11. Find Nth highest salary from employee table with and without using the Top/Limit keywords.
-- General solution without using Top/Limit 
select Salary from Employee E1
where N-1 = (
select count(distinct(E2.Salary))
from Employee E2
where E2.Salary > E1.Salary
);
-- OR --
select Salary from Employee E1
where N = (
select count(distinct(E2.Salary))
from Employee E2
where E2.Salary >= E1.Salary
);

-- Using Limit 
select Salary from Employee
order by Salary desc
limit 1 offset n-1

-- 12. Write a query to find and remove duplicate records  from a table.
select EmpID, EmpName, gender Salary, city,
count(*) as duplicate_count 
from Employee
group by EmpID, EmpName, gender, Salary, city
having count(*) > 1;

-- OR -- Delete duplicate value
delete from Employee
where EmpID in 
(select EmpID from Employee
group by EmpID
havind count(*) > 1);

-- 13. Query to retrive the list of employees working in some project.
with cte as 
(select e.EmpID, e.EmpName, ed.Project
from Employee as e
inner join EmployeeDetail as ed
on e.EmpID = ed.EmpID)
select c1.EmpName, c2.EmpName, c1.Project
from cte c1, cte c2
where c1.Project = c2.Project and c1.EmpID != c2.EmpId and c1.EmpID< c2.EmpID 

-- 14. Show the employee with the highest salary for each project.
select ed.Project, max(e.Salary) as ProjectSal
from Employee as e
inner join EmployeeDetail as ed
on e.EmpID = ed.EmpID
group by Project
order by ProjectSal desc;

-- OR --
with cte as 
(select project, EmpName, Salary,
row_number() over (partition by project order by salary desc)as a row_rank
from Employee as e 
inner join EmployeeDetail as ed
on e.EmpID = ed.EmpID)
select project, EmpName, salary
from cte 
where row_rank = 1;

-- 15. Query to find the total count of employees joined each year.
select extract('year' from doj) as JoinYear, count(*) as EmpCount
from Employee as e
inner join EmployeeDetail as ed on e.EmpID = ed.EmpID
group by JoinYear 
order by JoinYear asc;

-- 16. Create 3 groups based on salary col, salary less than 1L is low, between 1-2L is medium and above 2L is high.
select EmpName, Salary,
	case 
		when Salary > 70000 then 'high'
		when Salary >= 60000 and Salary <= 70000 then 'Medium'
		else 'Low'
	end as SalaryStatus
from Employee;

-- 17. Query to pivot the data in the Employee table and retrive the total salary for each city.
-- The result should display the EmpID,EmpName, and separate columns for each city 
-- (Mathura, Pune, Delhi), containing the corresponding total salary.
select EmpID, EmpName,
sum(case when city = 'Mathura' then Salary end) as "Mathura",
sum(case when city = 'Pune' then Salary end) as "Pune",
sum(case when city = 'Delhi' then Salary end) as "Delhi"
from Employee
group by EmpID, EmpName;