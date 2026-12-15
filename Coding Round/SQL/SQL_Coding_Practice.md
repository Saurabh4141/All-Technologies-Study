# Database Interview Plan — Backend Developer (5 years, Node.js + PostgreSQL/MySQL)


| Level | Meaning | Time to give |
|---|---|---|
| 🔴 **Must know** | High-priority fundamentals for the target role. | ~60% |
| 🟡 **Often asked** | Asked in many interviews, or asked because it is on your CV. | ~30% |

Coding questions only. First finish all "Must know". Then "Often asked".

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
For the Nth highest salary, change `2` to N.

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
SELECT * FROM customers WHERE id NOT IN (SELECT customer_id FROM orders);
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
SELECT email, COUNT(*) FROM customers GROUP BY email HAVING COUNT(*) > 1;

-- PostgreSQL
DELETE FROM customers a USING customers b
WHERE a.email = b.email AND a.id > b.id;

-- MySQL

-- WAY 1
DELETE a FROM customers a
JOIN customers b ON a.email = b.email AND a.id > b.id;

-- WAY 2
Delete FROM customers where Id NOT in 
(
	select Id from 
	(
		SELECT MIN(ID) as Id, email, count(*) as cnt FROM customers group by email 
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
  await client.query('UPDATE products SET stock = stock - 1 WHERE id = $1 AND stock > 0', [id]);
  // Check rowCount before performing dependent operations.
  await client.query('COMMIT');
} catch (err) {
  await client.query('ROLLBACK');
  throw err;
} finally {
  client.release();
}
```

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
`LAG` = the value from the previous row.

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
             / SUM(SUM(oi.quantity * oi.unit_price)) OVER (), 2) AS pct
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
