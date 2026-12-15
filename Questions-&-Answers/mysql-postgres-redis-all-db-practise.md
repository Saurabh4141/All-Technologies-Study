# MySQL, PostgreSQL & Redis – Practice Questions & Answers

Non-coding questions from the **Must know** and **Often asked** parts of
`Coding Round/mysql-postgres-redis-all-db-practise/DATABASE_INTERVIEW_PLAN.md`.
Questions already answered in `databases-sql-questions-answers.md` or
`postgres-questions-answers.md` are left out. The SQL coding queries stay in the plan file.

---

## Must know

---

##### 1. What is the difference between RANK, DENSE_RANK and ROW_NUMBER?

*(Not asked in a real interview yet · From: Database interview plan)*

==> If two employees have the same highest salary:

- `ROW_NUMBER()` → 1, 2, 3 (works like a serial number; gives a unique number to every employee).
- `RANK()` → 1, 1, 3 (employees with the same salary get the same rank, but skips the next number).
- `DENSE_RANK()` → 1, 1, 2 (employees with the same salary get the same rank, but does not skip any number).

**All Three Functions with the Same Data**

| Salary | ROW_NUMBER() | RANK() | DENSE_RANK() |
|---:|---:|---:|---:|
| 90000 | 1 | 1 | 1 |
| 80000 | 2 | 2 | 2 |
| 80000 | 3 | 2 | 2 |
| 70000 | 4 | 4 | 3 |
| 60000 | 5 | 5 | 4 |

**When to Use Them?**

- `ROW_NUMBER()` → When you need a unique serial number for every row.
- `RANK()` → When you need ranking like sports competitions.
- `DENSE_RANK()` → When you need the Nth-highest salary or ranking without skipping numbers.

---

##### 2. Why is `NOT IN` risky?

*(Not asked in a real interview yet · From: Database interview plan)*

==> If the subquery inside `NOT IN` returns a NULL, `NOT IN` returns **no rows at all**. Because `id <> NULL` is "unknown", not true. `NOT EXISTS` does not have this problem, so use it.

---

##### 3. Only 1 item is left in stock. Two users click "Buy" at the same time. How do you stop selling it twice?

*(Not asked in a real interview yet · From: Database interview plan)*

==>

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

##### 4. You tuned slow queries. Tell me about one.

*(From your CV · Database interview plan)*

==> Example of a good answer (Remote Workforce Suite):
> - **Problem:** In Remote Workforce Suite, the admin dashboard showed employee activity logs. The activity table grew to **[about 5 million]** rows, and the page started taking **[4–5 seconds]**.
> - **How I found it:** I turned on the MySQL slow query log and found the activity query. Then I ran `EXPLAIN` on it.
> - **What I saw:** `type: ALL`, so it was a full table scan. It also showed `Using filesort` because of `ORDER BY created_at`. In Laravel, the page also had an N+1 problem: one extra query for each employee's name.
> - **Fix:** I added a composite index on `(employee_id, created_at)`. Now the filter and the sort both use the index. I fixed the N+1 with `with('employee')` eager loading. I changed OFFSET pagination to keyset pagination ("give me rows older than the last one I saw").
> - **Result:** The page went from **[4–5 seconds]** to **[under 200 ms]**. I checked `EXPLAIN` again. It showed the index being used (`type: ref`) and no filesort.

Follow-up questions they may ask:
- **Why `employee_id` first in the index?** We filter on `employee_id` with `=`, and sort by `created_at`. Columns used with `=` go first. The column used for range or sort goes last.
- **Did inserts become slower?** A little, because every insert also updates the index. But this table is read much more than it is written, so it was worth it.
- **How did you verify?** I compared `EXPLAIN` before and after, and checked the response times in logs.

---

##### 5. Your CV says Redis caching reduced data-retrieval time by ~20% and latency by ~30%. How did you do it?

*(From your CV · Database interview plan)*

==> Example of a good answer (Remote Workforce Suite):
> - **Problem:** Many dashboard APIs read the same data again and again: employee list, company settings, device details. This data changes rarely, but MySQL was queried on every request.
> - **What I did:** I used the **cache-aside** pattern. The API first checks Redis. If the data is there, it returns it. If not, it reads from MySQL, saves the result in Redis with a TTL (expiry time) of **[5–10 minutes]**, and then returns it.
> - **Keeping data fresh:** When an admin updates an employee or a setting, the code deletes that Redis key. So the next request gets fresh data from MySQL.
> - **What I did NOT cache:** Live monitoring data. It changes every few seconds, so caching it would show old data.
> - **How I measured:** I compared API response times in the logs for **[one week before and one week after]**. Data-retrieval time went down about 20%, and average latency about 30%.

Follow-up questions they may ask:
- **What if the cache shows old data?** Delete the key on every update, and keep a short TTL as a safety net.
- **What if many requests come when a key expires?** This is called **cache stampede**. Fix: only one request rebuilds the cache (using a lock), or add a small random time to each TTL so keys don't all expire together.

---

##### 6. You worked with both MySQL and PostgreSQL. What is the difference?

*(From your CV · Database interview plan)*

==> Example of a good answer:
> "I used MySQL with Laravel from 2021 to 2023, and PostgreSQL with Node.js after that. The main differences I saw:"

| | MySQL (InnoDB) | PostgreSQL |
|---|---|---|
| Default isolation level | Repeatable Read | Read Committed |
| How rows are stored | Rows are stored in primary key order | Rows are stored in a heap (no fixed order); all indexes are separate |
| Old row versions | Kept in an undo log | Kept in the table itself, so VACUUM must clean them |
| Extra features | — | JSONB, `RETURNING`, partial indexes, extensions like **pgvector** |
| Auto IDs | AUTO_INCREMENT | SEQUENCE / IDENTITY |

> "I moved to PostgreSQL mainly because of pgvector. I could keep embeddings next to my normal tables for my AI features."

---

##### 7. Your title was "SQL Developer" in 2022. What did you do in that role?

*(From your CV · Database interview plan)*

==> Example of a good answer (**change it to what you really did**):
> "My main work was the database side of our products. I wrote complex report queries with joins, GROUP BY and subqueries. I created views and stored procedures for reports that were used again and again. I designed tables for new modules, and added indexes when queries became slow. I also wrote data-migration scripts when we changed table structures."

Be ready for follow-ups on **views, stored procedures and triggers** (see "Often asked" section below).

---

##### 8. Your CV says you designed normalized database schemas. Give an example.

*(From your CV · Database interview plan)*

==> Example of a good answer (RBAC — role-based access control — in your enterprise products / Gatehouse):
```
users(id, email, ...)
roles(id, name)                        -- admin, manager, employee
permissions(id, code)                  -- e.g. 'invoice.read'
user_roles(user_id, role_id)           -- PRIMARY KEY (user_id, role_id)
role_permissions(role_id, permission_id)
```
> "One user can have many roles, and one role can have many permissions. So I used two junction tables. No data is repeated, so it is in 3NF. To check a permission, I join `user_roles` → `role_permissions` → `permissions` where `code = ?`. This check runs on every request, so I cached each user's permissions in Redis and deleted the cache when their roles changed."

---

##### 9. In Autolink, how did you use pgvector?

*(From your CV · Database interview plan)*

==> Example of a good answer:
> "Autolink writes LinkedIn posts. It must not repeat the same idea again. So for every post, I create an **embedding** (a list of numbers that shows the meaning of the text) using OpenAI, and save it in a `vector(1536)` column in PostgreSQL.
> When a new draft is written, I search for the closest old posts:
> `SELECT id FROM posts ORDER BY embedding <=> $1 LIMIT 5;`
> `<=>` is cosine distance. If an old post is too close in meaning, the evaluator marks the draft as repeated.
> I added an **HNSW index** so this search stays fast as the number of posts grows."

Follow-up: **Why not a normal index?** A normal B-tree index sorts one value. A vector has 1536 numbers and can't be sorted like that. So we need a special "approximate nearest neighbour" index like HNSW. It is very fast, but it may sometimes miss the exact closest result.

---

##### 10. You used Prisma in Autolink. Did you face any problems?

*(From your CV · Database interview plan)*

==> Example of a good answer:
> - "Prisma doesn't support the pgvector column type directly. I marked it as `Unsupported("vector(1536)")` in the schema and wrote vector searches with `$queryRaw`."
> - "I watched out for N+1 queries. I used `include` or `select` to load related data without a query per row, not inside a loop."
> - "`$queryRaw` with a template string is safe because values are sent as parameters. I never used `$queryRawUnsafe` with user input, because that can cause SQL injection."

---

##### 11. In Gatehouse, how did you store login sessions and do "sign out everywhere"?

*(From your CV · Database interview plan)*

==> Example of a good answer:
> "I had a `sessions` table: `(id, user_id, created_at, expires_at, revoked_at)` with an index on `user_id`. 'Sign out everywhere' sets `revoked_at` on all sessions of that user, and every app checks this. Refresh tokens are stored as a **hash**, never as plain text. So even if the database leaks, the tokens can't be used.
> Audit logs (logins, access decisions, MFA events) go in an `audit_logs` table with an index on `(user_id, created_at)`. This table keeps growing, so the plan is to partition it by month and archive old months."

---

##### 12. In Talksy, how did you store chat history and long-term memory?

*(From your CV · Database interview plan)*

==> Example of a good answer:
> - "`messages(id, conversation_id, role, content, created_at)` with an index on `(conversation_id, created_at)`. That makes loading the latest messages of one chat fast."
> - "After 50 messages, older history is compressed into a summary saved in a `summaries` table. So we don't send the full history to the AI every time. This keeps replies fast and the API cost low."
> - "Long-term memory facts (likes, preferences) are saved in a separate table per user. Before saving a new fact, I check if the same fact already exists, so there are no duplicates."

---

##### 13. In AutoBlogger, every platform has its own daily posting limit. How did you check the limit?

*(From your CV · Database interview plan)*

==> Example of a good answer (one simple way — **match it to how you really built it**):
> "Every published post is saved with its `platform` and `published_at`. Before posting, I count today's posts for that platform:
> `SELECT COUNT(*) FROM posts WHERE platform = ? AND published_at >= CURDATE();`
> There's an index on `(platform, published_at)` so this count is fast. If the count has reached that platform's limit, the post waits for the next day."

---

##### 14. In what order does SQL run a query?

*(Not asked in a real interview yet · From: Database interview plan)*

==> FROM/JOIN → WHERE → GROUP BY → HAVING → SELECT → DISTINCT → ORDER BY → LIMIT. That's why you can't use a SELECT alias inside WHERE: WHERE runs before SELECT.

---

##### 15. What is the difference between WHERE and HAVING?

*(Not asked in a real interview yet · From: Database interview plan)*

==> WHERE filters rows **before** grouping. HAVING filters groups **after** grouping. Example: `HAVING COUNT(*) > 5`.

---

##### 16. What is the difference between DELETE, TRUNCATE and DROP?

*(Not asked in a real interview yet · From: Database interview plan)*

==> - `DELETE`: removes rows. You can use WHERE. Slow on big tables. Triggers run.
- `TRUNCATE`: removes all rows very fast. No WHERE.
- `DROP`: removes the whole table, structure and all.

---

##### 17. What is the difference between UNION and UNION ALL?

*(Not asked in a real interview yet · From: Database interview plan)*

==> `UNION` removes duplicate rows, so it is slower. `UNION ALL` keeps all rows and is faster. Use `UNION ALL` when duplicates can't happen or are fine.

---

##### 18. Explain the types of joins. (example: employees and departments)

*(Not asked in a real interview yet · From: Database interview plan)*

==> - **INNER JOIN:** only rows that match in both tables → employees who have a department.
- **LEFT JOIN:** all rows from the left table, plus matches from the right (NULL if no match) → all employees.
- **RIGHT JOIN:** all rows from the right table → all departments, even empty ones.
- **FULL OUTER JOIN:** all rows from both sides. MySQL doesn't have it, so use LEFT JOIN UNION ALL with unmatched rows from the right side only, to preserve duplicates.
- **SELF JOIN:** a table joined with itself → employee and their manager.
- **CROSS JOIN:** every row matched with every row → sizes × colours.

---

##### 19. What is the difference between primary key, unique key and foreign key?

*(Not asked in a real interview yet · From: Database interview plan)*

==> - **Primary key:** unique and never NULL. Only one per table.
- **Unique key:** values must be unique, but NULL is allowed.
- **Foreign key:** points to a row in another table. `ON DELETE CASCADE` deletes child rows too. `SET NULL` sets them to NULL. `RESTRICT` blocks the delete.

---

##### 20. How does SQL handle NULL?

*(Not asked in a real interview yet · From: Database interview plan)*

==> - `NULL = NULL` is not true, it is "unknown". So always use `IS NULL` / `IS NOT NULL`.
- `COUNT(*)` counts all rows. `COUNT(col)` skips NULLs.
- `NULL + 1` is NULL. Use `COALESCE(col, 0)` to give a default value.

---

##### 21. What are the main differences between MySQL and PostgreSQL?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Both are open-source relational databases that support SQL, ACID transactions, indexes, joins, CTEs and window functions.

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

---

##### 22. What are the common SQL syntax differences?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Most basic SQL queries are the same. These are common differences:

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

---

##### 23. What are the data type differences?

*(Not asked in a real interview yet · From: Database interview plan)*

==>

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

---

##### 24. How are indexes different in MySQL and PostgreSQL?

*(Not asked in a real interview yet · From: Database interview plan)*

==> - **MySQL:** InnoDB stores table rows in the clustered primary key index. Secondary indexes store the primary key value. It supports B-tree, FULLTEXT, SPATIAL, prefix and functional indexes.
- **PostgreSQL:** Table rows are stored separately from indexes. Indexes point to row locations. It supports B-tree, Hash, GIN, GiST, SP-GiST, BRIN, partial and expression indexes.
- Both support composite and unique indexes. PostgreSQL also supports INCLUDE columns for covering indexes; index-only scans may still need heap visibility checks.

---

##### 25. How does MVCC differ between MySQL and PostgreSQL?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Both use MVCC to let transactions read consistent versions of data without normally blocking writers.

- **MySQL:** Keeps older row versions in undo logs. A background purge process removes versions that are no longer needed.
- **PostgreSQL:** Creates new row versions in the table itself. VACUUM makes space from obsolete versions reusable.

---

##### 26. How do isolation levels and locking differ?

*(Not asked in a real interview yet · From: Database interview plan)*

==> MySQL defaults to Repeatable Read, while PostgreSQL defaults to Read Committed. Both support row locks, table locks and `SELECT ... FOR UPDATE`.

- InnoDB can use gap and next-key locks for range locking reads under Repeatable Read to prevent inserts into locked ranges.
- PostgreSQL uses snapshot-based isolation and Serializable Snapshot Isolation at Serializable level. It may abort a transaction to prevent serialization anomalies, so the application must retry.
- PostgreSQL treats Read Uncommitted as Read Committed.

---

##### 27. What is the difference between MySQL JSON and PostgreSQL JSONB?

*(Not asked in a real interview yet · From: Database interview plan)*

==> MySQL JSON stores validated JSON in an optimized binary format. PostgreSQL JSON preserves the original text, while JSONB stores a parsed binary representation that supports efficient querying and GIN indexing. MySQL can index extracted JSON values using generated columns or functional indexes, and supports multi-valued indexes for suitable JSON arrays.

---

##### 28. How does case sensitivity differ?

*(Not asked in a real interview yet · From: Database interview plan)*

==> MySQL string comparisons depend on the column collation; many default collations are case-insensitive. PostgreSQL LIKE is normally case-sensitive and ILIKE supports case-insensitive matching. PostgreSQL folds unquoted identifiers to lowercase. MySQL table-name case sensitivity depends on the operating system and configuration.

---

##### 29. How do stored procedures and functions differ?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Both support stored procedures, functions and triggers. MySQL uses its stored-program SQL syntax. PostgreSQL supports SQL, PL/pgSQL and other installed procedural languages. Both use CALL for procedures and SELECT for functions that can be called in SQL. Transaction control inside routines has engine-specific restrictions.

---

##### 30. How do you perform an upsert in MySQL and PostgreSQL?

*(Not asked in a real interview yet · From: Database interview plan)*

==> An upsert inserts a row if it does not exist, or updates it if a unique-key conflict occurs. Assume email has a UNIQUE constraint.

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

---

##### 31. When should you choose MySQL or PostgreSQL?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Both are good for production applications. Choose based on application requirements, existing infrastructure and team experience.

- **MySQL:** A good choice for existing MySQL applications, standard transactional workloads and teams familiar with its ecosystem.
- **PostgreSQL:** A good choice when you need advanced SQL, complex data types, partial indexes, JSONB queries or extensions like pgvector for AI applications.

Neither database is always faster. Performance depends on the workload, schema, indexes, configuration and hardware.

---

##### 32. If indexes make reads fast, why not index every column?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Indexes require maintenance when rows are inserted, deleted or updated. Not every UPDATE changes every index; PostgreSQL can sometimes use HOT updates to avoid new index entries. So too many indexes make writes slow and use more disk space. Only index columns used in WHERE, JOIN and ORDER BY.

---

##### 33. What is a composite index? Does the column order matter?

*(Not asked in a real interview yet · From: Database interview plan)*

==> A composite index is a **single index created on two or more columns**, like `(a, b)`.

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

---

##### 34. Which index would you create for this query: `WHERE customer_id = ? AND status = ? ORDER BY created_at DESC`?

*(Not asked in a real interview yet · From: Database interview plan)*

==> I would create a **composite index** on `(customer_id, status, created_at DESC)`.

CREATE INDEX idx_orders ON orders(customer_id, status, created_at DESC);

**Why this order?**

- `customer_id` — filters records by customer.
- `status` — filters records by status.
- `created_at DESC` — returns matching records in descending order without additional sorting.

**General rule:** Place equality filter columns first, followed by the sorting column.

Since both `customer_id` and `status` use equality conditions, their positions can also be swapped for this particular query. Choose their order based on other frequently executed queries.

---

##### 35. When and Why does the database ignore an existing index?

*(Not asked in a real interview yet · From: Database interview plan)*

==> - **Function on an indexed column:** `WHERE LOWER(email) = ?`
- **Leading wildcard:** `WHERE name LIKE '%abc'`
- **Data type mismatch:** Comparing columns and values of different data types may cause implicit type conversion.
- **Low cardinality:** The column has very few distinct values, like `true/false`.
- **Small table:** Scanning the entire table may be faster than using an index.
- **Too many matching rows:** When the query returns a large percentage of the table.
- **Leftmost prefix rule:** Searching only column `b` when the composite index is `(a, b)` may be inefficient.
- **Arithmetic operations:** `WHERE salary + 1000 = 50000` instead of `WHERE salary = 49000`.

**Note:** Creating an index does not guarantee that the database will use it. The query optimizer chooses the execution plan with the lowest estimated cost.

---

##### 36. What is a covering index?

*(Not asked in a real interview yet · From: Database interview plan)*

==> An index that has all the columns the query needs. The database may answer the query from the index alone. PostgreSQL may still check the table for row visibility. In PostgreSQL: `CREATE INDEX ... (a) INCLUDE (b)`.

---

##### 37. What is a transaction?

*(Not asked in a real interview yet · From: Database interview plan)*

==> A transaction is a group of database operations executed as a single unit. Either all operations succeed or none of them are applied.

**Example:** Transferring money from account A to account B.

- Deduct money from account A.
- Add money to account B.
- If both operations succeed, save the changes (COMMIT).
- If any operation fails, undo all the changes (ROLLBACK).

A transaction helps maintain data consistency and integrity.

---

##### 38. What is ACID?

*(Not asked in a real interview yet · From: Database interview plan)*

==> ACID is a set of four properties that ensure database transactions are safe, reliable, and consistent.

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

---

##### 39. What problems can happen when transactions run at the same time?

*(Not asked in a real interview yet · From: Database interview plan)*

==> When multiple transactions access or modify the same data simultaneously, the following problems can occur:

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

---

##### 40. What is optimistic and pessimistic locking?

*(Not asked in a real interview yet · From: Database interview plan)*

==> - **Pessimistic:** lock the row first (`SELECT ... FOR UPDATE`), then update. Others wait. Good when conflicts happen often.
- **Optimistic:** do not lock the row in advance. The UPDATE itself still takes a lock. Keep a `version` column. Update only `WHERE id = ? AND version = ?`. If 0 rows change, someone else changed it first, so try again. Good when conflicts are rare.

---

##### 41. Why is OFFSET pagination slow on big tables? What is better?

*(Not asked in a real interview yet · From: Database interview plan)*

==> `OFFSET 100000` still reads 100,000 rows and throws them away. **Keyset pagination** jumps straight to the right place using the last row you saw:
```sql
SELECT * FROM orders
WHERE (created_at, id) < ($1, $2)
ORDER BY created_at DESC, id DESC
LIMIT 20;
```

---

##### 42. What is normalization? Explain 1NF, 2NF and 3NF.

*(Not asked in a real interview yet · From: Database interview plan)*

==> Normalization is the process of organizing database tables to reduce duplicate data, avoid data inconsistencies, and improve data integrity.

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

---

##### 43. When would you denormalize?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Denormalization is the process of intentionally storing duplicate or precomputed data to improve read performance and reduce the need for JOIN operations.

We use denormalization when:

- Read operations are much more frequent than write operations.
- Multiple JOINs are slowing down queries.
- Reports and dashboards require faster data retrieval.
- Frequently calculated values need to be stored instead of calculated repeatedly.

**Example:**

In a normalized database, the `employees` table stores only `dept_id`. To get the department name, we need to JOIN the `departments` table.

In a denormalized database, we store both `dept_id` and `dept_name` in the `employees` table to avoid the JOIN.

---

##### 44. How do you make a many-to-many relationship?

*(Not asked in a real interview yet · From: Database interview plan)*

==> A many-to-many relationship is created using a third table called a **junction table** (also known as a bridge or mapping table).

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

---

##### 45. Design the database for an e-commerce website.

*(Not asked in a real interview yet · From: Database interview plan)*

==>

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

##### 46. Why is Redis so fast?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Data is in RAM, not on disk. It runs commands one at a time (single-threaded), so no locks are needed. And its data structures are simple.

---

##### 47. What data types does Redis have?

*(Not asked in a real interview yet · From: Database interview plan)*

==> String, hash (like an object), list, set, sorted set (good for leaderboards), stream.

---

##### 48. An API became slow after the table grew to 10 million rows. What will you do?

*(Not asked in a real interview yet · From: Database interview plan)*

==> 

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

##### 49. Define Concurrency?

*(Not asked in a real interview yet · From: Database interview plan)*

==>

**Concurrency** is the ability of a database to handle multiple transactions at the same time while maintaining data consistency and integrity.

MySQL (InnoDB) and PostgreSQL manage concurrency using:

- MVCC (Multi-Version Concurrency Control)
- Locks
- Transaction isolation levels

**Example:** Multiple users can read or update database records at the same time without causing incorrect data.

---

##### 50. What is MVCC?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Multi-Version Concurrency Control. When a row is updated, the database keeps the old version and creates a new one. Each transaction sees a "snapshot" of the data. So **ordinary snapshot reads generally do not block writes, and writes generally do not block ordinary reads.** Locking reads and conflicting writes can block. In PostgreSQL, VACUUM later cleans the old versions.

---

##### 51. What is a deadlock? How do you prevent it?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Transaction A locks row 1 and waits for row 2. Transaction B locks row 2 and waits for row 1. Both wait forever. The database finds this and cancels one of them.
Prevent it: always lock rows in the same order, keep transactions short, and retry when a deadlock error comes.

---

##### 52. Two requests update the same wallet balance at the same time. How do you keep it correct?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Do the check and the update in one statement:
`UPDATE accounts SET balance = balance - 100 WHERE id = ? AND balance >= 100;`
Or lock the row first with `SELECT ... FOR UPDATE`, or use a version column (optimistic locking).

---

##### 53. What is connection pooling and why do you need it?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Opening a new database connection is slow, and PostgreSQL allows only a limited number of them. A pool keeps some connections open and reuses them. In Node.js: `pg.Pool`. In front of the database: PgBouncer.

---

##### 54. What is the difference between partitioning and sharding?

*(Not asked in a real interview yet · From: Database interview plan)*

==> - **Partitioning:** split one big table into smaller parts **inside the same database**. Example: one part per month.
- **Sharding:** split data across **different database servers**. Example: users 1–1M on server A, the rest on server B. Harder, because joins and transactions across servers are difficult.

---

##### 55. What problems can a cache have?

*(Not asked in a real interview yet · From: Database interview plan)*

==> - **Stampede:** a popular key expires and many requests hit the DB together. Fix: let only one request rebuild it (lock).
- **Avalanche:** many keys expire at the same time. Fix: add a small random time to each TTL.
- **Penetration:** requests for data that doesn't exist always go to the DB. Fix: cache the "not found" result too, for a short time.

---

##### 56. How do you stop SQL injection?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Use parameter binding explicitly for raw SQL; ORM query builders generally bind values. In `pg`, use placeholders such as `$1` and a separate values array. Allowlist dynamic identifiers. Never join user input into a SQL string. `$queryRawUnsafe` and `DB::raw` with user input are dangerous.

---

##### 57. What is a CTE? How is it different from a subquery?

*(Not asked in a real interview yet · From: Database interview plan)*

==> A CTE is a named query defined using WITH and used within one statement. It improves readability and can be recursive. A subquery is nested inside another query. Neither is automatically faster; check the execution plan.

---

##### 58. What is a correlated subquery?

*(Not asked in a real interview yet · From: Database interview plan)*

==> A subquery that refers to a column from the outer query. It may be evaluated for each outer row, although the optimizer can sometimes rewrite it.

---

##### 59. EXISTS vs IN?

*(Not asked in a real interview yet · From: Database interview plan)*

==> EXISTS checks whether a matching row exists. IN checks whether a value belongs to a list or query result. Performance depends on the plan; NOT EXISTS avoids the NULL trap of NOT IN.

---

##### 60. What is autocommit?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Each statement runs in its own transaction unless an explicit transaction is started. Use BEGIN and COMMIT for multiple dependent operations.

---

##### 61. Row-level vs table-level locking?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Row locks protect specific rows; table locks affect operations on the table. Row locks usually allow more concurrency. The exact conflicts depend on the lock mode.

---

##### 62. What happens when a connection pool is exhausted?

*(Not asked in a real interview yet · From: Database interview plan)*

==> New requests wait for a free connection or fail when a timeout is reached. Keep transactions short, release clients in finally, monitor waiting requests and size pools across all app instances.

---

##### 63. What is cardinality and selectivity?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Column cardinality is the number of distinct values. Predicate selectivity describes the fraction of rows matching a condition. A condition matching few rows often benefits from an index.

---

##### 64. How do you secure a database?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Use separate application and migration roles, least-privilege GRANT/REVOKE, parameterized SQL, TLS, private network access and secure secrets. PostgreSQL row-level security can restrict which rows a role can access.

---

##### 65. What is an upsert?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Insert a row or update an existing row when a unique-key conflict occurs. PostgreSQL uses ON CONFLICT DO UPDATE; MySQL uses ON DUPLICATE KEY UPDATE.

---

##### 66. How do you implement idempotency using a database?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Store a unique request key and its result. Use a unique constraint and a transaction to prevent duplicate processing of the same operation. For external side effects, use provider idempotency keys or an outbox pattern.

---

##### 67. How do you handle production migrations?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Test on staging, use backward-compatible changes, deploy in stages, backfill in batches, monitor locks and keep a recovery plan. Avoid long blocking DDL during peak traffic.

---

## Often asked

---

##### 68. Reports are making the main database slow. What will you do?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Run reports on a read replica, use a materialized view or summary table, or move reports to a separate reporting database.

---

##### 69. What is a view? What is a materialized view?

*(Not asked in a real interview yet · From: Database interview plan)*

==> - **View:** a saved query. It stores no data and runs every time you use it. Good for making a complex query easy to use, and for hiding some columns.
- **Materialized view:** saves the result like a table. Very fast to read, but you must refresh it (`REFRESH MATERIALIZED VIEW`). Good for dashboards. MySQL doesn't have it, so use a summary table updated by a scheduled job.

---

##### 70. What is the difference between a stored procedure and a function?

*(Not asked in a real interview yet · From: Database interview plan)*

==> - **Procedure:** run with `CALL`. Can do many steps and can COMMIT inside (PostgreSQL).
- **Function:** returns a value. Can be used inside a query, like `SELECT my_func(x)`.

---

##### 71. What are the pros and cons of stored procedures?

*(Not asked in a real interview yet · From: Database interview plan)*

==> - Pros: fewer trips between the app and the DB, logic stays close to the data.
- Cons: hard to test, version and debug. Ties you to one database. Business logic gets split between the app and the DB.
- Use them for heavy data work, not for business rules.

---

##### 72. What is a trigger? When would you use one?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Code that runs automatically on INSERT, UPDATE or DELETE. Good for audit logs and auto-setting `updated_at`. Be careful: the logic is hidden, writes become slower, and it is hard to debug.

---

##### 73. Should logic go in the database or in the app?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Data rules (NOT NULL, UNIQUE, foreign keys, CHECK) → in the database. Business rules → in the app, where they are easy to test and change.

---

##### 74. How do you build a rate limiter with Redis?

*(Not asked in a real interview yet · From: Database interview plan)*

==> For each user, `INCR key` on every request. On the first hit, `EXPIRE key 60`. If the count goes over the limit (say 100) within 60 seconds, block the request. Use a Lua script to make increment and initial expiry atomic; otherwise a crash between commands can leave a key without expiry.

---

##### 75. What happens when Redis memory is full?

*(Not asked in a real interview yet · From: Database interview plan)*

==> It follows the configured eviction policy. With `noeviction`, writes requiring more memory fail; `allkeys-lru` evicts approximately least recently used keys.

---

##### 76. Does Redis lose data on restart?

*(Not asked in a real interview yet · From: Database interview plan)*

==> It depends on persistence settings. Without persistence, data is lost on restart. **RDB** saves a snapshot every few minutes. **AOF** logs every write, so it is safer but bigger.

---

##### 77. Store sessions in the database or in Redis?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Redis: very fast, and keys expire automatically. Database: never lost, easy to search and audit. Many apps use Redis for speed and the DB for important login records.

---

##### 78. How do Socket.IO events reach users on different servers?

*(Not asked in a real interview yet · From: Database interview plan)*

==> With the **Redis adapter**. It uses Redis pub/sub, so an event sent on server A also reaches users connected to server B. This ties to your WebSockets work.

---

##### 79. Why is `KEYS *` dangerous in production?

*(Not asked in a real interview yet · From: Database interview plan)*

==> It scans all keys at once and blocks Redis. Use `SCAN`, which goes in small steps.

---

##### 80. How do you run a transaction in Prisma?

*(Not asked in a real interview yet · From: Database interview plan)*

==> `prisma.$transaction([a, b])` for a simple batch, or `prisma.$transaction(async (tx) => { ... })` when steps depend on each other. Keep it short.

---

##### 81. How many PrismaClient objects should an app have?

*(Not asked in a real interview yet · From: Database interview plan)*

==> One for the whole app, not one per request. Each client opens its own connection pool.

---

##### 82. In Laravel, how do you work with millions of rows without running out of memory?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Use `chunk()`, `lazy()` or `cursor()` instead of `get()`. They load rows in small batches.

---

##### 83. How do you lock a row in Laravel?

*(Not asked in a real interview yet · From: Database interview plan)*

==> `DB::transaction(function () { ... ->lockForUpdate()->first(); ... });`

---

##### 84. What is an embedding?

*(Not asked in a real interview yet · From: Database interview plan)*

==> A list of numbers that shows the meaning of a text. Texts with similar meaning get similar numbers. The list length depends on the model, e.g. 1536.

---

##### 85. Which distance do you use to compare vectors?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Usually **cosine distance** (`<=>`) for text. It checks if two vectors point in the same direction. Others: L2 distance (`<->`) and inner product (`<#>`).

---

##### 86. pgvector or a separate vector database (Pinecone, Qdrant)?

*(Not asked in a real interview yet · From: Database interview plan)*

==> pgvector keeps vectors next to your normal data. You can join, use transactions, and run only one system. A separate vector DB is better when you have a very large number of vectors.

---

##### 87. Which data type would you use for money and for time?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Money: `NUMERIC(12,2)`, never FLOAT, because FLOAT gives rounding errors. Time: `TIMESTAMPTZ` (PostgreSQL), stored in UTC.

---

##### 88. How do you add a NOT NULL column to a table with 50 million rows without downtime?

*(Not asked in a real interview yet · From: Database interview plan)*

==>

1. Add the column as nullable.
2. Fill it in small batches.
3. Ensure new writes supply the value. In PostgreSQL, add a CHECK (column IS NOT NULL) NOT VALID constraint, validate it separately, then SET NOT NULL and remove the redundant check. This avoids a full scan during the final step on supported versions, but brief strong locks are still needed.
For indexes, use `CREATE INDEX CONCURRENTLY` (PostgreSQL), which allows normal writes but still takes locks and cannot run inside a transaction block.

---

##### 89. What is the difference between InnoDB and MyISAM?

*(Not asked in a real interview yet · From: Database interview plan)*

==>

| | InnoDB (default) | MyISAM (old) |
|---|---|---|
| Transactions | Yes | No |
| Locking | Locks only the rows it needs | Locks the whole table |
| Foreign keys | Yes | No |
| Crash recovery | Yes | Poor |
| Use today | Always | Almost never |

---

##### 90. What types of indexes does MySQL have?

*(Not asked in a real interview yet · From: Database interview plan)*

==> - **PRIMARY:** the clustered index. The table is stored in this order.
- **Secondary:** points to the primary key. So keep primary keys small.
- **UNIQUE**, **composite**, **FULLTEXT**, **prefix** (index only the first part of a long string: `INDEX(email(20))`), **SPATIAL**.
- MySQL 8 adds descending, invisible (test removing an index safely) and functional indexes.

---

##### 91. Why is a random UUID primary key slow in MySQL?

*(Not asked in a real interview yet · From: Database interview plan)*

==> InnoDB stores rows in primary key order. Random UUIDs put new rows in random places, so pages keep splitting and inserts get slow. Use AUTO_INCREMENT or ordered UUIDs (UUIDv7).

---

##### 92. How do you use transactions in MySQL and keep data correct?

*(Not asked in a real interview yet · From: Database interview plan)*

==>

```sql
START TRANSACTION;
UPDATE accounts SET balance = balance - 500 WHERE id = 1;
UPDATE accounts SET balance = balance + 500 WHERE id = 2;
COMMIT;   -- or ROLLBACK if something fails
```
Data also stays correct with foreign keys, UNIQUE / NOT NULL / CHECK constraints, `SELECT ... FOR UPDATE`, and `SAVEPOINT` (undo only part of a transaction). InnoDB supports transactions; MyISAM does not.

---

##### 93. How does MySQL handle locking? What problems come with high traffic?

*(Not asked in a real interview yet · From: Database interview plan)*

==> - InnoDB locks **rows**. `FOR SHARE` = others can read, not change. `FOR UPDATE` = others must wait.
- In Repeatable Read, InnoDB also uses **gap locks**: it locks the empty space between rows, so no one can insert a new row there. This can block inserts unexpectedly.
- **If the WHERE column has no index, InnoDB locks every row it scans.** So always index the columns in UPDATE/DELETE WHERE clauses.
- High-traffic problems: deadlocks, lock wait timeouts (default 50 seconds), "hot rows" (one row that everyone updates, like a counter), long transactions holding locks.
- Check with `SHOW ENGINE INNODB STATUS` (shows the last deadlock).
- Fix: short transactions, same lock order, retry on deadlock, indexes on WHERE columns.

---

##### 94. JOIN or subquery — which is faster?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Often the same, because MySQL 8 rewrites many subqueries into joins. But a **correlated subquery** (one that runs once for each outer row) can be very slow on big tables. Rewrite it as a JOIN. Always check with `EXPLAIN`.

---

##### 95. How does MySQL handle foreign keys?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Only in InnoDB. The column needs an index (MySQL adds one if missing). Options: `ON DELETE CASCADE`, `SET NULL`, `RESTRICT` (default: block the delete).
Benefits: no orphan rows (child rows without a parent), and the database itself keeps data correct.

---

##### 96. What is the difference between CHAR and VARCHAR?

*(Not asked in a real interview yet · From: Database interview plan)*

==> - `CHAR(n)`: fixed length, padded with spaces. Good for fixed-size values like country codes (`IN`, `US`).
- `VARCHAR(n)`: stores only the real length + 1–2 bytes. Use it for most text.
- `TEXT`: for long text. Can only have a prefix index.

---

##### 97. What NULL mistakes are common in MySQL?

*(Not asked in a real interview yet · From: Database interview plan)*

==> - `= NULL` never matches. Use `IS NULL`.
- `NOT IN` with a NULL returns nothing.
- `COUNT(col)` and `AVG` skip NULLs.
- A UNIQUE column can have many NULLs.
- `<=>` is MySQL's NULL-safe equal: `NULL <=> NULL` is true.

---

##### 98. How does MySQL replication work?

*(Not asked in a real interview yet · From: Database interview plan)*

==> - The primary writes every change to the **binlog** (binary log). The replica reads it and applies the same changes.
- By default it is asynchronous, so the replica can be a little behind. **Semi-sync** waits until at least one replica has received the change. **GTID** gives every transaction an ID, which makes setup and failover easier.
- Setup in short: turn on binlog and set a unique `server-id` on the primary → create a replication user → copy the data to the replica → on the replica run `CHANGE REPLICATION SOURCE TO ...` and `START REPLICA`.

---

##### 99. What is the rule for partitioning in MySQL?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Types: RANGE, LIST, HASH, KEY. The partition column must be part of **every** unique key, including the primary key. Partitioning only helps queries that filter on the partition column.

---

##### 100. How does full-text search work in MySQL? What are its limits?

*(Not asked in a real interview yet · From: Database interview plan)*

==> `FULLTEXT INDEX (title, body)`, then `WHERE MATCH(title, body) AGAINST('database')`. Boolean mode allows `+must -exclude`.
Limits: very short words and common words (stopwords) are ignored, ranking is basic, and there's no typo matching. For serious search, use Elasticsearch, OpenSearch or Meilisearch.

---

##### 101. How does MySQL follow ACID?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Atomicity → undo log (for rollback). Consistency → constraints and foreign keys. Isolation → MVCC + locks. Durability → redo log saved on commit.

---

##### 102. What other MySQL points should you know?

*(Not asked in a real interview yet · From: Database interview plan)*

==> - MySQL's `utf8` is only 3 bytes, so emojis break. Always use `utf8mb4`.
- `ONLY_FULL_GROUP_BY`: selected nonaggregated columns must be grouped or functionally dependent on grouped columns (with supported exceptions).
- Upsert: `INSERT ... ON DUPLICATE KEY UPDATE` (PostgreSQL: `ON CONFLICT DO UPDATE`).
- Not in MySQL: `FULL OUTER JOIN`, `RETURNING`, `DISTINCT ON`.
- `DATETIME` (no time zone) vs `TIMESTAMP` (saved as UTC, ends in the year 2038).

---

##### 103. What other index types does PostgreSQL have?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Hash (only `=`), GIN (JSONB, arrays, full-text search), GiST (location, ranges), BRIN (huge tables in time order), partial index (`WHERE deleted_at IS NULL`).

---

##### 104. What other PostgreSQL features are good to know?

*(Not asked in a real interview yet · From: Database interview plan)*

==> `RETURNING` (get back the changed rows), `FILTER` in aggregates, full-text search (`tsvector` + GIN), JSONB operators (`->`, `->>`, `@>`).

---

##### 105. HNSW vs IVFFlat (pgvector)?

*(Not asked in a real interview yet · From: Database interview plan)*

==> HNSW: better results and fast, but uses more memory and takes longer to build. IVFFlat: builds faster, but you need data in the table before creating it.

---

##### 106. Prisma `migrate dev` vs `migrate deploy`?

*(Not asked in a real interview yet · From: Database interview plan)*

==> `migrate dev` creates and runs migrations on your machine (it can reset the database). `migrate deploy` only runs existing migrations. Use it in production.

---

##### 107. What is a SAVEPOINT?

*(Not asked in a real interview yet · From: Database interview plan)*

==> A named point inside a transaction. ROLLBACK TO SAVEPOINT undoes changes after that point without rolling back the whole transaction.

---

##### 108. What is a connection leak?

*(Not asked in a real interview yet · From: Database interview plan)*

==> A checked-out connection is never returned to the pool. Eventually the pool runs out of available connections. Release clients in finally.

---

##### 109. What is a SARGable query?

*(Not asked in a real interview yet · From: Database interview plan)*

==> A query whose conditions allow efficient index searching, such as salary = 49000 instead of salary + 1000 = 50000.

---

##### 110. JSON vs JSONB in PostgreSQL?

*(Not asked in a real interview yet · From: Database interview plan)*

==> JSON stores the original text. JSONB stores a parsed binary representation, supports efficient operators and GIN indexing, but does not preserve whitespace or key order.

---

##### 111. CHAR vs VARCHAR vs TEXT in PostgreSQL?

*(Not asked in a real interview yet · From: Database interview plan)*

==> CHAR pads to a fixed length, VARCHAR can enforce a maximum length, and TEXT has no declared length limit. VARCHAR and TEXT generally have similar performance.

---

##### 112. Soft delete vs hard delete?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Soft delete marks a row as deleted, usually with deleted_at. Hard delete removes it. Soft deletes need consistent filtering and careful uniqueness rules.

---

##### 113. Synchronous vs asynchronous replication?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Synchronous replication waits for configured replica acknowledgement before confirming a commit. Asynchronous replication does not wait, so replicas may lag and recent commits may be lost during failover.

---

##### 114. OLTP vs OLAP?

*(Not asked in a real interview yet · From: Database interview plan)*

==> OLTP handles frequent small transactions. OLAP handles analytical queries over large datasets, such as reports and aggregations.

---

##### 115. What is PostgreSQL table bloat?

*(Not asked in a real interview yet · From: Database interview plan)*

==> Extra space caused by old row versions and unused space. VACUUM makes space reusable; rewriting a table can reclaim disk space but may require strong locks.
