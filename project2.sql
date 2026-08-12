CREATE DATABASE DataTransformer;
USE DataTransformer;

-- 1. Create Tables
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    Email VARCHAR(100),
    RegistrationDate DATE
);

--2.Insert Data
INSERT INTO Customers VALUES 
(1, 'John', 'Doe', ' john.doe@email.com ', '2022-03-15'),
(2, 'Jane', 'Smith', 'jane.smith@email.com', '2021-11-02'),
(3, 'Mike', 'Taylor', 'mike.t@email.com', '2023-01-10');


CREATE TABLE Orders (
    OrderID INT PRIMARY KEY,
    CustomerID INT,
    OrderDate DATE,
    TotalAmount DECIMAL(10, 2),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);
--Insert Data
INSERT INTO Orders VALUES 
(101, 1, '2023-07-01', 150.50),
(102, 2, '2023-07-03', 200.75),
(103, 1, '2023-08-10', 1200.00),
(104, NULL, '2023-08-15', 600.00);

CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY,
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    Department VARCHAR(50),
    HireDate DATE,
    Salary DECIMAL(10, 2)
);
--Insert Data
INSERT INTO Employees VALUES 
(1, 'Mark', 'Johnson', 'Sales', '2020-01-15', 50000.00),
(2, 'Susan', 'Lee', 'HR', '2021-03-20', 55000.00),
(3, 'John', 'Miller', 'IT', '2019-05-12', 75000.00);

----------------------------QUERIES---------------------------------
-- 1. INNER JOIN: Retrieve all orders and customer details where orders exist --
SELECT Orders.OrderID, Orders.OrderDate, Orders.TotalAmount, Customers.FirstName, Customers.LastName 
FROM Orders
INNER JOIN Customers ON Orders.CustomerID = Customers.CustomerID;

---------------------------ANSWER------------------------------------
-- +---------+------------+-------------+-----------+----------+
-- | OrderID | OrderDate  | TotalAmount | FirstName | LastName |
-- +---------+------------+-------------+-----------+----------+
-- |     101 | 2023-07-01 |      150.50 | John      | Doe      |
-- |     102 | 2023-07-03 |      200.75 | Jane      | Smith    |
-- +---------+------------+-------------+-----------+----------+
-- 2 rows in set (0.00 sec)


--2.LEFT JOIN: Retrieve all customers and their corresponding orders (if any) --
SELECT c.CustomerID, c.FirstName, c.LastName, o.OrderID, o.TotalAmount
FROM Customers c
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID;

---------------------------ANSWER------------------------------------
-- +------------+-----------+----------+---------+-------------+
-- | CustomerID | FirstName | LastName | OrderID | TotalAmount |
-- +------------+-----------+----------+---------+-------------+
-- |          1 | John      | Doe      |     101 |      150.50 |
-- |          2 | Jane      | Smith    |     102 |      200.75 |
-- +------------+-----------+----------+---------+-------------+
-- 2 rows in set (0.00 sec)


--3.Retrieve all orders and their corresponding customers (if any) --
SELECT o.OrderID, o.TotalAmount, c.FirstName, c.LastName
FROM Customers c
RIGHT JOIN Orders o ON c.CustomerID = o.CustomerID;

---------------------------ANSWER------------------------------------
-- +---------+-------------+-----------+----------+
-- | OrderID | TotalAmount | FirstName | LastName |
-- +---------+-------------+-----------+----------+
-- |     101 |      150.50 | John      | Doe      |
-- |     102 |      200.75 | Jane      | Smith    |
-- +---------+-------------+-----------+----------+
-- 2 rows in set (0.00 sec)

--4. FULL OUTER JOIN Retrieve all customers and all orders, regardless of matching --
SQL Server / PostgreSQL:
SELECT c.CustomerID, c.FirstName, c.LastName, o.OrderID, o.TotalAmount
FROM Customers c
FULL OUTER JOIN Orders o ON c.CustomerID = o.CustomerID;

-- MySQL alternative (LEFT JOIN UNION RIGHT JOIN):
SELECT c.CustomerID, c.FirstName, c.LastName, o.OrderID, o.TotalAmount
FROM Customers c
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID
UNION
SELECT c.CustomerID, c.FirstName, c.LastName, o.OrderID, o.TotalAmount
FROM Customers c
RIGHT JOIN Orders o ON c.CustomerID = o.CustomerID;

---------------------------ANSWER------------------------------------
-- +------------+-----------+----------+---------+-------------+
-- | CustomerID | FirstName | LastName | OrderID | TotalAmount |
-- +------------+-----------+----------+---------+-------------+
-- |          1 | John      | Doe      |     101 |      150.50 |
-- |          2 | Jane      | Smith    |     102 |      200.75 |
-- +------------+-----------+----------+---------+-------------+
-- 2 rows in set (0.01 sec)


--5.Subquery - customers with orders above average TotalAmount --
SELECT DISTINCT c.CustomerID, c.FirstName, c.LastName
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID
WHERE o.TotalAmount > (SELECT AVG(TotalAmount) FROM Orders);

---------------------------ANSWER------------------------------------
-- +------------+-----------+----------+
-- | CustomerID | FirstName | LastName |
-- +------------+-----------+----------+
-- |          2 | Jane      | Smith    |
-- +------------+-----------+----------+
-- 1 row in set (0.00 sec)
   
--6.Subquery - employees with salary above average salary --
SELECT EmployeeID, FirstName, LastName, Salary
FROM Employees
WHERE Salary > (SELECT AVG(Salary) FROM Employees);

---------------------------ANSWER------------------------------------
-- +------------+-----------+----------+----------+
-- | EmployeeID | FirstName | LastName | Salary   |
-- +------------+-----------+----------+----------+
-- |          2 | Susan     | Lee      | 55000.00 |
-- +------------+-----------+----------+----------+
-- 1 row in set (0.00 sec) 

--7. Extract year and month from OrderDate --
SELECT OrderID, OrderDate,
       EXTRACT(YEAR FROM OrderDate)  AS OrderYear,
       EXTRACT(MONTH FROM OrderDate) AS OrderMonth
FROM Orders;

---------------------------ANSWER------------------------------------
-- +---------+------------+-----------+------------+
-- | OrderID | OrderDate  | OrderYear | OrderMonth |
-- +---------+------------+-----------+------------+
-- |     101 | 2023-07-01 |      2023 |          7 |
-- |     102 | 2023-07-03 |      2023 |          7 |
-- +---------+------------+-----------+------------+
-- 2 rows in set (0.00 sec)

--8.Difference in days between OrderDate and current date--
SELECT OrderID, OrderDate,
       DATEDIFF(CURRENT_DATE, OrderDate) AS DaysDifference
FROM Orders;

---------------------------ANSWER(example, run date ke hisab se change hoga):---
-- +---------+------------+----------------+
-- | OrderID | OrderDate  | DaysDifference |
-- +---------+------------+----------------+
-- |     101 | 2023-07-01 |           1138 |
-- |     102 | 2023-07-03 |           1136 |
-- +---------+------------+----------------+
-- 2 rows in set (0.00 sec)

--9.Format OrderDate as 'DD-MMM-YYYY'--
SELECT OrderID, DATE_FORMAT(OrderDate, '%d-%b-%Y') AS FormattedDate
FROM Orders;

---------------------------ANSWER------------------------------------
-- +---------+---------------+
-- | OrderID | FormattedDate |
-- +---------+---------------+
-- |     101 | 01-Jul-2023   |
-- |     102 | 03-Jul-2023   |
-- +---------+---------------+
-- 2 rows in set (0.00 sec)

--10.Concatenate FirstName and LastName -> full name
SELECT CONCAT(FirstName, ' ', LastName) AS FullName
FROM Customers;

---------------------------ANSWER------------------------------------
-- +------------+
-- | FullName   |
-- +------------+
-- | John Doe   |
-- | Jane Smith |
-- +------------+
-- 2 rows in set (0.00 sec)

--11.Replace part of a string ('John' -> 'Jonathan')--
SELECT FirstName, REPLACE(FirstName, 'John', 'Jonathan') AS UpdatedName
FROM Customers;

---------------------------ANSWER------------------------------------
-- +-----------+-------------+
-- | FirstName | UpdatedName |
-- +-----------+-------------+
-- | John      | Jonathan    |
-- | Jane      | Jane        |
-- +-----------+-------------+
-- 2 rows in set (0.00 sec)

--12.Convert FirstName to uppercase, LastName to lowercase --
SELECT UPPER(FirstName) AS FirstNameUpper, LOWER(LastName) AS LastNameLower
FROM Customers;

---------------------------ANSWER------------------------------------
-- +----------------+---------------+
-- | FirstNameUpper | LastNameLower |
-- +----------------+---------------+
-- | JOHN           | doe           |
-- | JANE           | smith         |
-- +----------------+---------------+
-- 2 rows in set (0.00 sec)

--13.Trim extra spaces from Email field--
SELECT TRIM(Email) AS CleanedEmail
FROM Customers;

---------------------------ANSWER------------------------------------
-- +----------------------+
-- | CleanedEmail         |
-- +----------------------+
-- | john.doe@email.com   |
-- | jane.smith@email.com |
-- +----------------------+
-- 2 rows in set (0.00 sec)

--14.Running total of TotalAmount for each order--
SELECT OrderID, OrderDate, TotalAmount,
       SUM(TotalAmount) OVER (ORDER BY OrderDate) AS RunningTotal
FROM Orders;

---------------------------ANSWER------------------------------------
-- +---------+------------+-------------+--------------+
-- | OrderID | OrderDate  | TotalAmount | RunningTotal |
-- +---------+------------+-------------+--------------+
-- |     101 | 2023-07-01 |      150.50 |       150.50 |
-- |     102 | 2023-07-03 |      200.75 |       351.25 |
-- +---------+------------+-------------+--------------+
-- 2 rows in set (0.00 sec)

--15. Rank orders based on TotalAmount using RANK()--
SELECT OrderID, TotalAmount,
       RANK() OVER (ORDER BY TotalAmount DESC) AS OrderRank
FROM Orders;

---------------------------ANSWER------------------------------------
-- +---------+-------------+-----------+
-- | OrderID | TotalAmount | OrderRank |
-- +---------+-------------+-----------+
-- |     102 |      200.75 |         1 |
-- |     101 |      150.50 |         2 |
-- +---------+-------------+-----------+
-- 2 rows in set (0.00 sec)

--16. Discount based on TotalAmount(>1000: 10% off, >500: 5% off, else 0)--
SELECT OrderID, TotalAmount,
       CASE
           WHEN TotalAmount > 1000 THEN TotalAmount * 0.10
           WHEN TotalAmount > 500  THEN TotalAmount * 0.05
           ELSE 0
       END AS Discount
FROM Orders;

---------------------------ANSWER------------------------------------
-- +---------+-------------+----------+
-- | OrderID | TotalAmount | Discount |
-- +---------+-------------+----------+
-- |     101 |      150.50 |     0.00 |
-- |     102 |      200.75 |     0.00 |
-- +---------+-------------+----------+
-- 2 rows in set (0.00 sec)

--17.Categorize employees' salary as High/Medium/Low(High: >60000, Medium: 40000-60000, Low: <40000)--
SELECT EmployeeID, FirstName, LastName, Salary,
       CASE
           WHEN Salary > 60000 THEN 'High'
           WHEN Salary BETWEEN 40000 AND 60000 THEN 'Medium'
           ELSE 'Low'
       END AS SalaryCategory
FROM Employees;

---------------------------ANSWER------------------------------------
-- +------------+-----------+----------+----------+----------------+
-- | EmployeeID | FirstName | LastName | Salary   | SalaryCategory |
-- +------------+-----------+----------+----------+----------------+
-- |          1 | Mark      | Johnson  | 50000.00 | Medium         |
-- |          2 | Susan     | Lee      | 55000.00 | Medium         |
-- +------------+-----------+----------+----------+----------------+
-- 2 rows in set (0.00 sec)