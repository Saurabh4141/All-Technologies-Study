# Database Interview Plan — Backend Developer (5 years, Node.js + PostgreSQL/MySQL)


| Level | Meaning | Time to give |
|---|---|---|
| 🔴 **Must know** | High-priority fundamentals for the target role. | ~60% |
| 🟡 **Often asked** | Intermediate practice relevant to the role. | ~30% |
| ⚪ **Rare** | Additional practice. | ~10% |

Coding questions only. 78 questions (original IDs retained; new IDs 44–78). Examples target MySQL 8 and PostgreSQL; run exercises independently on practice data. Unless specified, sales examples use all orders; filter paid orders for realized revenue. Assume valid dates and primary keys. First finish all "Must know". Then "Often asked". Finally "Rare".

---

# 🔴 MUST KNOW

## <span style="color:#2563eb">**Coding round — write these SQL queries by hand**</span>

Practice tables:
```sql
employees(id, name, salary, dept_id, manager_id, hire_date)
departments(id, name)
customers(id, name, email, city, created_at)
orders(id, customer_id, amount, status, created_at)
products(id, name, stock)
order_items(order_id, product_id, quantity, unit_price)
```

##### 1. Find the second-highest salary. (Write it in 2 ways.) — the most asked SQL question

**ANS :**

```sql

-- Way 1: Simple method – Can find the Nth-highest salary
SELECT distinct salary FROM employees WHERE salary IS NOT NULL order by salary desc limit 1 offset 1 ;

-- Way 2: Subquery method – Finds only the 2nd-highest salary.
SELECT MAX(salary) FROM employees
WHERE salary < (SELECT MAX(salary) FROM employees);

-- Way 3: Window function – Can find the Nth-highest salary.
SELECT DISTINCT salary FROM (
  SELECT salary, DENSE_RANK() OVER (ORDER BY salary DESC) AS rnk FROM employees WHERE salary IS NOT NULL
) t WHERE rnk = 2;
```
For the Nth highest distinct salary, use `OFFSET N-1` (calculate the number first) or `rnk = N`. Way 2 only finds the second highest.

##### 2. Find the top 3 salaries in each department

**ANS :**

```sql

-- Way 1: Self JOIN + GROUP BY
SELECT DISTINCT
    e1.dept_id,
    e1.salary
FROM employees e1
JOIN employees e2
    ON e1.dept_id = e2.dept_id
WHERE e1.salary <= e2.salary
GROUP BY e1.dept_id, e1.salary
HAVING COUNT(DISTINCT e2.salary) <= 3
ORDER BY e1.dept_id, e1.salary DESC;

-- Way 2: DENSE_RANK() + PARTITION BY

SELECT DISTINCT dept_id, salary
FROM (
    SELECT
        dept_id,
        salary,
        DENSE_RANK() OVER (
            PARTITION BY dept_id
            ORDER BY salary DESC
        ) AS rnk
    FROM employees
    WHERE dept_id IS NOT NULL AND salary IS NOT NULL
) t
WHERE rnk <= 3;
```
`PARTITION BY dept_id` = start the ranking again for every department.

##### 3. Show all employees with their department name. Include employees who have no department

**ANS :**

```sql
SELECT e.name, d.name AS dept
FROM employees e LEFT JOIN departments d ON d.id = e.dept_id;
```

##### 4. Find customers who never placed an order. (Know 3 ways.)

**ANS :**

```sql
-- Way 1
SELECT c.* FROM customers c
LEFT JOIN orders o ON o.customer_id = c.id
WHERE o.id IS NULL;

-- Way 2 (best)
SELECT c.* FROM customers c
WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.id);

-- Way 3 (risky)
SELECT * FROM customers WHERE id NOT IN (SELECT customer_id FROM orders WHERE customer_id IS NOT NULL);
```

##### 5. Find employees who earn more than their manager

**ANS :**

```sql
SELECT e.name FROM employees e
JOIN employees m ON m.id = e.manager_id
WHERE e.salary > m.salary;
```
This is a **self join**: the same table joined with itself.

##### 6. Show employee count and average salary per department. Only departments with more than 5 people

**ANS :**

```sql
SELECT dept_id, COUNT(*) AS cnt, ROUND(AVG(salary), 2) AS avg_sal
FROM employees GROUP BY dept_id HAVING COUNT(*) > 5;
```

##### 7. Find duplicate emails. Then delete the duplicates, keeping the row with the lowest id

**ANS :**

```sql
SELECT email, COUNT(*) FROM customers WHERE email IS NOT NULL GROUP BY email HAVING COUNT(*) > 1;

-- PostgreSQL
DELETE FROM customers a USING customers b
WHERE a.email = b.email AND a.id > b.id;

-- MySQL

-- WAY 1
DELETE a FROM customers a
JOIN customers b ON a.email = b.email AND a.id > b.id;

-- WAY 2
DELETE FROM customers WHERE email IS NOT NULL AND Id NOT IN 
(
	select Id from 
	(
		SELECT MIN(ID) as Id, email, count(*) as cnt FROM customers WHERE email IS NOT NULL GROUP BY email 
	) as t
);
```

##### 8. Find employees who earn more than their department's average

**ANS :**

```sql
-- Way 1

SELECT e.id, e.name, e.salary, e.dept_id, s.AvgSal
FROM employees e
JOIN (
    SELECT dept_id, AVG(salary) AS AvgSal
    FROM employees
    GROUP BY dept_id
) s ON s.dept_id = e.dept_id
WHERE e.salary > s.AvgSal;

-- Way 2

SELECT * FROM (
  SELECT e.*, AVG(salary) OVER (PARTITION BY dept_id) AS dept_avg FROM employees e WHERE dept_id IS NOT NULL AND salary IS NOT NULL
) t WHERE salary > dept_avg;
```

##### 9. Find employees earning more than the company's average salary

**ANS :**

```sql
SELECT * FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees);
```
The subquery runs once and gives one number: the average salary of the whole company. `AVG` ignores NULL salaries.

##### 10. Find the highest-paid employee in each department

**ANS :**

```sql
SELECT * FROM (
  SELECT e.*, DENSE_RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS rnk
  FROM employees e
  WHERE dept_id IS NOT NULL AND salary IS NOT NULL
) t WHERE rnk = 1;
```
`DENSE_RANK` returns every employee who ties for the top salary. Use `ROW_NUMBER` if you need exactly one employee per department.

##### 11. Find employees having the same salary

**ANS :**

```sql
SELECT * FROM employees
WHERE salary IN (
  SELECT salary FROM employees
  WHERE salary IS NOT NULL
  GROUP BY salary
  HAVING COUNT(*) > 1
)
ORDER BY salary;
```
The subquery finds salaries that appear more than once. The outer query returns the employees with those salaries.

##### 12. Find employees who joined in the last 30 days

**ANS :**

```sql
-- PostgreSQL
SELECT * FROM employees
WHERE hire_date >= CURRENT_DATE - INTERVAL '30 days';

-- MySQL
SELECT * FROM employees
WHERE hire_date >= CURDATE() - INTERVAL 30 DAY;
```
Keep `hire_date` alone on the left side, without a function around it, so an index on `hire_date` can be used.

##### 13. Find customers who placed more than 3 orders in the last month

**ANS :** "Last month" here means the previous calendar month.

```sql
-- PostgreSQL
SELECT customer_id, COUNT(*) AS order_count
FROM orders
WHERE created_at >= date_trunc('month', CURRENT_DATE) - INTERVAL '1 month'
  AND created_at <  date_trunc('month', CURRENT_DATE)
GROUP BY customer_id
HAVING COUNT(*) > 3;

-- MySQL (only the date range is different)
SELECT customer_id, COUNT(*) AS order_count
FROM orders
WHERE created_at >= DATE_FORMAT(CURDATE() - INTERVAL 1 MONTH, '%Y-%m-01')
  AND created_at <  DATE_FORMAT(CURDATE(), '%Y-%m-01')
GROUP BY customer_id
HAVING COUNT(*) > 3;
```
`WHERE` filters the orders before grouping. `HAVING` filters the groups after counting. If the interviewer means "the last 30 days", use `created_at >= NOW() - INTERVAL '30 days'` instead.

---

## <span style="color:#2563eb">**Transactions in code**</span>

##### 14. How do you run a transaction in Node.js using pg?

**ANS :** Get one client from the pool and use that same client for every statement in the transaction.

```js
const client = await pool.connect();
try {
  await client.query('BEGIN');
  const result = await client.query('UPDATE products SET stock = stock - 1 WHERE id = $1 AND stock > 0', [id]);
  if (result.rowCount !== 1) throw new Error('Product unavailable');
  await client.query('COMMIT');
} catch (err) {
  await client.query('ROLLBACK');
  throw err;
} finally {
  client.release();
}
```

---



## Additional must-know coding questions

##### 44. Find the latest order of each customer.

**ANS :**

```sql
SELECT * FROM (
  SELECT o.*, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY created_at DESC, id DESC) AS rn
  FROM orders o
) t WHERE rn = 1;
```

Assume created_at is NOT NULL. The ID breaks ties.

##### 45. Find the second-highest salary in each department.

**ANS :**

```sql
SELECT DISTINCT dept_id, salary FROM (
  SELECT dept_id, salary, DENSE_RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS rnk
  FROM employees WHERE dept_id IS NOT NULL AND salary IS NOT NULL
) t WHERE rnk = 2;
```



##### 46. Find total order amount for each customer, including customers without orders.

**ANS :**

```sql
SELECT c.id, c.name, COALESCE(SUM(o.amount), 0) AS total
FROM customers c LEFT JOIN orders o ON o.customer_id = c.id
GROUP BY c.id, c.name;
```



##### 47. Find products that have never been sold.

**ANS :**

```sql
SELECT p.* FROM products p
WHERE NOT EXISTS (SELECT 1 FROM order_items oi WHERE oi.product_id = p.id);
```

Assume order_items represents completed sales; otherwise filter by order status.

##### 48. Find employees whose salary is NULL and display it as 0.

**ANS :**

```sql
SELECT id, name, COALESCE(salary, 0) AS salary FROM employees WHERE salary IS NULL;
```



##### 49. Find employees who joined between two dates.

**ANS :**

```sql
SELECT * FROM employees WHERE hire_date >= '2026-01-01' AND hire_date < '2026-02-01';
```



##### 50. Calculate total revenue for each month.

**ANS :**

```sql
-- PostgreSQL
SELECT date_trunc('month', created_at) AS month, SUM(amount) AS revenue
FROM orders WHERE status = 'paid' GROUP BY 1 ORDER BY 1;

-- MySQL
SELECT DATE_FORMAT(created_at, '%Y-%m') AS month, SUM(amount) AS revenue
FROM orders WHERE status = 'paid' GROUP BY 1 ORDER BY 1;
```



##### 51. Fetch records using pagination.

**ANS :**

```sql
SELECT * FROM employees ORDER BY id LIMIT 10 OFFSET 20;
```

Page 3, page size 10. OFFSET = (page - 1) * page size.

##### 52. Insert a record if it does not exist; otherwise update it (UPSERT).

**ANS :**

```sql
-- PostgreSQL
INSERT INTO products (id, name, stock) VALUES (1, 'Pen', 10)
ON CONFLICT (id) DO UPDATE SET stock = EXCLUDED.stock;

-- MySQL 8.0.19+
INSERT INTO products (id, name, stock) VALUES (1, 'Pen', 10) AS new
ON DUPLICATE KEY UPDATE stock = new.stock;
```

Assume id is the primary key.

##### 53. Transfer money between two accounts using a transaction.

**ANS :**

```sql
-- accounts(id PRIMARY KEY, balance DECIMAL(12,2))
-- Both databases; execute statements on one connection.
START TRANSACTION;
SELECT id, balance FROM accounts WHERE id IN (1, 2) ORDER BY id FOR UPDATE;
-- Application: require both rows and source balance >= 100; otherwise ROLLBACK.
UPDATE accounts SET balance = balance - 100 WHERE id = 1 AND balance >= 100;
-- Application: require exactly one affected row; otherwise ROLLBACK.
UPDATE accounts SET balance = balance + 100 WHERE id = 2;
-- Application: require exactly one affected row; otherwise ROLLBACK.
COMMIT;
```

The checks are mandatory application control flow, not SQL comments that enforce it. Roll back on any error. Use InnoDB in MySQL.

##### 54. Prevent overselling when two customers purchase the last product simultaneously.

**ANS :**

```sql
UPDATE products SET stock = stock - 1 WHERE id = 1 AND stock > 0;
```

Check affected rows: 1 = success, 0 = unavailable. If creating an order too, perform both operations in one transaction.

##### 55. Create a composite index for a given query.

**ANS :**

```sql
CREATE INDEX idx_orders_customer_date ON orders(customer_id, created_at);
SELECT * FROM orders WHERE customer_id = 5 AND created_at >= '2026-01-01' ORDER BY created_at;
```



##### 56. Identify and optimize a slow SQL query using EXPLAIN.

**ANS :**

```sql
-- Before and after creating the index
EXPLAIN SELECT * FROM orders WHERE customer_id = 5;
CREATE INDEX idx_orders_customer ON orders(customer_id);
EXPLAIN SELECT * FROM orders WHERE customer_id = 5;
```

Compare plans and row estimates. An index is not always faster; avoid redundant indexes if the composite index above already exists.

##### 57. Create a table with primary key, foreign key, unique, default and check constraints.

**ANS :**

```sql
CREATE TABLE employee_contacts (
  id INT PRIMARY KEY,
  employee_id INT NOT NULL REFERENCES employees(id),
  email VARCHAR(255) NOT NULL UNIQUE,
  priority INT NOT NULL DEFAULT 1 CHECK (priority > 0)
);
```

For MySQL use an explicit table-level FOREIGN KEY (employee_id) REFERENCES employees(id) instead of inline REFERENCES. CHECK is enforced in MySQL 8.0.16+.

##### 58. Update employee salaries based on their department.

**ANS :**

```sql
UPDATE employees SET salary = salary * 1.10 WHERE dept_id = 2;
```

Example: increase department 2 salaries by 10%.

---

# 🟡 OFTEN ASKED

## <span style="color:#2563eb">**More coding queries**</span>

##### 15. Show a running total of order amounts by date

**ANS :**

```sql
SELECT created_at, amount,
       SUM(amount) OVER (ORDER BY created_at, id) AS running_total
FROM orders;
```

##### 16. Show monthly revenue and the change from the previous month

**ANS :**

```sql
-- PostgreSQL
WITH m AS (
  SELECT date_trunc('month', created_at) AS month, SUM(amount) AS revenue
  FROM orders GROUP BY 1
)
SELECT month, revenue,
       revenue - LAG(revenue) OVER (ORDER BY month) AS change
FROM m ORDER BY month;

-- MySQL 8 (only the month line is different)
WITH m AS (
  SELECT DATE_FORMAT(created_at, '%Y-%m-01') AS month, SUM(amount) AS revenue
  FROM orders GROUP BY month
)
SELECT month, revenue,
       revenue - LAG(revenue) OVER (ORDER BY month) AS `change`
FROM m ORDER BY month;
```
In MySQL, `change` is a reserved word, so it needs backticks.
`LAG` = the value from the previous row. This is the previous available month, not necessarily the previous calendar month. To compare calendar months, generate a month series, left join revenue, and fill missing months with zero before applying LAG.

###### Simple MySQL answer (without WITH / CTE)

```sql
SELECT month, revenue,
       revenue - LAG(revenue) OVER (ORDER BY month) AS `change`
FROM (
  SELECT DATE_FORMAT(created_at, '%Y-%m-01') AS month, SUM(amount) AS revenue
  FROM orders
  GROUP BY month
) m
ORDER BY month;
```
The monthly totals are built in a subquery in `FROM` instead of a CTE.


##### 17. Find each customer's first order

**ANS :**

```sql
SELECT * FROM (
  SELECT o.*, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY created_at, id) AS rn
  FROM orders o
) t WHERE rn = 1;
-- PostgreSQL shortcut: SELECT DISTINCT ON (customer_id) * FROM orders ORDER BY customer_id, created_at, id;
```

##### 18. Show order count per status as separate columns (pivot)

**ANS :**

```sql
SELECT customer_id,
       SUM(CASE WHEN status = 'paid' THEN 1 ELSE 0 END)      AS paid,
       SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) AS cancelled
FROM orders GROUP BY customer_id;
```

##### 19. Find departments that have no employees

**ANS :**

```sql
SELECT d.* FROM departments d
WHERE NOT EXISTS (SELECT 1 FROM employees e WHERE e.dept_id = d.id);
```

##### 20. A column has only two values, A and B. Swap them in one query

**ANS :**

```sql
UPDATE t SET col = CASE WHEN col = 'A' THEN 'B' ELSE 'A' END;
```

##### 21. Calculate each product's percentage contribution to total sales

**ANS :**

```sql
SELECT p.name,
       SUM(oi.quantity * oi.unit_price) AS sales,
       ROUND(100.0 * SUM(oi.quantity * oi.unit_price)
             / NULLIF(SUM(SUM(oi.quantity * oi.unit_price)) OVER (), 0), 2) AS pct
FROM order_items oi
JOIN products p ON p.id = oi.product_id
GROUP BY p.id, p.name
ORDER BY sales DESC;
```
`SUM(...) OVER ()` adds up the sales of all products, which gives the total. `100.0` avoids integer division. Works in PostgreSQL and MySQL 8.

##### 22. Find missing IDs in a sequence

**ANS :**

```sql
-- PostgreSQL and MySQL 8: show each gap as a range
SELECT id + 1 AS gap_start, next_id - 1 AS gap_end
FROM (
  SELECT id, LEAD(id) OVER (ORDER BY id) AS next_id
  FROM orders
) t
WHERE next_id - id > 1;

-- PostgreSQL: list every missing ID
SELECT s.id
FROM generate_series((SELECT MIN(id) FROM orders), (SELECT MAX(id) FROM orders)) AS s(id)
LEFT JOIN orders o ON o.id = s.id
WHERE o.id IS NULL;
```
`LEAD(id)` = the ID in the next row. If the next ID is more than 1 higher, the IDs in between are missing.

##### 23. Find the complete employee-manager hierarchy using a recursive CTE

**ANS :**

```sql
WITH RECURSIVE tree AS (
  -- Start: the top boss (no manager)
  SELECT id, name, manager_id, 1 AS level
  FROM employees
  WHERE manager_id IS NULL

  UNION ALL

  -- Repeat: add the people who report to the previous level
  SELECT e.id, e.name, e.manager_id, t.level + 1
  FROM employees e
  JOIN tree t ON e.manager_id = t.id
)
SELECT * FROM tree ORDER BY level, id;
```
The first part runs once. The second part keeps running until no new rows are found. Same syntax in PostgreSQL and MySQL 8.

###### Simple MySQL answer (without WITH / CTE)

```sql
SELECT e1.name AS level_1,
       e2.name AS level_2,
       e3.name AS level_3
FROM employees e1
LEFT JOIN employees e2 ON e2.manager_id = e1.id
LEFT JOIN employees e3 ON e3.manager_id = e2.id
WHERE e1.manager_id IS NULL
ORDER BY level_1, level_2, level_3;
```
One `LEFT JOIN` per level: boss → their reports → the next level. This shows only 3 levels; add one more join for each extra level. Without recursion, SQL cannot follow a hierarchy of unknown depth.


##### 24. Find the top 3 best-selling products every month

**ANS :**

```sql
-- PostgreSQL
WITH monthly AS (
  SELECT date_trunc('month', o.created_at) AS month,
         oi.product_id,
         SUM(oi.quantity) AS units_sold
  FROM orders o
  JOIN order_items oi ON oi.order_id = o.id
  GROUP BY 1, 2
)
SELECT * FROM (
  SELECT m.*, DENSE_RANK() OVER (PARTITION BY month ORDER BY units_sold DESC) AS rnk
  FROM monthly m
) t
WHERE rnk <= 3
ORDER BY month, rnk;
```
In MySQL 8, replace `date_trunc('month', o.created_at)` with `DATE_FORMAT(o.created_at, '%Y-%m-01')`. `PARTITION BY month` = start the ranking again for every month.

###### Simple MySQL answer (without WITH / CTE)

```sql
SELECT month, product_id, units_sold, rnk
FROM (
  SELECT m.*, DENSE_RANK() OVER (PARTITION BY month ORDER BY units_sold DESC) AS rnk
  FROM (
    SELECT DATE_FORMAT(o.created_at, '%Y-%m-01') AS month,
           oi.product_id,
           SUM(oi.quantity) AS units_sold
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.id
    GROUP BY month, oi.product_id
  ) m
) t
WHERE rnk <= 3
ORDER BY month, rnk;
```
The inner subquery gives units sold per product per month, the middle one ranks them, and the outer `WHERE` keeps the top 3.


##### 25. Find customers who ordered last month but not this month

**ANS :**

```sql
-- PostgreSQL
SELECT DISTINCT o.customer_id
FROM orders o
WHERE o.created_at >= date_trunc('month', CURRENT_DATE) - INTERVAL '1 month'
  AND o.created_at <  date_trunc('month', CURRENT_DATE)
  AND NOT EXISTS (
    SELECT 1 FROM orders o2
    WHERE o2.customer_id = o.customer_id
      AND o2.created_at >= date_trunc('month', CURRENT_DATE)
  );
```
In MySQL, use `DATE_FORMAT(CURDATE(), '%Y-%m-01')` for the start of this month and `DATE_FORMAT(CURDATE() - INTERVAL 1 MONTH, '%Y-%m-01')` for the start of last month.

##### 26. Extract the domain name from an email address

**ANS :**

```sql
-- PostgreSQL
SELECT email, SPLIT_PART(email, '@', 2) AS domain FROM customers;

-- MySQL
SELECT email, SUBSTRING_INDEX(email, '@', -1) AS domain FROM customers;
```
`SPLIT_PART(email, '@', 2)` = the part after `@`. `SUBSTRING_INDEX(email, '@', -1)` = everything after the last `@`.

---

## <span style="color:#2563eb">**CTE, recursive CTE and string functions**</span>

Practice tables:
```sql
employees(id, name, salary, dept_id, manager_id)
users(id, name, email, phone)
```

### CTE (Common Table Expression)

##### 27. Find employees who earn more than the company's average salary using a CTE

**ANS :**

```sql
WITH avg_sal AS (
  SELECT AVG(salary) AS avg_salary FROM employees
)
SELECT e.*
FROM employees e
CROSS JOIN avg_sal a
WHERE e.salary > a.avg_salary;
```
The CTE `avg_sal` gives one row with the company average. `CROSS JOIN` attaches that one value to every employee.

###### Simple MySQL answer (without WITH / CTE)

```sql
SELECT *
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees);
```
The subquery returns one value, the company average, and each salary is compared with it.


##### 28. Find employees who earn more than their department's average salary using a CTE

**ANS :**

```sql
WITH dept_avg AS (
  SELECT dept_id, AVG(salary) AS avg_salary
  FROM employees
  GROUP BY dept_id
)
SELECT e.*, d.avg_salary
FROM employees e
JOIN dept_avg d ON d.dept_id = e.dept_id
WHERE e.salary > d.avg_salary;
```
The CTE gives one average per department. The join matches each employee with their own department's average.

###### Simple MySQL answer (without WITH / CTE)

```sql
SELECT e.*, d.avg_salary
FROM employees e
JOIN (
  SELECT dept_id, AVG(salary) AS avg_salary
  FROM employees
  GROUP BY dept_id
) d ON d.dept_id = e.dept_id
WHERE e.salary > d.avg_salary;
```
The subquery in `FROM` gives one average per department; the join matches each employee with their own department's average.


##### 29. Find the top 3 highest-paid employees in each department using a CTE and a window function

**ANS :**

```sql
WITH ranked AS (
  SELECT e.*,
         DENSE_RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS rnk
  FROM employees e
  WHERE dept_id IS NOT NULL AND salary IS NOT NULL
)
SELECT * FROM ranked
WHERE rnk <= 3
ORDER BY dept_id, rnk;
```
`DENSE_RANK` keeps employees with the same salary together, so you may get more than 3 rows per department. Use `ROW_NUMBER` if you need exactly 3.

###### Simple MySQL answer (without WITH / CTE)

```sql
SELECT *
FROM (
  SELECT e.*,
         DENSE_RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS rnk
  FROM employees e
  WHERE dept_id IS NOT NULL AND salary IS NOT NULL
) ranked
WHERE rnk <= 3
ORDER BY dept_id, rnk;
```
Same ranking, written as a subquery in `FROM`. A window function can't be used in `WHERE` directly, so the outer query filters `rnk <= 3`.


### Recursive CTE

##### 30. Generate numbers from 1 to 100 using a recursive CTE

**ANS :**

```sql
WITH RECURSIVE nums AS (
  SELECT 1 AS n          -- start
  UNION ALL
  SELECT n + 1 FROM nums -- repeat
  WHERE n < 100          -- stop condition
)
SELECT n FROM nums;
```
Without the `WHERE n < 100` stop condition, the query would never end.

###### Simple MySQL answer (without WITH / CTE)

```sql
SELECT tens.d * 10 + ones.d + 1 AS n
FROM (SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
       UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) tens
CROSS JOIN (SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
       UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) ones
ORDER BY n;
```
Two lists of digits 0–9 joined together give 10 × 10 = 100 rows; `tens * 10 + ones + 1` turns them into 1 to 100.


##### 31. Find all employees who directly or indirectly report to manager ID 1

**ANS :**

```sql
WITH RECURSIVE reports AS (
  -- Direct reports of manager 1
  SELECT id, name, manager_id
  FROM employees
  WHERE manager_id = 1

  UNION ALL

  -- People who report to someone already found
  SELECT e.id, e.name, e.manager_id
  FROM employees e
  JOIN reports r ON e.manager_id = r.id
)
SELECT * FROM reports;
```
The first part finds direct reports. The second part keeps going down one level at a time to find indirect reports.

###### Simple MySQL answer (without WITH / CTE)

```sql
-- Level 1: direct reports of manager 1
SELECT e1.id, e1.name, e1.manager_id
FROM employees e1
WHERE e1.manager_id = 1

UNION ALL

-- Level 2: people who report to level 1
SELECT e2.id, e2.name, e2.manager_id
FROM employees e1
JOIN employees e2 ON e2.manager_id = e1.id
WHERE e1.manager_id = 1

UNION ALL

-- Level 3: people who report to level 2
SELECT e3.id, e3.name, e3.manager_id
FROM employees e1
JOIN employees e2 ON e2.manager_id = e1.id
JOIN employees e3 ON e3.manager_id = e2.id
WHERE e1.manager_id = 1;
```
Each block goes one level deeper with one more self join. This covers 3 levels; without recursion you need one block per level.


### SUBSTRING()

##### 32. Extract the first three characters of every user's name

**ANS :**

```sql
SELECT name, SUBSTRING(name, 1, 3) AS first_three FROM users;
```
`SUBSTRING(text, start, length)`. Positions start at 1, not 0.

##### 33. Extract the last four digits of every user's phone number

**ANS :**

```sql
SELECT phone, SUBSTRING(phone, CHAR_LENGTH(phone) - 3) AS last_four FROM users;
```
With no length given, `SUBSTRING` returns everything from the start position to the end. Works in PostgreSQL and MySQL.

##### 34. Extract the username from every user's email address (saurabh@gmail.com → saurabh)

**ANS :**

```sql
SELECT email, SUBSTRING(email, 1, POSITION('@' IN email) - 1) AS username FROM users;
```
`POSITION('@' IN email)` finds where `@` is. Take everything before it. Works in PostgreSQL and MySQL.

### REPLACE()

##### 35. Replace gmail.com with outlook.com in email addresses

**ANS :**

```sql
-- Only show the result
SELECT email, REPLACE(email, 'gmail.com', 'outlook.com') AS new_email FROM users;

-- Change the data in the table
UPDATE users
SET email = REPLACE(email, 'gmail.com', 'outlook.com')
WHERE email LIKE '%@gmail.com';
```
`REPLACE(text, find, replace_with)` replaces every match. The `WHERE` makes sure only Gmail rows are updated.

##### 36. Remove all hyphens from phone numbers (987-654-3210 → 9876543210)

**ANS :**

```sql
SELECT phone, REPLACE(phone, '-', '') AS clean_phone FROM users;
```
Replacing with an empty string `''` removes the character.

##### 37. Replace all spaces in usernames with underscores (Saurabh Gaikwad → Saurabh_Gaikwad)

**ANS :**

```sql
SELECT name, REPLACE(name, ' ', '_') AS username FROM users;
```

### CHAR_LENGTH()

##### 38. Find users whose names contain more than 10 characters

**ANS :**

```sql
SELECT * FROM users WHERE CHAR_LENGTH(name) > 10;
```
`CHAR_LENGTH` counts characters. In MySQL, `LENGTH` counts bytes, so it gives a bigger number for characters like `é` or Hindi text.

##### 39. Find users whose phone numbers do not contain exactly 10 characters

**ANS :**

```sql
SELECT * FROM users WHERE CHAR_LENGTH(phone) <> 10;
```
Rows where `phone` is NULL are not returned. Add `OR phone IS NULL` if you want them too.

##### 40. Find the user or users having the longest name

**ANS :**

```sql
SELECT * FROM users
WHERE CHAR_LENGTH(name) = (SELECT MAX(CHAR_LENGTH(name)) FROM users);
```
Comparing with the maximum returns every user who ties for the longest name. `ORDER BY ... LIMIT 1` would return only one.

---

## <span style="color:#2563eb">**MySQL — triggers, procedures and junction tables**</span>

##### 41. Write a trigger in MySQL

**ANS :**

```sql
CREATE TABLE order_audit (
  order_id INT NOT NULL, old_status VARCHAR(50),
  new_status VARCHAR(50), changed_at DATETIME NOT NULL
);

CREATE TRIGGER orders_audit AFTER UPDATE ON orders
FOR EACH ROW
INSERT INTO order_audit(order_id, old_status, new_status, changed_at)
VALUES (OLD.id, OLD.status, NEW.status, NOW());
```
`OLD` = the row before the change. `NEW` = the row after.

##### 42. Write a stored procedure in MySQL

**ANS :**

```sql
DELIMITER //
CREATE PROCEDURE get_orders(IN p_customer INT)
BEGIN
  SELECT * FROM orders WHERE customer_id = p_customer;
END //
DELIMITER ;

CALL get_orders(5);
```
`DELIMITER //` is needed so MySQL doesn't stop at the `;` inside the procedure.

##### 43. Create a many-to-many table in MySQL

**ANS :**

```sql
CREATE TABLE student_courses (
  student_id INT NOT NULL,
  course_id  INT NOT NULL,
  PRIMARY KEY (student_id, course_id),
  INDEX (course_id),
  FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
  FOREIGN KEY (course_id)  REFERENCES courses(id)  ON DELETE CASCADE
);
```
The primary key stops duplicate pairs. The extra index on `course_id` makes searching by course fast.


## Additional often-asked coding questions

##### 59. Find the difference between current and previous order amounts.

**ANS :**

```sql
SELECT id, amount, amount - LAG(amount) OVER (PARTITION BY customer_id ORDER BY created_at, id) AS difference FROM orders;
```



##### 60. Find customers who placed orders on consecutive days.

**ANS :**

```sql
WITH days AS (SELECT DISTINCT customer_id, CAST(created_at AS DATE) AS day FROM orders),
prev AS (SELECT *, LAG(day) OVER (PARTITION BY customer_id ORDER BY day) AS prev_day FROM days)
-- PostgreSQL
SELECT DISTINCT customer_id FROM prev WHERE day - prev_day = 1;
```

MySQL: replace the final condition with DATEDIFF(day, prev_day) = 1.

###### Simple MySQL answer (without WITH / CTE)

```sql
SELECT DISTINCT a.customer_id
FROM orders a
JOIN orders b
  ON b.customer_id = a.customer_id
 AND DATE(b.created_at) = DATE(a.created_at) + INTERVAL 1 DAY;
```
The table is joined with itself: a match means the same customer also ordered on the next day.


##### 61. Calculate a 7-day moving average of daily sales.

**ANS :**

```sql
-- PostgreSQL; include zero-sales days
WITH days AS (
  SELECT generate_series(MIN(created_at)::date, MAX(created_at)::date, INTERVAL '1 day')::date AS day FROM orders
), daily AS (
  SELECT CAST(created_at AS DATE) AS day, SUM(amount) AS sales FROM orders GROUP BY 1
)
SELECT d.day, AVG(COALESCE(s.sales, 0)) OVER (ORDER BY d.day ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS avg_sales
FROM days d LEFT JOIN daily s ON s.day = d.day;
```

MySQL: replace days CTE with a recursive calendar: WITH RECURSIVE days AS (SELECT MIN(DATE(created_at)) AS day FROM orders UNION ALL SELECT day + INTERVAL 1 DAY FROM days WHERE day < (SELECT MAX(DATE(created_at)) FROM orders)). Keep daily and final SELECT. Initial days use available history; MySQL recursion limit may need adjustment.

###### Simple MySQL answer (without WITH / CTE)

```sql
SELECT day, sales,
       SUM(sales) OVER (ORDER BY day
                        RANGE BETWEEN INTERVAL 6 DAY PRECEDING AND CURRENT ROW) / 7 AS avg_sales
FROM (
  SELECT DATE(created_at) AS day, SUM(amount) AS sales
  FROM orders
  GROUP BY day
) daily
ORDER BY day;
```
`RANGE ... INTERVAL 6 DAY PRECEDING` adds up the sales of the last 7 calendar days, and dividing by 7 counts days with no orders as 0. Only days that have orders are listed, and the first 6 days are also divided by 7.


##### 62. Find the median salary of employees.

**ANS :**

```sql
-- PostgreSQL
SELECT percentile_cont(0.5) WITHIN GROUP (ORDER BY salary) AS median FROM employees;

-- MySQL 8
WITH ranked AS (
  SELECT salary, ROW_NUMBER() OVER (ORDER BY salary) AS rn, COUNT(*) OVER () AS n
  FROM employees WHERE salary IS NOT NULL
)
SELECT AVG(salary) AS median FROM ranked WHERE rn IN (FLOOR((n+1)/2), FLOOR((n+2)/2));
```

###### Simple MySQL answer (without WITH / CTE)

```sql
SELECT AVG(salary) AS median
FROM (
  SELECT salary,
         ROW_NUMBER() OVER (ORDER BY salary) AS rn,
         COUNT(*) OVER () AS n
  FROM employees
  WHERE salary IS NOT NULL
) ranked
WHERE rn IN (FLOOR((n + 1) / 2), FLOOR((n + 2) / 2));
```
Same logic as the CTE version, written as a subquery in `FROM`. With an odd count both positions are the same middle row; with an even count `AVG` takes the two middle rows.




##### 63. Find employees having odd or even IDs.

**ANS :**

```sql
SELECT * FROM employees WHERE MOD(id, 2) = 1;
SELECT * FROM employees WHERE MOD(id, 2) = 0;
```

Assume positive IDs.

##### 64. Combine results from two tables with and without duplicates.

**ANS :**

```sql
SELECT name FROM employees UNION SELECT name FROM customers;
SELECT name FROM employees UNION ALL SELECT name FROM customers;
```



##### 65. Find common records between two tables.

**ANS :**

```sql
SELECT name FROM employees INTERSECT SELECT name FROM customers;

-- Alternative (including older MySQL 8 versions)
SELECT DISTINCT e.name FROM employees e JOIN customers c ON c.name = e.name;
```

INTERSECT is supported in MySQL 8.0.31+. Assume non-NULL names for the JOIN alternative.

##### 66. Convert multiple rows into a comma-separated string.

**ANS :**

```sql
-- PostgreSQL
SELECT dept_id, STRING_AGG(name, ', ' ORDER BY name) FROM employees GROUP BY dept_id;
-- MySQL
SELECT dept_id, GROUP_CONCAT(name ORDER BY name SEPARATOR ', ') FROM employees GROUP BY dept_id;
```



##### 67. Create a view showing employee and department details.

**ANS :**

```sql
CREATE VIEW employee_details AS
SELECT e.id, e.name, d.name AS department FROM employees e LEFT JOIN departments d ON d.id = e.dept_id;
SELECT * FROM employee_details;
```



##### 68. Extract and filter values from a JSON column.

**ANS :**

```sql
-- Assume products has a JSON column metadata
-- PostgreSQL
SELECT id, metadata->>'color' AS color FROM products WHERE metadata->>'color' = 'red';
-- MySQL
SELECT id, metadata->>'$.color' AS color FROM products WHERE metadata->>'$.color' = 'red';
```



##### 69. Implement pagination without OFFSET.

**ANS :**

```sql
SELECT * FROM employees WHERE id > 20 ORDER BY id LIMIT 10;
```

Use the last ID from the previous page, not the page number.

##### 70. Lock a database row before updating it.

**ANS :**

```sql
START TRANSACTION;
SELECT * FROM products WHERE id = 1 FOR UPDATE;
UPDATE products SET stock = stock + 5 WHERE id = 1;
COMMIT;
```

Use one connection and roll back on failure.

##### 71. Find daily, weekly and yearly sales.

**ANS :**

```sql
-- PostgreSQL
SELECT date_trunc('day', created_at) AS period, SUM(amount) FROM orders GROUP BY 1;
SELECT date_trunc('week', created_at) AS period, SUM(amount) FROM orders GROUP BY 1;
SELECT date_trunc('year', created_at) AS period, SUM(amount) FROM orders GROUP BY 1;
-- MySQL
SELECT DATE(created_at), SUM(amount) FROM orders GROUP BY 1;
SELECT YEARWEEK(created_at, 3), SUM(amount) FROM orders GROUP BY 1;
SELECT YEAR(created_at), SUM(amount) FROM orders GROUP BY 1;
```



##### 72. Find the number of days between two orders.

**ANS :**

```sql
-- PostgreSQL
SELECT id, CAST(created_at AS DATE) - LAG(CAST(created_at AS DATE)) OVER (PARTITION BY customer_id ORDER BY created_at, id) AS days_between FROM orders;
-- MySQL
SELECT id, DATEDIFF(created_at, LAG(created_at) OVER (PARTITION BY customer_id ORDER BY created_at, id)) AS days_between FROM orders;
```



##### 73. Find customers whose latest order is cancelled.

**ANS :**

```sql
SELECT customer_id FROM (
  SELECT customer_id, status, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY created_at DESC, id DESC) AS rn FROM orders
) t WHERE rn = 1 AND status = 'cancelled';
```

Assume created_at is NOT NULL.

---

# ⚪ RARE


## Additional coding practice

##### 74. Create a stored function to calculate annual salary.

**ANS :**

```sql
-- MySQL
CREATE FUNCTION annual_salary(monthly DECIMAL(12,2)) RETURNS DECIMAL(14,2)
DETERMINISTIC NO SQL RETURN monthly * 12;
-- PostgreSQL
CREATE FUNCTION annual_salary(monthly NUMERIC) RETURNS NUMERIC
LANGUAGE SQL IMMUTABLE AS $$ SELECT monthly * 12 $$;
SELECT annual_salary(50000); -- 600000
```



##### 75. Create a temporary table and use it in another query.

**ANS :**

```sql
CREATE TEMPORARY TABLE high_paid AS SELECT * FROM employees WHERE salary > 50000;
SELECT * FROM high_paid;
DROP TABLE high_paid;
```

Run on the same database connection.

##### 76. Generate a Fibonacci sequence using a recursive CTE.

**ANS :**

```sql
WITH RECURSIVE fib AS (
  SELECT 1 AS n, 0 AS a, 1 AS b
  UNION ALL
  SELECT n + 1, b, a + b FROM fib WHERE n < 10
) SELECT a FROM fib ORDER BY n;
```

Output: 0, 1, 1, 2, 3, 5, 8, 13, 21, 34.

###### Simple MySQL answer (without WITH / CTE)

```sql
SELECT d AS n,
       ROUND((POW((1 + SQRT(5)) / 2, d) - POW((1 - SQRT(5)) / 2, d)) / SQRT(5)) AS fib
FROM (SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
       UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) nums
ORDER BY n;
```
Output: 0, 1, 1, 2, 3, 5, 8, 13, 21, 34. It uses the Fibonacci formula (Binet's formula) on the numbers 0–9, so no recursion is needed. It is exact only for small n (up to about 70).


##### 77. Create a materialized view in PostgreSQL.

**ANS :**

```sql
CREATE MATERIALIZED VIEW customer_totals AS
SELECT customer_id, SUM(amount) AS total FROM orders GROUP BY customer_id;
SELECT * FROM customer_totals;
REFRESH MATERIALIZED VIEW customer_totals;
```

MySQL has no native materialized view.

##### 78. Create a savepoint and partially roll back a transaction.

**ANS :**

```sql
START TRANSACTION;
UPDATE products SET stock = stock + 5 WHERE id = 1;
SAVEPOINT step1;
UPDATE products SET stock = stock + 10 WHERE id = 2;
ROLLBACK TO SAVEPOINT step1;
COMMIT;
```

Only the first update is committed.
