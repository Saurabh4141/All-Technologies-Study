# Database Interview Plan — Backend Developer (5 years, Node.js + PostgreSQL/MySQL)

My private notes. Git ignores this file.

Review note: Priorities are recommendations, not verified interview-frequency statistics. Project stories are examples; verify every claim against actual implementation. SQL examples assume modern PostgreSQL and MySQL 8+ unless noted; they have not been execution-tested.

This file is sorted by **recommended study priority (not measured interview frequency)**:

| Level | Meaning | Time to give |
|---|---|---|
| 🔴 **Must know** | High-priority fundamentals for the target role. | ~60% |
| 🟡 **Often asked** | Asked in many interviews, or asked because it is on your CV. | ~30% |
| ⚪ **Rare** | Extra. Read only if you have time left. | ~10% |

First finish all "Must know". Then "Often asked". Then "Rare".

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

**Q. Find the second-highest salary. (Write it in 2 ways.)** — the most asked SQL question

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

**Q. What is the difference between RANK, DENSE_RANK and ROW_NUMBER?**

**ANS :**

If two employees have the same highest salary:

- `ROW_NUMBER()` → 1, 2, 3 (works like a serial number; gives a unique number to every employee).
- `RANK()` → 1, 1, 3 (employees with the same salary get the same rank, but skips the next number).
- `DENSE_RANK()` → 1, 1, 2 (employees with the same salary get the same rank, but does not skip any number).

## All Three Functions with the Same Data

| Salary | ROW_NUMBER() | RANK() | DENSE_RANK() |
|---:|---:|---:|---:|
| 90000 | 1 | 1 | 1 |
| 80000 | 2 | 2 | 2 |
| 80000 | 3 | 2 | 2 |
| 70000 | 4 | 4 | 3 |
| 60000 | 5 | 5 | 4 |

## When to Use Them?

- `ROW_NUMBER()` → When you need a unique serial number for every row.
- `RANK()` → When you need ranking like sports competitions.
- `DENSE_RANK()` → When you need the Nth-highest salary or ranking without skipping numbers.

**Q. Find the top 3 salaries in each department.**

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

**Q. Show all employees with their department name. Include employees who have no department.**

**ANS :**

```sql
SELECT e.name, d.name AS dept
FROM employees e LEFT JOIN departments d ON d.id = e.dept_id;
```

**Q. Find customers who never placed an order. (Know 3 ways.)**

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

**Q. Why is `NOT IN` risky?**

**ANS :** For this uncorrelated customer-ID query, if the subquery returns a NULL, `NOT IN` returns **no rows at all**. Because `id <> NULL` is "unknown", not true. `NOT EXISTS` does not have this problem, so use it.

**Q. Find employees who earn more than their manager.**

**ANS :**

```sql
SELECT e.name FROM employees e
JOIN employees m ON m.id = e.manager_id
WHERE e.salary > m.salary;
```
This is a **self join**: the same table joined with itself.

**Q. Show employee count and average salary per department. Only departments with more than 5 people.**

**ANS :**

```sql
SELECT dept_id, COUNT(*) AS cnt, ROUND(AVG(salary), 2) AS avg_sal
FROM employees GROUP BY dept_id HAVING COUNT(*) > 5;
```

**Q. Find duplicate emails. Then delete the duplicates, keeping the row with the lowest id.**

**ANS :**

```sql
SELECT email, COUNT(*) FROM customers GROUP BY email HAVING COUNT(*) > 1;

-- PostgreSQL
DELETE FROM customers a USING customers b
WHERE a.email = b.email AND a.id > b.id;

-- MySQL
DELETE a FROM customers a
JOIN customers b ON a.email = b.email AND a.id > b.id;
```

**Q. Find employees who earn more than their department's average.**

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

**Q. Find employees earning more than the company's average salary.**

**ANS :**

```sql
SELECT * FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees);
```
The subquery runs once and gives one number: the average salary of the whole company. `AVG` ignores NULL salaries.

**Q. Find the highest-paid employee in each department.**

**ANS :**

```sql
SELECT * FROM (
  SELECT e.*, DENSE_RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS rnk
  FROM employees e
  WHERE dept_id IS NOT NULL AND salary IS NOT NULL
) t WHERE rnk = 1;
```
`DENSE_RANK` returns every employee who ties for the top salary. Use `ROW_NUMBER` if you need exactly one employee per department.

**Q. Find employees having the same salary.**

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

**Q. Find employees who joined in the last 30 days.**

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

**Q. Find customers who placed more than 3 orders in the last month.**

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

**Q. Only 1 item is left in stock. Two users click "Buy" at the same time. How do you stop selling it twice?**

**ANS :**

```sql
-- PostgreSQL
UPDATE products SET stock = stock - 1
WHERE id = $1 AND stock > 0
RETURNING stock;            -- 0 rows back = sold out

-- MySQL (no RETURNING)
UPDATE products SET stock = stock - 1
WHERE id = ? AND stock > 0;
-- then check "affected rows" in your code: 0 = sold out
```
This is one single statement, so the database does the check and the update together. The second user gets 0 rows.
Other way: `BEGIN; SELECT stock FROM products WHERE id = $1 FOR UPDATE; ... COMMIT;` (`FOR UPDATE` locks the row, so the second user waits.)

---

## <span style="color:#2563eb">**Questions from YOUR CV (prepare for likely follow-ups)**</span>

> Numbers inside **[square brackets]** are only examples. Change them to your real numbers before the interview. Interviewers ask "how did you measure this?", so you must know where each number came from.

**Q. You tuned slow queries. Tell me about one.**

**ANS :**

Example of a good answer (Remote Workforce Suite):
> - **Problem:** In Remote Workforce Suite, the admin dashboard showed employee activity logs. The activity table grew to **[about 5 million]** rows, and the page started taking **[4–5 seconds]**.
> - **How I found it:** I turned on the MySQL slow query log and found the activity query. Then I ran `EXPLAIN` on it.
> - **What I saw:** `type: ALL`, so it was a full table scan. It also showed `Using filesort` because of `ORDER BY created_at`. In Laravel, the page also had an N+1 problem: one extra query for each employee's name.
> - **Fix:** I added a composite index on `(employee_id, created_at)`. Now the filter and the sort both use the index. I fixed the N+1 with `with('employee')` eager loading. I changed OFFSET pagination to keyset pagination ("give me rows older than the last one I saw").
> - **Result:** The page went from **[4–5 seconds]** to **[under 200 ms]**. I checked `EXPLAIN` again. It showed the index being used (`type: ref`) and no filesort.

Follow-up questions they may ask:
- **Why `employee_id` first in the index?** We filter on `employee_id` with `=`, and sort by `created_at`. Columns used with `=` go first. The column used for range or sort goes last.
- **Did inserts become slower?** A little, because every insert also updates the index. But this table is read much more than it is written, so it was worth it.
- **How did you verify?** I compared `EXPLAIN` before and after, and checked the response times in logs.

**Q. Your CV says Redis caching reduced data-retrieval time by ~20% and latency by ~30%. How did you do it?**

**ANS :**

Example of a good answer (Remote Workforce Suite):
> - **Problem:** Many dashboard APIs read the same data again and again: employee list, company settings, device details. This data changes rarely, but MySQL was queried on every request.
> - **What I did:** I used the **cache-aside** pattern. The API first checks Redis. If the data is there, it returns it. If not, it reads from MySQL, saves the result in Redis with a TTL (expiry time) of **[5–10 minutes]**, and then returns it.
> - **Keeping data fresh:** When an admin updates an employee or a setting, the code deletes that Redis key. So the next request gets fresh data from MySQL.
> - **What I did NOT cache:** Live monitoring data. It changes every few seconds, so caching it would show old data.
> - **How I measured:** I compared API response times in the logs for **[one week before and one week after]**. Data-retrieval time went down about 20%, and average latency about 30%.

Follow-up questions they may ask:
- **What if the cache shows old data?** Delete the key on every update, and keep a short TTL as a safety net.
- **What if many requests come when a key expires?** This is called **cache stampede**. Fix: only one request rebuilds the cache (using a lock), or add a small random time to each TTL so keys don't all expire together.

**Q. You worked with both MySQL and PostgreSQL. What is the difference?**

**ANS :**

Example of a good answer:
> "I used MySQL with Laravel from 2021 to 2023, and PostgreSQL with Node.js after that. The main differences I saw:"

| | MySQL (InnoDB) | PostgreSQL |
|---|---|---|
| Default isolation level | Repeatable Read | Read Committed |
| How rows are stored | Rows are stored in primary key order | Rows are stored in a heap (no fixed order); all indexes are separate |
| Old row versions | Kept in an undo log | Kept in the table itself, so VACUUM must clean them |
| Extra features | — | JSONB, `RETURNING`, partial indexes, extensions like **pgvector** |
| Auto IDs | AUTO_INCREMENT | SEQUENCE / IDENTITY |

> "I moved to PostgreSQL mainly because of pgvector. I could keep embeddings next to my normal tables for my AI features."

**Q. Your title was "SQL Developer" in 2022. What did you do in that role?**

**ANS :**

Example of a good answer (**change it to what you really did**):
> "My main work was the database side of our products. I wrote complex report queries with joins, GROUP BY and subqueries. I created views and stored procedures for reports that were used again and again. I designed tables for new modules, and added indexes when queries became slow. I also wrote data-migration scripts when we changed table structures."

Be ready for follow-ups on **views, stored procedures and triggers** (see "Often asked" section below).

**Q. Your CV says you designed normalized database schemas. Give an example.**

**ANS :**

Example of a good answer (RBAC — role-based access control — in your enterprise products / Gatehouse):
```
users(id, email, ...)
roles(id, name)                        -- admin, manager, employee
permissions(id, code)                  -- e.g. 'invoice.read'
user_roles(user_id, role_id)           -- PRIMARY KEY (user_id, role_id)
role_permissions(role_id, permission_id)
```
> "One user can have many roles, and one role can have many permissions. So I used two junction tables. No data is repeated, so it is in 3NF. To check a permission, I join `user_roles` → `role_permissions` → `permissions` where `code = ?`. This check runs on every request, so I cached each user's permissions in Redis and deleted the cache when their roles changed."

**Q. In Autolink, how did you use pgvector?**

**ANS :**

Example of a good answer:
> "Autolink writes LinkedIn posts. It must not repeat the same idea again. So for every post, I create an **embedding** (a list of numbers that shows the meaning of the text) using OpenAI, and save it in a `vector(1536)` column in PostgreSQL.
> When a new draft is written, I search for the closest old posts:
> `SELECT id FROM posts ORDER BY embedding <=> $1 LIMIT 5;`
> `<=>` is cosine distance. If an old post is too close in meaning, the evaluator marks the draft as repeated.
> I added an **HNSW index** so this search stays fast as the number of posts grows."

Follow-up: **Why not a normal index?** A normal B-tree index sorts one value. A vector has 1536 numbers and can't be sorted like that. So we need a special "approximate nearest neighbour" index like HNSW. It is very fast, but it may sometimes miss the exact closest result.

**Q. You used Prisma in Autolink. Did you face any problems?**

**ANS :**

Example of a good answer:
> - "Prisma doesn't support the pgvector column type directly. I marked it as `Unsupported("vector(1536)")` in the schema and wrote vector searches with `$queryRaw`."
> - "I watched out for N+1 queries. I used `include` or `select` to load related data without a query per row, not inside a loop."
> - "`$queryRaw` with a template string is safe because values are sent as parameters. I never used `$queryRawUnsafe` with user input, because that can cause SQL injection."

**Q. In Gatehouse, how did you store login sessions and do "sign out everywhere"?**

**ANS :**

Example of a good answer:
> "I had a `sessions` table: `(id, user_id, created_at, expires_at, revoked_at)` with an index on `user_id`. 'Sign out everywhere' sets `revoked_at` on all sessions of that user, and every app checks this. Refresh tokens are stored as a **hash**, never as plain text. So even if the database leaks, the tokens can't be used.
> Audit logs (logins, access decisions, MFA events) go in an `audit_logs` table with an index on `(user_id, created_at)`. This table keeps growing, so the plan is to partition it by month and archive old months."

**Q. In Talksy, how did you store chat history and long-term memory?**

**ANS :**

Example of a good answer:
> - "`messages(id, conversation_id, role, content, created_at)` with an index on `(conversation_id, created_at)`. That makes loading the latest messages of one chat fast."
> - "After 50 messages, older history is compressed into a summary saved in a `summaries` table. So we don't send the full history to the AI every time. This keeps replies fast and the API cost low."
> - "Long-term memory facts (likes, preferences) are saved in a separate table per user. Before saving a new fact, I check if the same fact already exists, so there are no duplicates."

**Q. In AutoBlogger, every platform has its own daily posting limit. How did you check the limit?**

**ANS :**

Example of a good answer (one simple way — **match it to how you really built it**):
> "Every published post is saved with its `platform` and `published_at`. Before posting, I count today's posts for that platform:
> `SELECT COUNT(*) FROM posts WHERE platform = ? AND published_at >= CURDATE();`
> There's an index on `(platform, published_at)` so this count is fast. If the count has reached that platform's limit, the post waits for the next day."

---

## <span style="color:#2563eb">**Basics**</span>

**Q. In what order does SQL run a query?**

**ANS :** FROM/JOIN → WHERE → GROUP BY → HAVING → SELECT → DISTINCT → ORDER BY → LIMIT. That's why you can't use a SELECT alias inside WHERE: WHERE runs before SELECT.

**Q. What is the difference between WHERE and HAVING?**

**ANS :** WHERE filters rows **before** grouping. HAVING filters groups **after** grouping. Example: `HAVING COUNT(*) > 5`.

**Q. What is the difference between DELETE, TRUNCATE and DROP?**

**ANS :**

- `DELETE`: removes rows. You can use WHERE. Slow on big tables. Triggers run.
- `TRUNCATE`: removes all rows very fast. No WHERE.
- `DROP`: removes the whole table, structure and all.

**Q. What is the difference between UNION and UNION ALL?**

**ANS :** `UNION` removes duplicate rows, so it is slower. `UNION ALL` keeps all rows and is faster. Use `UNION ALL` when duplicates can't happen or are fine.

**Q. Explain the types of joins.** (example: employees and departments)

**ANS :**

- **INNER JOIN:** only rows that match in both tables → employees who have a department.
- **LEFT JOIN:** all rows from the left table, plus matches from the right (NULL if no match) → all employees.
- **RIGHT JOIN:** all rows from the right table → all departments, even empty ones.
- **FULL OUTER JOIN:** all rows from both sides. MySQL doesn't have it, so use LEFT JOIN UNION ALL with unmatched rows from the right side only, to preserve duplicates.
- **SELF JOIN:** a table joined with itself → employee and their manager.
- **CROSS JOIN:** every row matched with every row → sizes × colours.

**Q. What is the difference between primary key, unique key and foreign key?**

**ANS :**

- **Primary key:** unique and never NULL. Only one per table.
- **Unique key:** values must be unique, but NULL is allowed.
- **Foreign key:** points to a row in another table. `ON DELETE CASCADE` deletes child rows too. `SET NULL` sets them to NULL. `RESTRICT` blocks the delete.

**Q. How does SQL handle NULL?**

**ANS :**

- `NULL = NULL` is not true, it is "unknown". So always use `IS NULL` / `IS NOT NULL`.
- `COUNT(*)` counts all rows. `COUNT(col)` skips NULLs.
- `NULL + 1` is NULL. Use `COALESCE(col, 0)` to give a default value.

---

## <span style="color:#2563eb">**MySQL vs PostgreSQL**</span>

*Comparison assumes modern MySQL 8.x with InnoDB and modern PostgreSQL.*

**Q. What are the main differences between MySQL and PostgreSQL?**

**ANS :** Both are open-source relational databases that support SQL, ACID transactions, indexes, joins, CTEs and window functions.

| Feature | MySQL (InnoDB) | PostgreSQL |
|---|---|---|
| Database type | Relational | Object-relational |
| Default isolation | Repeatable Read | Read Committed |
| Row storage | Clustered primary key index | Heap storage |
| MVCC | Old versions in undo logs | Old versions in table |
| Cleanup | Automatic purge | VACUUM / autovacuum |
| Auto-generated IDs | AUTO_INCREMENT | IDENTITY / sequences |
| JSON | Native JSON | JSON and JSONB |
| Full outer join | Not supported directly | Supported |
| Partial indexes | Not supported directly | Supported |
| Materialized views | Not built in | Built in |
| Extensions | Plugins and components | Extensions such as pgvector |
| Transactional DDL | Most DDL causes implicit commit | Most DDL can be rolled back |

**Q. What are the common SQL syntax differences?**

**ANS :** Most basic SQL queries are the same. These are common differences:

| Operation | MySQL | PostgreSQL |
|---|---|---|
| Auto ID | `INT AUTO_INCREMENT PRIMARY KEY` | `INT GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY` |
| Quote identifiers | Backticks | Double quotes |
| Case-insensitive search | `LIKE` with case-insensitive collation | `ILIKE` |
| Current date and time | `NOW()` | `NOW()` |
| Add one day | `DATE_ADD(NOW(), INTERVAL 1 DAY)` | `NOW() + INTERVAL '1 day'` |
| Pagination | `LIMIT 10 OFFSET 20` | `LIMIT 10 OFFSET 20` |
| Get inserted ID | `LAST_INSERT_ID()` (same connection) | `INSERT ... RETURNING id` |
| Upsert | `ON DUPLICATE KEY UPDATE` | `ON CONFLICT ... DO UPDATE` |
| NULL-safe equality | `<=>` | `IS NOT DISTINCT FROM` |

**Q. What are the data type differences?**

**ANS :**

| Type | MySQL | PostgreSQL |
|---|---|---|
| Boolean | BOOLEAN is an alias for TINYINT(1) | Native BOOLEAN |
| Integer | Signed and unsigned types | Signed integer types |
| Decimal | DECIMAL / NUMERIC | DECIMAL / NUMERIC |
| Text | VARCHAR, TEXT and other TEXT sizes | VARCHAR, TEXT |
| Date and time | DATETIME, TIMESTAMP | TIMESTAMP, TIMESTAMPTZ |
| JSON | JSON | JSON, JSONB |
| UUID | Usually CHAR(36) or BINARY(16) | Native UUID |
| Arrays | Usually JSON or a separate table | Native array types |
| Binary data | BLOB | BYTEA |

**Q. How are indexes different in MySQL and PostgreSQL?**

**ANS :**

- **MySQL:** InnoDB stores table rows in the clustered primary key index. Secondary indexes store the primary key value. It supports B-tree, FULLTEXT, SPATIAL, prefix and functional indexes.
- **PostgreSQL:** Table rows are stored separately from indexes. Indexes point to row locations. It supports B-tree, Hash, GIN, GiST, SP-GiST, BRIN, partial and expression indexes.
- Both support composite and unique indexes. PostgreSQL also supports INCLUDE columns for covering indexes; index-only scans may still need heap visibility checks.

**Q. How does MVCC differ between MySQL and PostgreSQL?**

**ANS :** Both use MVCC to let transactions read consistent versions of data without normally blocking writers.

- **MySQL:** Keeps older row versions in undo logs. A background purge process removes versions that are no longer needed.
- **PostgreSQL:** Creates new row versions in the table itself. VACUUM makes space from obsolete versions reusable.

**Q. How do isolation levels and locking differ?**

**ANS :** MySQL defaults to Repeatable Read, while PostgreSQL defaults to Read Committed. Both support row locks, table locks and `SELECT ... FOR UPDATE`.

- InnoDB can use gap and next-key locks for range locking reads under Repeatable Read to prevent inserts into locked ranges.
- PostgreSQL uses snapshot-based isolation and Serializable Snapshot Isolation at Serializable level. It may abort a transaction to prevent serialization anomalies, so the application must retry.
- PostgreSQL treats Read Uncommitted as Read Committed.

**Q. What is the difference between MySQL JSON and PostgreSQL JSONB?**

**ANS :** MySQL JSON stores validated JSON in an optimized binary format. PostgreSQL JSON preserves the original text, while JSONB stores a parsed binary representation that supports efficient querying and GIN indexing. MySQL can index extracted JSON values using generated columns or functional indexes, and supports multi-valued indexes for suitable JSON arrays.

**Q. How does case sensitivity differ?**

**ANS :** MySQL string comparisons depend on the column collation; many default collations are case-insensitive. PostgreSQL LIKE is normally case-sensitive and ILIKE supports case-insensitive matching. PostgreSQL folds unquoted identifiers to lowercase. MySQL table-name case sensitivity depends on the operating system and configuration.

**Q. How do stored procedures and functions differ?**

**ANS :** Both support stored procedures, functions and triggers. MySQL uses its stored-program SQL syntax. PostgreSQL supports SQL, PL/pgSQL and other installed procedural languages. Both use CALL for procedures and SELECT for functions that can be called in SQL. Transaction control inside routines has engine-specific restrictions.

**Q. How do you perform an upsert in MySQL and PostgreSQL?**

**ANS :** An upsert inserts a row if it does not exist, or updates it if a unique-key conflict occurs. Assume email has a UNIQUE constraint.

MySQL:

```sql
INSERT INTO users (email, name) VALUES ('a@example.com', 'Amit') AS new_row
ON DUPLICATE KEY UPDATE name = new_row.name;
```

PostgreSQL:

```sql
INSERT INTO users (email, name) VALUES ('a@example.com', 'Amit')
ON CONFLICT (email) DO UPDATE SET name = EXCLUDED.name;
```

MySQL reacts to a duplicate primary or unique key. PostgreSQL allows you to specify the conflict target for DO UPDATE.

**Q. When should you choose MySQL or PostgreSQL?**

**ANS :** Both are good for production applications. Choose based on application requirements, existing infrastructure and team experience.

- **MySQL:** A good choice for existing MySQL applications, standard transactional workloads and teams familiar with its ecosystem.
- **PostgreSQL:** A good choice when you need advanced SQL, complex data types, partial indexes, JSONB queries or extensions like pgvector for AI applications.

Neither database is always faster. Performance depends on the workload, schema, indexes, configuration and hardware.

---

## <span style="color:#2563eb">**Indexes**</span>

**Q. What is an index and how does it work?**

**ANS :**

An index is like the index at the back of a book. The database can jump straight to the rows it needs instead of reading the whole table. Most indexes are a **B-tree**, a sorted tree, so a search takes about log(n) steps.

**Q. If indexes make reads fast, why not index every column?**

**ANS :** Indexes require maintenance when rows are inserted, deleted or updated. Not every UPDATE changes every index; PostgreSQL can sometimes use HOT updates to avoid new index entries. So too many indexes make writes slow and use more disk space. Only index columns used in WHERE, JOIN and ORDER BY.

**Q. What is a composite index? Does the column order matter?**

**ANS :**

A composite index is a **single index created on two or more columns**, like `(a, b)`.

**Yes, column order matters.** The index sorts data by column `a` first and then by column `b` within each value of `a`. It works like a phone book sorted by last name, then first name.

Example:

CREATE INDEX idx_emp ON employees(a, b);

- **Efficient:** `WHERE a = ?`
- **Efficient:** `WHERE a = ? AND b = ?`
- **Efficient:** `WHERE b = ? AND a = ?`
- **Efficient:** `WHERE a = ? ORDER BY b`
- **Generally less efficient:** `WHERE b = ?` alone.

This is called the **Leftmost Prefix Rule**.

**Note:** The column order in the `CREATE INDEX` statement matters, not the order of conditions in the `WHERE` clause.


**Q. Which index would you create for this query: `WHERE customer_id = ? AND status = ? ORDER BY created_at DESC`?**

**ANS :** 

I would create a **composite index** on `(customer_id, status, created_at DESC)`.

CREATE INDEX idx_orders ON orders(customer_id, status, created_at DESC);

**Why this order?**

- `customer_id` — filters records by customer.
- `status` — filters records by status.
- `created_at DESC` — returns matching records in descending order without additional sorting.

**General rule:** Place equality filter columns first, followed by the sorting column.

Since both `customer_id` and `status` use equality conditions, their positions can also be swapped for this particular query. Choose their order based on other frequently executed queries.


**Q. When and Why does the database ignore an existing index?**

**ANS :**

- **Function on an indexed column:** `WHERE LOWER(email) = ?`
- **Leading wildcard:** `WHERE name LIKE '%abc'`
- **Data type mismatch:** Comparing columns and values of different data types may cause implicit type conversion.
- **Low cardinality:** The column has very few distinct values, like `true/false`.
- **Small table:** Scanning the entire table may be faster than using an index.
- **Too many matching rows:** When the query returns a large percentage of the table.
- **Leftmost prefix rule:** Searching only column `b` when the composite index is `(a, b)` may be inefficient.
- **Arithmetic operations:** `WHERE salary + 1000 = 50000` instead of `WHERE salary = 49000`.

**Note:** Creating an index does not guarantee that the database will use it. The query optimizer chooses the execution plan with the lowest estimated cost.



**Q. What is a covering index?**

**ANS :** An index that has all the columns the query needs. The database may answer the query from the index alone. PostgreSQL may still check the table for row visibility. In PostgreSQL: `CREATE INDEX ... (a) INCLUDE (b)`.

**Q. What is a clustered and a non-clustered index?**

**ANS :**

- **Clustered Index:** Stores the actual table data in index order. A table can have only one clustered index. In MySQL InnoDB, the primary key is the clustered index if defined.
- **Non-Clustered Index:** Stores indexed column values and references to the actual rows separately. A table can have multiple non-clustered indexes.
- **PostgreSQL:** All indexes are non-clustered because table data and indexes are stored separately.

---

## <span style="color:#2563eb">**Transactions**</span>

**Q. What is a transaction?**

**ANS:** A transaction is a group of database operations executed as a single unit. Either all operations succeed or none of them are applied.

**Example:** Transferring money from account A to account B.

- Deduct money from account A.
- Add money to account B.
- If both operations succeed, save the changes (COMMIT).
- If any operation fails, undo all the changes (ROLLBACK).

A transaction helps maintain data consistency and integrity.


**Q. What is ACID?**

**ANS:** ACID is a set of four properties that ensure database transactions are safe, reliable, and consistent.

- **Atomicity (All or Nothing):** Either all operations in a transaction succeed, or all changes are rolled back.
  - Example: If money is deducted from account A but fails to reach account B, the deduction is cancelled.

- **Consistency (Follow the Rules):** A transaction must follow all database constraints and maintain valid data.
  - Example: If a database rule prevents negative balances, a transaction cannot violate that rule.

- **Isolation (Independent Transactions):** When multiple transactions run at the same time, isolation controls how they interact to prevent unwanted interference.
  - Example: Two users trying to purchase the last available product should not both succeed when proper concurrency control is used.

- **Durability (Permanent Changes):** Once a transaction is successfully committed, its changes are preserved even if the database server crashes.
  - Example: A successful money transfer remains saved even after a server restart.

**Easy way to remember:**

- Atomicity   → Prevents incomplete transactions.
- Consistency → Prevents invalid data.
- Isolation   → Prevents unwanted transaction interference.
- Durability  → Prevents loss of committed data.


**Q. What problems can happen when transactions run at the same time?**

**ANS:** When multiple transactions access or modify the same data simultaneously, the following problems can occur:

- **Dirty Read (Reading uncommitted data):** A transaction reads data modified by another transaction before it is committed.
  - Example: Transaction A changes salary from 50,000 to 60,000. Transaction B reads 60,000, but Transaction A rolls back. Transaction B has read invalid data.

- **Non-Repeatable Read (Same row, different values):** A transaction reads the same row twice but gets different values because another transaction updated and committed that row in between.
  - Example: The first read returns a salary of 50,000, but the second read returns 60,000.

- **Phantom Read (Same query, different rows):** A transaction executes the same query twice but gets new or missing rows because another transaction inserted or deleted matching records and committed.
  - Example: The first query returns 10 employees, but the second query returns 11 employees.

- **Lost Update (Overwriting another update):** Two transactions read the same value and update it independently. One transaction overwrites the changes made by the other.
  - Example: The initial stock is 10. Transaction A sells 2 items, and Transaction B sells 3 items. Both read stock as 10. A saves 8, and B saves 7. The final stock becomes 7 instead of 5.

**Easy way to remember:**

- Dirty Read          → Reading uncommitted data.
- Non-Repeatable Read → Same row, different values.
- Phantom Read        → Same query, different rows.
- Lost Update         → One update overwrites another.

These problems can be controlled using appropriate transaction isolation levels, locking, and atomic updates.

**Q. What are isolation levels?**

**ANS :**

They decide how much one transaction can see of another's changes.

| Level | Dirty read | Non-repeatable read | Phantom read |
|---|---|---|---|
| Read Uncommitted | possible | possible | possible |
| Read Committed | no | possible | possible |
| Repeatable Read | no | no | possible (PostgreSQL stops it) |
| Serializable | no | no | no |

Default: PostgreSQL = Read Committed. MySQL = Repeatable Read. Higher isolation can increase contention or retries. PostgreSQL treats Read Uncommitted as Read Committed. InnoDB Repeatable Read prevents phantoms in consistent snapshot reads; locking reads use next-key locks where applicable.

**Q. What is optimistic and pessimistic locking?**

**ANS :**

- **Pessimistic:** lock the row first (`SELECT ... FOR UPDATE`), then update. Others wait. Good when conflicts happen often.
- **Optimistic:** do not lock the row in advance. The UPDATE itself still takes a lock. Keep a `version` column. Update only `WHERE id = ? AND version = ?`. If 0 rows change, someone else changed it first, so try again. Good when conflicts are rare.

---

## <span style="color:#2563eb">**N+1 problem and pagination**</span>

**Q. What is the N+1 query problem?**

**ANS :**

You run 1 query to get a list (say 100 posts), then 1 more query for each post's author. That's 101 queries. Fix: get everything in 1 or 2 queries with a JOIN or `WHERE id IN (...)`.
- Prisma: use `include` / `select`.
- Laravel Eloquent: `Post::with('user')->get()`.

**Q. Why is OFFSET pagination slow on big tables? What is better?**

**ANS :**

`OFFSET 100000` still reads 100,000 rows and throws them away. **Keyset pagination** jumps straight to the right place using the last row you saw:
```sql
SELECT * FROM orders
WHERE (created_at, id) < ($1, $2)
ORDER BY created_at DESC, id DESC
LIMIT 20;
```

---

## <span style="color:#2563eb">**Schema design**</span>

**Q. What is normalization? Explain 1NF, 2NF and 3NF.**

**ANS:** Normalization is the process of organizing database tables to reduce duplicate data, avoid data inconsistencies, and improve data integrity.

- **1NF (First Normal Form):** Each cell must contain a single value, not multiple values or lists.
  - Example: Do not store multiple phone numbers in a single column value.

- **2NF (Second Normal Form):** The table must be in 1NF, and every non-key column must depend on the entire key, not just part of it.
  - Example: If the composite key is (student_id, course_id), student_name should be stored in a separate students table because it depends only on student_id.
  - Removes partial dependency.

- **3NF (Third Normal Form):** The table must be in 2NF, and non-key columns should not depend on other non-key columns.
  - Example: Store dept_name in the departments table instead of the employees table because dept_name depends on dept_id.
  - Removes transitive dependency.

**Easy way to remember:**

- 1NF → One value per cell.
- 2NF → Depend on the whole key.
- 3NF → No dependency between non-key columns.

**Q. When would you denormalize?**

**ANS:** Denormalization is the process of intentionally storing duplicate or precomputed data to improve read performance and reduce the need for JOIN operations.

We use denormalization when:

- Read operations are much more frequent than write operations.
- Multiple JOINs are slowing down queries.
- Reports and dashboards require faster data retrieval.
- Frequently calculated values need to be stored instead of calculated repeatedly.

**Example:**

In a normalized database, the `employees` table stores only `dept_id`. To get the department name, we need to JOIN the `departments` table.

In a denormalized database, we store both `dept_id` and `dept_name` in the `employees` table to avoid the JOIN.


**Q. How do you make a many-to-many relationship?**

**ANS:** A many-to-many relationship is created using a third table called a **junction table** (also known as a bridge or mapping table).

**Example:** A student can enroll in multiple courses, and a course can have multiple students.

We create three tables:

- `students` — stores student details.
- `courses` — stores course details.
- `student_courses` — connects students and courses.

```sql
CREATE TABLE student_courses (
    student_id INT,
    course_id INT,
    PRIMARY KEY (student_id, course_id),
    FOREIGN KEY (student_id) REFERENCES students(id),
    FOREIGN KEY (course_id) REFERENCES courses(id)
);
```

- Both columns are foreign keys that connect the two tables.
- Together, they form a composite primary key to prevent duplicate relationships.
- The junction table converts a many-to-many relationship into two one-to-many relationships.

**Q. SQL vs NoSQL — when would you use which?**

**ANS:**

- **SQL (MySQL, PostgreSQL):** Use when data is structured, has relationships, requires JOINs, ACID transactions, and strong consistency.
  - Example: Banking, payments, orders, inventory.

- **NoSQL (MongoDB, Redis, Cassandra):** Use when data requires a flexible structure, fast key-based access, or easy horizontal scaling.
  - Example: Caching, sessions, logs, product catalogs.

**Note:** The choice depends on application requirements, data structure, and access patterns.

**Q. Design the database for an e-commerce website.**

**ANS :**

```
users(id PK, name, email UNIQUE, password_hash, created_at)
addresses(id PK, user_id FK → users, line1, city, pincode)
categories(id PK, name)
products(id PK, category_id FK → categories, name, price NUMERIC(12,2), stock)
orders(id PK, user_id FK → users, address_id FK → addresses, status, total NUMERIC(12,2), created_at)
order_items(order_id FK → orders, product_id FK → products, quantity, unit_price, PK(order_id, product_id))
payments(id PK, order_id FK → orders, provider, provider_ref UNIQUE, amount, status, created_at)
```
Points to say:
- `order_items.unit_price` saves the price at buying time. The product price can change later.
- `order_items` is the many-to-many table between orders and products.
- Index `orders(user_id, created_at)` and every foreign key.
- `provider_ref UNIQUE` stops the same payment from being saved twice.

---

## <span style="color:#2563eb">**Redis basics**</span>

**Q. What is Redis and what have you used it for?**

**ANS:** Redis is an in-memory key-value data store. It is very fast because it primarily stores and accesses data in RAM instead of disk.

**Common use cases:**
- **Caching:** Stores frequently accessed data to reduce database queries.
- **Session Management:** Stores user session data.
- **Rate Limiting:** Limits the number of requests a user can make.
- **Pub/Sub:** Enables real-time communication between services.
- **Job Queues:** Manages background jobs using tools like BullMQ.

**My experience:** I have mainly used Redis for caching to reduce database load and improve application response time.

**Q. Why is Redis so fast?**

**ANS :** Data is in RAM, not on disk. It runs commands one at a time (single-threaded), so no locks are needed. And its data structures are simple.

**Q. What data types does Redis have?**

**ANS :** String, hash (like an object), list, set, sorted set (good for leaderboards), stream.

**Q. What caching patterns do you know?**

**ANS :**

- **Cache-aside** (what you used): the app checks the cache, then the DB on a miss, then saves to the cache.
- **Write-through:** write to the cache and DB together on every update.

---

## <span style="color:#2563eb">**Slow API scenario**</span>

**Q. An API became slow after the table grew to 10 million rows. What will you do?**

**ANS:**

1. **Identify slow queries:** Check application logs, slow query logs, or `pg_stat_statements` in PostgreSQL.
2. **Analyze the query:** Use `EXPLAIN ANALYZE` to understand where the query is spending time.
3. **Optimize indexes:** Create appropriate indexes on frequently filtered, joined, and sorted columns.
4. **Optimize queries:** Avoid unnecessary JOINs, `SELECT *`, and fix N+1 query problems.
5. **Optimize pagination:** Use keyset pagination instead of large OFFSET values.
6. **Implement caching:** Use Redis to cache frequently requested data and reduce database load.
7. **Check database locks:** Identify blocking queries and long-running transactions.
8. **Measure performance:** Compare response times before and after optimization.

**Note:** Always identify the actual bottleneck before applying any optimization.

---

## <span style="color:#2563eb">**PostgreSQL must-knows (asked in real company interviews)**</span>

**Q. How do you do performance tuning for a large application?** (asked most often) — answer step by step:

**ANS :**

1. **Find the slow queries:** `pg_stat_statements` (shows the slowest and most-used queries), slow query log (`log_min_duration_statement`).
2. **Fix the queries:** `EXPLAIN ANALYZE`, right indexes, remove N+1, keyset pagination, select only the columns you need.
3. **Keep tables healthy:** make sure autovacuum and `ANALYZE` are running.
4. **Connections:** use pooling (`pg.Pool`, PgBouncer). Too many connections waste memory.
5. **Memory settings:** `shared_buffers` (about 25% of RAM), `work_mem` (memory for sorting; if it's too low, sorts use the disk and become slow).
6. **Scale out:** read replicas, partition huge tables, cache in Redis, archive old data.

**Q. What is query optimization?**

**ANS :**

Getting the same result faster and with less work. PostgreSQL's **planner** decides how to run a query: which index, which join type, which order. It uses table statistics for this. You help it with good indexes, better SQL and fresh statistics.

**Q. What are nested loop, hash join and merge join?**

**ANS:** These are internal algorithms used by the database to execute JOIN operations.

- **Nested Loop Join:** Takes each row from the first table and searches for matching rows in the second table. Efficient when the first input is small and the second has a suitable index.

- **Hash Join:** Creates a temporary hash table from one input, usually the smaller one, and uses it to find matching rows from the other input. Efficient for large datasets joined using equality (=).

- **Merge Join:** Processes both inputs in sorted order based on the join columns and compares them to find matching rows. Efficient when both inputs are already sorted.

**Note:** The query optimizer automatically chooses the join algorithm based on table size, indexes, statistics, and estimated execution cost.

**Q. Explain VACUUM.**

**ANS :**

- When you UPDATE or DELETE a row, PostgreSQL keeps the old version for a while (because of MVCC). This old row is called a **dead tuple**.
- **VACUUM** cleans dead tuples so the space can be reused. It does not block reads or writes.
- **VACUUM FULL** rewrites the whole table and gives space back to the disk, but it **locks the table**. Avoid it during working hours.
- **ANALYZE** updates statistics for the planner.
- **Autovacuum** does both automatically.
- VACUUM also prevents **transaction ID wraparound**. If this is ignored for too long, the database stops accepting writes.

**Q. How does PostgreSQL handle a write (INSERT/UPDATE)?**

**ANS :**

1. During the transaction, data pages are modified in shared buffers and WAL records are generated.
2. WAL must reach disk before the corresponding dirty data pages are written to disk.
3. With normal durable commit settings, COMMIT waits for the required WAL to be flushed.
4. Background processes and checkpoints write dirty pages to disk.
5. After a crash, PostgreSQL replays WAL to recover.
An UPDATE creates a new row version. It doesn't overwrite the old row.

**Q. Why did you choose PostgreSQL?**

**ANS :**

> "It follows SQL standards and ACID strictly. Readers don't block writers because of MVCC. It has JSONB, arrays, partial indexes, CTEs and window functions. The main reason for me was **pgvector**: I could keep embeddings next to my normal data for RAG and AI features, with no separate vector database. And it's open source with a big community."

**Q. What is the difference between RDBMS and non-RDBMS?**

**ANS :**

- **RDBMS:** tables with a fixed structure, relations with foreign keys, SQL, ACID transactions, joins. For related and important data like orders and payments.
- **Non-RDBMS (NoSQL):** documents, key-value, etc. Flexible structure, easier to scale across many servers, often "eventually consistent" (data becomes correct everywhere after a short time).
- Most real systems use both. Example: PostgreSQL + Redis, like in my projects.

---

## <span style="color:#2563eb">**EXPLAIN ANALYZE**</span>

**Q. How do you read an EXPLAIN ANALYZE output in PostgreSQL?**

**ANS:** EXPLAIN ANALYZE executes the query and shows its actual execution plan and performance. Use caution with INSERT, UPDATE and DELETE because they actually execute. EXPLAIN (ANALYZE, BUFFERS) also shows buffer activity.

First, I check the scan type:

- **Seq Scan:** Reads the entire table. Can be expensive for large tables when fetching a few rows.
- **Index Scan:** Uses an index to find rows and fetches data from the table.
- **Index Only Scan:** Fetches required data directly from the index, accessing the table only when necessary.
- **Bitmap Heap Scan:** Uses indexes to identify matching rows and fetches them efficiently in groups.

Then, I check:

- **Actual Time:** Time taken by each operation.
- **Estimated vs Actual Rows:** A large difference may indicate outdated or inaccurate statistics.
- **Loops:** Number of times an operation was executed.
- **Rows Removed by Filter:** Number of rows read but rejected by the filter.
- **Execution Time:** Total query execution time.

Based on these details, I identify bottlenecks and optimize the query or indexes.


**Q. How do you read EXPLAIN in MySQL?**

**ANS:** EXPLAIN shows the query execution plan and how MySQL plans to retrieve data.

I mainly check the following columns:

- **type:** Shows how MySQL accesses the data.
  Generally best to worst:
  const → eq_ref → ref → range → index → ALL.

- **possible_keys:** Indexes MySQL can potentially use.

- **key:** The actual index selected. NULL means no index is selected.

- **rows:** Estimated number of rows MySQL needs to examine.

- **filtered:** Estimated percentage of rows that pass the filter.

- **Extra:** Additional information about query execution.
  - Using index: Retrieves required data directly from the index.
  - Using filesort: Requires an additional sorting operation.
  - Using temporary: Uses a temporary table to process the query.

Based on these details, I identify unnecessary scans, missing indexes, and expensive operations to optimize the query.


**Q. What are statistics in PostgreSQL?**

**ANS:** Statistics are information about the data stored in tables and columns, such as:

- Estimated number of rows.
- Number of distinct values.
- Most frequently occurring values.
- Percentage of NULL values.
- Distribution of values.

The query planner uses these statistics to estimate how many rows a query will return and choose an efficient execution plan.

PostgreSQL automatically updates statistics through auto-analyze. We can also update them manually using:

ANALYZE employees;

Outdated statistics can lead to incorrect row estimates, inefficient execution plans, and slow queries.

---


## <span style="color:#2563eb">**Concurrency — deeper**</span>

**Q. Define Concurrency?**

**Concurrency** is the ability of a database to handle multiple transactions at the same time while maintaining data consistency and integrity.

MySQL (InnoDB) and PostgreSQL manage concurrency using:

- MVCC (Multi-Version Concurrency Control)
- Locks
- Transaction isolation levels

**Example:** Multiple users can read or update database records at the same time without causing incorrect data.


**Q. What is MVCC?**

**ANS :**

Multi-Version Concurrency Control. When a row is updated, the database keeps the old version and creates a new one. Each transaction sees a "snapshot" of the data. So **ordinary snapshot reads generally do not block writes, and writes generally do not block ordinary reads.** Locking reads and conflicting writes can block. In PostgreSQL, VACUUM later cleans the old versions.

**Q. What is a deadlock? How do you prevent it?**

**ANS :**

Transaction A locks row 1 and waits for row 2. Transaction B locks row 2 and waits for row 1. Both wait forever. The database finds this and cancels one of them.
Prevent it: always lock rows in the same order, keep transactions short, and retry when a deadlock error comes.

**Q. Two requests update the same wallet balance at the same time. How do you keep it correct?**

**ANS :**

Do the check and the update in one statement:
`UPDATE accounts SET balance = balance - 100 WHERE id = ? AND balance >= 100;`
Or lock the row first with `SELECT ... FOR UPDATE`, or use a version column (optimistic locking).

---


**Q. What is connection pooling and why do you need it?**

**ANS :** Opening a new database connection is slow, and PostgreSQL allows only a limited number of them. A pool keeps some connections open and reuses them. In Node.js: `pg.Pool`. In front of the database: PgBouncer.


**Q. What is replication?**

**ANS :**

Copies of the database on other servers. The **primary** takes writes. **Replicas** copy the changes and serve reads.
- PostgreSQL: replicas get the WAL from the primary (**streaming replication**).
- MySQL: replicas read the **binlog**.
- Problem: **replication lag**. A replica may be a little behind. So right after a user saves something, read it from the primary.


**Q. What is the difference between partitioning and sharding?**

**ANS :**

- **Partitioning:** split one big table into smaller parts **inside the same database**. Example: one part per month.
- **Sharding:** split data across **different database servers**. Example: users 1–1M on server A, the rest on server B. Harder, because joins and transactions across servers are difficult.


**Q. What problems can a cache have?**

**ANS :**

- **Stampede:** a popular key expires and many requests hit the DB together. Fix: let only one request rebuild it (lock).
- **Avalanche:** many keys expire at the same time. Fix: add a small random time to each TTL.
- **Penetration:** requests for data that doesn't exist always go to the DB. Fix: cache the "not found" result too, for a short time.


**Q. How do you stop SQL injection?**

**ANS :** Use parameter binding explicitly for raw SQL; ORM query builders generally bind values. In `pg`, use placeholders such as `$1` and a separate values array. Allowlist dynamic identifiers. Never join user input into a SQL string. `$queryRawUnsafe` and `DB::raw` with user input are dangerous.


## Additional must-know questions

**Q. What is a CTE? How is it different from a subquery?**

**ANS :** A CTE is a named query defined using WITH and used within one statement. It improves readability and can be recursive. A subquery is nested inside another query. Neither is automatically faster; check the execution plan.

**Q. What is a correlated subquery?**

**ANS :** A subquery that refers to a column from the outer query. It may be evaluated for each outer row, although the optimizer can sometimes rewrite it.

**Q. EXISTS vs IN?**

**ANS :** EXISTS checks whether a matching row exists. IN checks whether a value belongs to a list or query result. Performance depends on the plan; NOT EXISTS avoids the NULL trap of NOT IN.

**Q. What is autocommit?**

**ANS :** Each statement runs in its own transaction unless an explicit transaction is started. Use BEGIN and COMMIT for multiple dependent operations.

**Q. Row-level vs table-level locking?**

**ANS :** Row locks protect specific rows; table locks affect operations on the table. Row locks usually allow more concurrency. The exact conflicts depend on the lock mode.

**Q. What happens when a connection pool is exhausted?**

**ANS :** New requests wait for a free connection or fail when a timeout is reached. Keep transactions short, release clients in finally, monitor waiting requests and size pools across all app instances.

**Q. How do you run a transaction in Node.js using pg?**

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

**Q. What is cardinality and selectivity?**

**ANS :** Column cardinality is the number of distinct values. Predicate selectivity describes the fraction of rows matching a condition. A condition matching few rows often benefits from an index.

**Q. How do you secure a database?**

**ANS :** Use separate application and migration roles, least-privilege GRANT/REVOKE, parameterized SQL, TLS, private network access and secure secrets. PostgreSQL row-level security can restrict which rows a role can access.

**Q. What is an upsert?**

**ANS :** Insert a row or update an existing row when a unique-key conflict occurs. PostgreSQL uses ON CONFLICT DO UPDATE; MySQL uses ON DUPLICATE KEY UPDATE.

**Q. How do you implement idempotency using a database?**

**ANS :** Store a unique request key and its result. Use a unique constraint and a transaction to prevent duplicate processing of the same operation. For external side effects, use provider idempotency keys or an outbox pattern.

**Q. How do you handle production migrations?**

**ANS :** Test on staging, use backward-compatible changes, deploy in stages, backfill in batches, monitor locks and keep a recovery plan. Avoid long blocking DDL during peak traffic.

---

# 🟡 OFTEN ASKED

## <span style="color:#2563eb">**More coding queries**</span>

**Q. Show a running total of order amounts by date.**

**ANS :**

```sql
SELECT created_at, amount,
       SUM(amount) OVER (ORDER BY created_at, id) AS running_total
FROM orders;
```

**Q. Show monthly revenue and the change from the previous month.**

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

**Q. Find each customer's first order.**

**ANS :**

```sql
SELECT * FROM (
  SELECT o.*, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY created_at, id) AS rn
  FROM orders o
) t WHERE rn = 1;
-- PostgreSQL shortcut: SELECT DISTINCT ON (customer_id) * FROM orders ORDER BY customer_id, created_at, id;
```

**Q. Show order count per status as separate columns (pivot).**

**ANS :**

```sql
SELECT customer_id,
       SUM(CASE WHEN status = 'paid' THEN 1 ELSE 0 END)      AS paid,
       SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) AS cancelled
FROM orders GROUP BY customer_id;
```

**Q. Find departments that have no employees.**

**ANS :**

```sql
SELECT d.* FROM departments d
WHERE NOT EXISTS (SELECT 1 FROM employees e WHERE e.dept_id = d.id);
```

**Q. A column has only two values, A and B. Swap them in one query.**

**ANS :**

```sql
UPDATE t SET col = CASE WHEN col = 'A' THEN 'B' ELSE 'A' END;
```

**Q. Calculate each product's percentage contribution to total sales.**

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

**Q. Find missing IDs in a sequence.**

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

**Q. Find the complete employee-manager hierarchy using a recursive CTE.**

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

**Q. Find the top 3 best-selling products every month.**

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

**Q. Find customers who ordered last month but not this month.**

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

**Q. Extract the domain name from an email address.**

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

**Q. Find employees who earn more than the company's average salary using a CTE.**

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

**Q. Find employees who earn more than their department's average salary using a CTE.**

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

**Q. Find the top 3 highest-paid employees in each department using a CTE and a window function.**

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

**Q. Generate numbers from 1 to 100 using a recursive CTE.**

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

**Q. Find all employees who directly or indirectly report to manager ID 1.**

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

**Q. Extract the first three characters of every user's name.**

**ANS :**

```sql
SELECT name, SUBSTRING(name, 1, 3) AS first_three FROM users;
```
`SUBSTRING(text, start, length)`. Positions start at 1, not 0.

**Q. Extract the last four digits of every user's phone number.**

**ANS :**

```sql
SELECT phone, SUBSTRING(phone, CHAR_LENGTH(phone) - 3) AS last_four FROM users;
```
With no length given, `SUBSTRING` returns everything from the start position to the end. Works in PostgreSQL and MySQL.

**Q. Extract the username from every user's email address.** (saurabh@gmail.com → saurabh)

**ANS :**

```sql
SELECT email, SUBSTRING(email, 1, POSITION('@' IN email) - 1) AS username FROM users;
```
`POSITION('@' IN email)` finds where `@` is. Take everything before it. Works in PostgreSQL and MySQL.

### REPLACE()

**Q. Replace gmail.com with outlook.com in email addresses.**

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

**Q. Remove all hyphens from phone numbers.** (987-654-3210 → 9876543210)

**ANS :**

```sql
SELECT phone, REPLACE(phone, '-', '') AS clean_phone FROM users;
```
Replacing with an empty string `''` removes the character.

**Q. Replace all spaces in usernames with underscores.** (Saurabh Gaikwad → Saurabh_Gaikwad)

**ANS :**

```sql
SELECT name, REPLACE(name, ' ', '_') AS username FROM users;
```

### CHAR_LENGTH()

**Q. Find users whose names contain more than 10 characters.**

**ANS :**

```sql
SELECT * FROM users WHERE CHAR_LENGTH(name) > 10;
```
`CHAR_LENGTH` counts characters. In MySQL, `LENGTH` counts bytes, so it gives a bigger number for characters like `é` or Hindi text.

**Q. Find users whose phone numbers do not contain exactly 10 characters.**

**ANS :**

```sql
SELECT * FROM users WHERE CHAR_LENGTH(phone) <> 10;
```
Rows where `phone` is NULL are not returned. Add `OR phone IS NULL` if you want them too.

**Q. Find the user or users having the longest name.**

**ANS :**

```sql
SELECT * FROM users
WHERE CHAR_LENGTH(name) = (SELECT MAX(CHAR_LENGTH(name)) FROM users);
```
Comparing with the maximum returns every user who ties for the longest name. `ORDER BY ... LIMIT 1` would return only one.

---

## <span style="color:#2563eb">**Scaling**</span>

**Q. When and how would you partition a table?**

**ANS :**

For very big tables that you usually query by date, like logs, events and audit logs. Types: **RANGE** (by date, most common), **LIST** (by region), **HASH** (spread evenly). Benefits: queries skip parts they don't need, and you can delete a whole old month instantly by dropping that partition.

**Q. Reports are making the main database slow. What will you do?**

**ANS :** Run reports on a read replica, use a materialized view or summary table, or move reports to a separate reporting database.

**Q. How would you design high availability for PostgreSQL?** (basic idea)

**ANS :**

A primary plus standby replicas. If the primary fails, a standby is promoted automatically (tools like Patroni, or managed services like AWS RDS Multi-AZ). Add connection routing (PgBouncer/HAProxy), and keep backups with WAL archiving.

**Q. How do you take backups?**

**ANS :**

- PostgreSQL: `pg_dump` (one database, easy to move). `pg_basebackup` + WAL archive allows **point-in-time recovery**: restore to any minute, e.g. just before someone deleted data by mistake.
- MySQL: `mysqldump --single-transaction`, or Percona XtraBackup for big databases. Binlogs give point-in-time recovery.
- Always test that your backups can really be restored.

---

## <span style="color:#2563eb">**Views, procedures and triggers (because your CV says "SQL Developer")**</span>

**Q. What is a view? What is a materialized view?**

**ANS :**

- **View:** a saved query. It stores no data and runs every time you use it. Good for making a complex query easy to use, and for hiding some columns.
- **Materialized view:** saves the result like a table. Very fast to read, but you must refresh it (`REFRESH MATERIALIZED VIEW`). Good for dashboards. MySQL doesn't have it, so use a summary table updated by a scheduled job.

**Q. What is the difference between a stored procedure and a function?**

**ANS :**

- **Procedure:** run with `CALL`. Can do many steps and can COMMIT inside (PostgreSQL).
- **Function:** returns a value. Can be used inside a query, like `SELECT my_func(x)`.

**Q. What are the pros and cons of stored procedures?**

**ANS :**

- Pros: fewer trips between the app and the DB, logic stays close to the data.
- Cons: hard to test, version and debug. Ties you to one database. Business logic gets split between the app and the DB.
- Use them for heavy data work, not for business rules.

**Q. What is a trigger? When would you use one?**

**ANS :** Code that runs automatically on INSERT, UPDATE or DELETE. Good for audit logs and auto-setting `updated_at`. Be careful: the logic is hidden, writes become slower, and it is hard to debug.

**Q. Should logic go in the database or in the app?**

**ANS :** Data rules (NOT NULL, UNIQUE, foreign keys, CHECK) → in the database. Business rules → in the app, where they are easy to test and change.

**Q. What is a temp table?**

**ANS :** `CREATE TEMP TABLE ...` creates a table that only your session can see. It is deleted automatically when the session ends.

---

## <span style="color:#2563eb">**Redis — deeper**</span>

**Q. How do you build a rate limiter with Redis?**

**ANS :** For each user, `INCR key` on every request. On the first hit, `EXPIRE key 60`. If the count goes over the limit (say 100) within 60 seconds, block the request. Use a Lua script to make increment and initial expiry atomic; otherwise a crash between commands can leave a key without expiry.

**Q. What happens when Redis memory is full?**

**ANS :** It follows the configured eviction policy. With `noeviction`, writes requiring more memory fail; `allkeys-lru` evicts approximately least recently used keys.

**Q. Does Redis lose data on restart?**

**ANS :** It depends on persistence settings. Without persistence, data is lost on restart. **RDB** saves a snapshot every few minutes. **AOF** logs every write, so it is safer but bigger.

**Q. Store sessions in the database or in Redis?**

**ANS :** Redis: very fast, and keys expire automatically. Database: never lost, easy to search and audit. Many apps use Redis for speed and the DB for important login records.

**Q. How do Socket.IO events reach users on different servers?**

**ANS :** With the **Redis adapter**. It uses Redis pub/sub, so an event sent on server A also reaches users connected to server B. This ties to your WebSockets work.

**Q. Why is `KEYS *` dangerous in production?**

**ANS :** It scans all keys at once and blocks Redis. Use `SCAN`, which goes in small steps.

---

## <span style="color:#2563eb">**ORMs (Prisma and Laravel Eloquent)**</span>

**Q. How do you run a transaction in Prisma?**

**ANS :** `prisma.$transaction([a, b])` for a simple batch, or `prisma.$transaction(async (tx) => { ... })` when steps depend on each other. Keep it short.

**Q. How many PrismaClient objects should an app have?**

**ANS :** One for the whole app, not one per request. Each client opens its own connection pool.

**Q. In Laravel, how do you work with millions of rows without running out of memory?**

**ANS :** Use `chunk()`, `lazy()` or `cursor()` instead of `get()`. They load rows in small batches.

**Q. How do you lock a row in Laravel?**

**ANS :** `DB::transaction(function () { ... ->lockForUpdate()->first(); ... });`

---

## <span style="color:#2563eb">**pgvector basics**</span>

**Q. What is an embedding?**

**ANS :** A list of numbers that shows the meaning of a text. Texts with similar meaning get similar numbers. The list length depends on the model, e.g. 1536.

**Q. Which distance do you use to compare vectors?**

**ANS :** Usually **cosine distance** (`<=>`) for text. It checks if two vectors point in the same direction. Others: L2 distance (`<->`) and inner product (`<#>`).

**Q. pgvector or a separate vector database (Pinecone, Qdrant)?**

**ANS :** pgvector keeps vectors next to your normal data. You can join, use transactions, and run only one system. A separate vector DB is better when you have a very large number of vectors.

---

## <span style="color:#2563eb">**Data types and safe changes**</span>

**Q. Which data type would you use for money and for time?**

**ANS :** Money: `NUMERIC(12,2)`, never FLOAT, because FLOAT gives rounding errors. Time: `TIMESTAMPTZ` (PostgreSQL), stored in UTC.

**Q. How do you add a NOT NULL column to a table with 50 million rows without downtime?**

**ANS :**

1. Add the column as nullable.
2. Fill it in small batches.
3. Ensure new writes supply the value. In PostgreSQL, add a CHECK (column IS NOT NULL) NOT VALID constraint, validate it separately, then SET NOT NULL and remove the redundant check. This avoids a full scan during the final step on supported versions, but brief strong locks are still needed.
For indexes, use `CREATE INDEX CONCURRENTLY` (PostgreSQL), which allows normal writes but still takes locks and cannot run inside a transaction block.

**Q. How do you restrict a column to only some values?**

**ANS :** `CHECK (status IN ('active', 'inactive'))`, an `ENUM` type, or a foreign key to a small lookup table (easiest to change later).

**Q. How do you store files (images, PDFs)?**

**ANS :** Store the file in S3 or on disk, and save only its path in the database. Use `BYTEA` (PostgreSQL) only for very small files.

**Q. Explain PostgreSQL architecture in short.**

**ANS :**

For each connection, PostgreSQL starts a separate process. Shared memory holds the **shared buffers** (data cache) and WAL buffers. Background processes do the cleanup and saving: checkpointer, WAL writer, background writer, autovacuum. Data is saved in files, and the WAL keeps it safe after a crash.

---

## <span style="color:#2563eb">**MySQL — everything you should know**</span>

**Q. What is the difference between InnoDB and MyISAM?**

**ANS :**

| | InnoDB (default) | MyISAM (old) |
|---|---|---|
| Transactions | Yes | No |
| Locking | Locks only the rows it needs | Locks the whole table |
| Foreign keys | Yes | No |
| Crash recovery | Yes | Poor |
| Use today | Always | Almost never |

**Q. What types of indexes does MySQL have?**

**ANS :**

- **PRIMARY:** the clustered index. The table is stored in this order.
- **Secondary:** points to the primary key. So keep primary keys small.
- **UNIQUE**, **composite**, **FULLTEXT**, **prefix** (index only the first part of a long string: `INDEX(email(20))`), **SPATIAL**.
- MySQL 8 adds descending, invisible (test removing an index safely) and functional indexes.

**Q. Why is a random UUID primary key slow in MySQL?**

**ANS :** InnoDB stores rows in primary key order. Random UUIDs put new rows in random places, so pages keep splitting and inserts get slow. Use AUTO_INCREMENT or ordered UUIDs (UUIDv7).

**Q. How do you optimize a slow query in MySQL?**

**ANS :**

1. Find it: slow query log (`slow_query_log = ON`, `long_query_time = 1`), `SHOW PROCESSLIST`.
2. Run `EXPLAIN` / `EXPLAIN ANALYZE`.
3. Fix: the right index, no functions on indexed columns, no `SELECT *`, rewrite correlated subqueries as joins, keyset pagination.
4. Server: set `innodb_buffer_pool_size` large (60–70% of RAM on a database server), so hot data stays in memory.

**Q. How do you use transactions in MySQL and keep data correct?**

**ANS :**

```sql
START TRANSACTION;
UPDATE accounts SET balance = balance - 500 WHERE id = 1;
UPDATE accounts SET balance = balance + 500 WHERE id = 2;
COMMIT;   -- or ROLLBACK if something fails
```
Data also stays correct with foreign keys, UNIQUE / NOT NULL / CHECK constraints, `SELECT ... FOR UPDATE`, and `SAVEPOINT` (undo only part of a transaction). InnoDB supports transactions; MyISAM does not.

**Q. How does MySQL handle locking? What problems come with high traffic?**

**ANS :**

- InnoDB locks **rows**. `FOR SHARE` = others can read, not change. `FOR UPDATE` = others must wait.
- In Repeatable Read, InnoDB also uses **gap locks**: it locks the empty space between rows, so no one can insert a new row there. This can block inserts unexpectedly.
- **If the WHERE column has no index, InnoDB locks every row it scans.** So always index the columns in UPDATE/DELETE WHERE clauses.
- High-traffic problems: deadlocks, lock wait timeouts (default 50 seconds), "hot rows" (one row that everyone updates, like a counter), long transactions holding locks.
- Check with `SHOW ENGINE INNODB STATUS` (shows the last deadlock).
- Fix: short transactions, same lock order, retry on deadlock, indexes on WHERE columns.

**Q. JOIN or subquery — which is faster?**

**ANS :**

Often the same, because MySQL 8 rewrites many subqueries into joins. But a **correlated subquery** (one that runs once for each outer row) can be very slow on big tables. Rewrite it as a JOIN. Always check with `EXPLAIN`.

**Q. How does MySQL handle foreign keys?**

**ANS :**

Only in InnoDB. The column needs an index (MySQL adds one if missing). Options: `ON DELETE CASCADE`, `SET NULL`, `RESTRICT` (default: block the delete).
Benefits: no orphan rows (child rows without a parent), and the database itself keeps data correct.

**Q. Write a trigger in MySQL.**

**ANS :**

```sql
CREATE TRIGGER orders_audit AFTER UPDATE ON orders
FOR EACH ROW
INSERT INTO order_audit(order_id, old_status, new_status, changed_at)
VALUES (OLD.id, OLD.status, NEW.status, NOW());
```
`OLD` = the row before the change. `NEW` = the row after.

**Q. Write a stored procedure in MySQL.**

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

**Q. What is the difference between CHAR and VARCHAR?**

**ANS :**

- `CHAR(n)`: fixed length, padded with spaces. Good for fixed-size values like country codes (`IN`, `US`).
- `VARCHAR(n)`: stores only the real length + 1–2 bytes. Use it for most text.
- `TEXT`: for long text. Can only have a prefix index.

**Q. What NULL mistakes are common in MySQL?**

**ANS :**

- `= NULL` never matches. Use `IS NULL`.
- `NOT IN` with a NULL returns nothing.
- `COUNT(col)` and `AVG` skip NULLs.
- A UNIQUE column can have many NULLs.
- `<=>` is MySQL's NULL-safe equal: `NULL <=> NULL` is true.

**Q. Create a many-to-many table in MySQL.**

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

**Q. How does MySQL replication work?**

**ANS :**

- The primary writes every change to the **binlog** (binary log). The replica reads it and applies the same changes.
- By default it is asynchronous, so the replica can be a little behind. **Semi-sync** waits until at least one replica has received the change. **GTID** gives every transaction an ID, which makes setup and failover easier.
- Setup in short: turn on binlog and set a unique `server-id` on the primary → create a replication user → copy the data to the replica → on the replica run `CHANGE REPLICATION SOURCE TO ...` and `START REPLICA`.

**Q. What is the rule for partitioning in MySQL?**

**ANS :** Types: RANGE, LIST, HASH, KEY. The partition column must be part of **every** unique key, including the primary key. Partitioning only helps queries that filter on the partition column.

**Q. How does full-text search work in MySQL? What are its limits?**

**ANS :**

`FULLTEXT INDEX (title, body)`, then `WHERE MATCH(title, body) AGAINST('database')`. Boolean mode allows `+must -exclude`.
Limits: very short words and common words (stopwords) are ignored, ranking is basic, and there's no typo matching. For serious search, use Elasticsearch, OpenSearch or Meilisearch.

**Q. How does MySQL follow ACID?**

**ANS :** Atomicity → undo log (for rollback). Consistency → constraints and foreign keys. Isolation → MVCC + locks. Durability → redo log saved on commit.

**Q. What other MySQL points should you know?**

**ANS :**

- MySQL's `utf8` is only 3 bytes, so emojis break. Always use `utf8mb4`.
- `ONLY_FULL_GROUP_BY`: selected nonaggregated columns must be grouped or functionally dependent on grouped columns (with supported exceptions).
- Upsert: `INSERT ... ON DUPLICATE KEY UPDATE` (PostgreSQL: `ON CONFLICT DO UPDATE`).
- Not in MySQL: `FULL OUTER JOIN`, `RETURNING`, `DISTINCT ON`.
- `DATETIME` (no time zone) vs `TIMESTAMP` (saved as UTC, ends in the year 2038).

---

**Q. What other index types does PostgreSQL have?**

**ANS :** Hash (only `=`), GIN (JSONB, arrays, full-text search), GiST (location, ranges), BRIN (huge tables in time order), partial index (`WHERE deleted_at IS NULL`).


**Q. What other PostgreSQL features are good to know?**

**ANS :** `RETURNING` (get back the changed rows), `FILTER` in aggregates, full-text search (`tsvector` + GIN), JSONB operators (`->`, `->>`, `@>`).


**Q. HNSW vs IVFFlat (pgvector)?**

**ANS :** HNSW: better results and fast, but uses more memory and takes longer to build. IVFFlat: builds faster, but you need data in the table before creating it.


**Q. Prisma `migrate dev` vs `migrate deploy`?**

**ANS :** `migrate dev` creates and runs migrations on your machine (it can reset the database). `migrate deploy` only runs existing migrations. Use it in production.


## Additional often-asked questions

**Q. What is a SAVEPOINT?**

**ANS :** A named point inside a transaction. ROLLBACK TO SAVEPOINT undoes changes after that point without rolling back the whole transaction.

**Q. What is a connection leak?**

**ANS :** A checked-out connection is never returned to the pool. Eventually the pool runs out of available connections. Release clients in finally.

**Q. What is a SARGable query?**

**ANS :** A query whose conditions allow efficient index searching, such as salary = 49000 instead of salary + 1000 = 50000.

**Q. JSON vs JSONB in PostgreSQL?**

**ANS :** JSON stores the original text. JSONB stores a parsed binary representation, supports efficient operators and GIN indexing, but does not preserve whitespace or key order.

**Q. CHAR vs VARCHAR vs TEXT in PostgreSQL?**

**ANS :** CHAR pads to a fixed length, VARCHAR can enforce a maximum length, and TEXT has no declared length limit. VARCHAR and TEXT generally have similar performance.

**Q. Soft delete vs hard delete?**

**ANS :** Soft delete marks a row as deleted, usually with deleted_at. Hard delete removes it. Soft deletes need consistent filtering and careful uniqueness rules.

**Q. Synchronous vs asynchronous replication?**

**ANS :** Synchronous replication waits for configured replica acknowledgement before confirming a commit. Asynchronous replication does not wait, so replicas may lag and recent commits may be lost during failover.

**Q. OLTP vs OLAP?**

**ANS :** OLTP handles frequent small transactions. OLAP handles analytical queries over large datasets, such as reports and aggregations.

**Q. What is PostgreSQL table bloat?**

**ANS :** Extra space caused by old row versions and unused space. VACUUM makes space reusable; rewriting a table can reclaim disk space but may require strong locks.

---

# ⚪ RARE (only if you have time)

**Q. Find customers who ordered on 3 days in a row. (gaps and islands)**

**ANS :**

```sql
-- PostgreSQL
WITH d AS (SELECT DISTINCT customer_id, created_at::date AS day FROM orders),
g AS (
  SELECT customer_id, day,
         day - ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY day)::int AS grp
  FROM d
)
SELECT DISTINCT customer_id FROM g GROUP BY customer_id, grp HAVING COUNT(*) >= 3;

-- MySQL 8
WITH d AS (SELECT DISTINCT customer_id, DATE(created_at) AS day FROM orders),
g AS (
  SELECT customer_id, day,
         DATE_SUB(day, INTERVAL ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY day) DAY) AS grp
  FROM d
)
SELECT DISTINCT customer_id FROM g GROUP BY customer_id, grp HAVING COUNT(*) >= 3;
```
Trick: for days in a row, "date minus row number" gives the same value, so they fall in one group.

**Q. What is BCNF and 4NF?**

**ANS :** BCNF: a stricter 3NF. Any column that decides another column must be a key. 4NF: don't keep two unrelated lists in one table. Example: a teacher's subjects and languages go in separate tables.

**Q. What is `FOR UPDATE SKIP LOCKED`?**

**ANS :** Lock rows, but skip rows that others have already locked. Used to build job queues, where many workers pick different jobs.

**Q. What are Redis Sentinel and Redis Cluster?**

**ANS :** Sentinel: watches the primary and switches to a replica if it fails. Cluster: splits data across many Redis servers (16384 slots).

**Q. How do you make a lock with Redis?**

**ANS :** `SET lock:key myvalue NX PX 30000`. It is set only if it doesn't exist, and expires after 30 seconds. Use a unique ownership token and atomically compare and delete it with Lua. Expiry alone does not guarantee exclusive access after a lease expires.

**Q. Redis vs Memcached?**

**ANS :** Redis has more data types, can save to disk, and supports replication and pub/sub. Memcached is a simple key-value cache only.

**Q. How do you stop double booking in a booking system?**

**ANS :** A UNIQUE constraint on `(room_id, date)`, or an exclusion constraint in PostgreSQL for time ranges that overlap.

---

## Self-test — you are ready when you can do these without notes

- [ ] Explain parameter binding, least privilege, pool exhaustion, idempotency and safe migrations.
- [ ] Run EXPLAIN ANALYZE on a realistic dataset and compare before/after plans.
- [ ] Practise transactions in two database sessions, including deadlock retries.
- [ ] Verify all CV examples against actual project code and measured results.

**🔴 Must know (pass all):**
- [ ] Write: second-highest salary, top 3 per department, customers with no orders, delete duplicates, last-item-in-stock — under 5 minutes each
- [ ] Tell your slow-query and Redis stories with your real numbers
- [ ] Answer all the "Questions from YOUR CV" out loud
- [ ] Explain MySQL vs PostgreSQL from your own experience
- [ ] Compare SQL syntax, data types, indexes, MVCC, locking, JSON and upsert in both databases
- [ ] Explain why index `(a, b)` doesn't help `WHERE b = ?`
- [ ] Explain ACID and the 4 isolation levels
- [ ] Explain and fix N+1; explain keyset pagination
- [ ] Draw an e-commerce schema in 3NF
- [ ] Answer "API slow at 10 million rows" step by step
- [ ] Explain PostgreSQL performance tuning, VACUUM, and how a write works
- [ ] Explain nested loop vs hash join vs merge join

**🟡 Often asked:**
- [ ] Write the running total and monthly change (LAG) queries
- [ ] Read an EXPLAIN output (PostgreSQL and MySQL) and say what is slow
- [ ] Explain MVCC and how to prevent deadlocks
- [ ] Explain replication vs partitioning vs sharding
- [ ] Explain view vs materialized view vs stored procedure vs trigger
- [ ] Explain a Redis rate limiter and cache stampede
- [ ] MySQL: InnoDB vs MyISAM, gap locks, write a trigger and a stored procedure
- [ ] MySQL: replication with binlog, backups and point-in-time recovery
