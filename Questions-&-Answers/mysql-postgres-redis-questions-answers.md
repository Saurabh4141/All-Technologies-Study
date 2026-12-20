# MySQL, PostgreSQL & Redis — Technical Interview Plan

For backend developers with 5–6 years of experience. Theory and practical situations only. No coding exercises.

- 🔴 Must know — prepare these first.
- 🟡 Often asked — prepare these next.

Priorities are study recommendations, not measured interview frequencies.

---

## Must know

### SQL fundamentals

##### 1. What is the difference between primary key, unique key and foreign key?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**Primary key:** Uniquely identifies each row and cannot be NULL. A table has only one primary key, but it can contain multiple columns.

**Unique key:** Prevents duplicate values. NULL is normally allowed.

**Foreign key:** Ensures that the referenced record exists. A table can have multiple unique and foreign keys.

**Example:**

```
users: id = primary key, email = unique key
orders: user_id = foreign key to users.id
```

---

##### 2. Explain the types of joins.

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**INNER JOIN:** Returns matching rows from both tables.

**LEFT JOIN:** Returns all rows from the left table, even without a match.

**RIGHT JOIN:** Returns all rows from the right table, even without a match.

**FULL OUTER JOIN:** Returns all rows from both tables, even without a match. MySQL does not support it directly.

**SELF JOIN:** Joins a table to itself.

**CROSS JOIN:** Returns every possible pair of rows.

**Example:**

```
Employees: Amit (IT), Neha (no department)
INNER JOIN: Amit
LEFT JOIN: Amit, Neha
```

---

##### 3. What is the difference between WHERE and HAVING?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**WHERE:** Filters rows before grouping. Example: active employees.

**HAVING:** Filters groups after grouping. Example: departments with more than five employees.

**Example:**

```
WHERE: employees with salary above 50,000
HAVING: departments with more than 5 employees
```

---

##### 4. In what order does SQL logically process a SELECT query?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

SQL logically processes a query in this order: FROM/JOIN → WHERE → GROUP BY → HAVING → SELECT → DISTINCT → ORDER BY → LIMIT. WHERE runs before SELECT, so it normally cannot use a SELECT alias. The database may actually perform these steps in a different order to improve speed.

---

##### 5. What is the difference between DELETE, TRUNCATE and DROP?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**DELETE:** Removes rows and can use WHERE.

**TRUNCATE:** Removes all rows but keeps the table.

**DROP:** Removes the entire table, including its structure.

PostgreSQL normally allows all three to be rolled back inside a transaction. In MySQL, TRUNCATE and DROP normally commit automatically, while InnoDB DELETE can be rolled back.

**Example:**

```
DELETE: remove inactive users
TRUNCATE: empty the temporary reports table
DROP: remove the temporary reports table itself
```

---

##### 6. What is the difference between UNION and UNION ALL?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**UNION:** Combines results and removes duplicate rows.

**UNION ALL:** Combines results and keeps duplicates. It usually does less work.

**Example:**

```
Result A: 1, 2
Result B: 2, 3
UNION:     1, 2, 3
UNION ALL: 1, 2, 2, 3
```

---

##### 7. How does SQL handle NULL, and why is NOT IN risky?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

NULL means a value is missing or unknown. Use IS NULL to check it. COUNT(column) skips NULL values, COUNT(*) counts all rows, and COALESCE replaces NULL with another value. If NOT IN receives a NULL from its subquery, even values that do not match can become unknown and be excluded. Use NOT EXISTS or filter out NULL values.

**Example:**

```
Customer IDs: 1, 2, 3
Order customer IDs: 1, NULL
NOT IN: no matching result
NOT EXISTS: customers 2 and 3
```

---

##### 8. What is the difference between RANK, DENSE_RANK and ROW_NUMBER?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**ROW_NUMBER:** Gives each row a different number.

**RANK:** Gives equal values the same rank and skips the next rank.

**DENSE_RANK:** Gives equal values the same rank without skipping ranks.

For salaries 90,000, 90,000 and 80,000, the results are 1,2,3; 1,1,3; and 1,1,2 respectively. Use DENSE_RANK for the Nth distinct highest salary. Add a unique sorting column for predictable ROW_NUMBER results.

**Example:**

```
Salary   ROW_NUMBER   RANK   DENSE_RANK
90000    1            1      1
90000    2            1      1
80000    3            3      2
```

---

##### 9. What is a CTE, and how is it different from a subquery?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**CTE:** Gives a name to a query so you can use it within the same SQL statement. It makes complex queries easier to read and supports recursion.

**Subquery:** A query written inside another query. Neither is always faster.

---

##### 10. What is a correlated subquery? Is a JOIN always faster?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

A correlated subquery is a subquery that depends on the outer query for its values. It is logically executed for each row of the outer query.

A JOIN is not always faster. Performance depends on indexes, data size, and how the database optimizes the query.

Example: Find employees who earn more than their department's average salary.

---

##### 11. What is the difference between EXISTS and IN?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**EXISTS:** Checks whether at least one matching row exists.

**IN:** Checks whether a value is present in a list or query result. Performance depends on the execution plan.

---

##### 12. What is an upsert?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

An upsert inserts a new row or updates an existing row when a unique key conflicts. MySQL uses ON DUPLICATE KEY UPDATE. PostgreSQL uses ON CONFLICT DO UPDATE, where you can specify which unique key to check.

**Example:**

```
Email already exists -> update the user
Email does not exist -> insert a new user
```

---

### Database design

##### 13. What is normalization? Explain 1NF, 2NF and 3NF.

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**Normalization** is the process of organizing data into tables to reduce duplicate data and avoid insert, update and delete problems.

- **1NF (First Normal Form):** Each cell should contain only one value.
- **2NF (Second Normal Form):** Every non-key column should depend on the complete primary key, not just part of it.
- **3NF (Third Normal Form):** Non-key columns should depend on the key, not on other non-key columns.

**Example:**

- **1NF:** Store multiple phone numbers in separate rows instead of one cell.
- **2NF:** If the primary key is (student_id, course_id), store student_name in a separate student table because it depends only on student_id.
- **3NF:** Store department_name in a separate department table instead of the employee table because it depends on department_id.

---

##### 14. When would you denormalize a database?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

Denormalization means intentionally storing copies or calculated results to make reads faster. I would use it when repeated joins or calculations are actually slowing down queries. The disadvantage is that all copies must be kept up to date.

---

##### 15. How do you design a many-to-many relationship?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

Create a third table called a junction table. For example, user_roles connects users and roles by storing their IDs. A combined primary or unique key prevents assigning the same role to a user twice.

**Example:**

```
students: id, name
courses: id, name
student_courses: student_id, course_id
```

---

##### 16. How would you design an e-commerce database?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

I would create separate tables for customers, products, orders, order items and payments. Order items connect orders to products and keep the price paid at the time of purchase. I would use foreign keys, unique payment references and save the shipping address used for each order.

---

##### 17. Which data types would you choose for money and timestamps?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**Money:** Use DECIMAL or NUMERIC to avoid rounding errors from floating-point types.

**Time:** Use PostgreSQL TIMESTAMPTZ or a suitable MySQL timestamp type with consistent UTC handling. Choose the required precision and date range.

---

### Indexing and performance

##### 18. What is an index and how does it improve performance?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

An index helps the database find records without reading the entire table. It works like the index at the back of a book, which helps you find a topic without reading every page.

**Example:**

```
Without index: search rows one by one
With suitable index: locate matching rows more directly
```

---

##### 19. Why not index every column?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

Every index takes disk space and adds work when data is inserted, deleted or updated. I would create indexes based on frequently used filters, joins, sorting, grouping and uniqueness requirements instead of indexing every column.

---

##### 20. How does a B-tree index work? How is it different from a Hash index?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**B-tree index:** Keeps values in order, making exact searches, range searches and sorting efficient.

**Hash index:** Mainly helps with exact value searches. B-tree is the usual default.

---

##### 21. What is a clustered index? How do MySQL and PostgreSQL store rows?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

In MySQL InnoDB, the clustered index stores the actual rows, normally ordered by primary key. Other indexes store primary key values to find those rows. PostgreSQL stores rows separately from indexes in a structure called a heap. PostgreSQL CLUSTER can reorder a table once, but does not keep it ordered automatically.

---

##### 22. What is a composite index? Does column order matter?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

A composite index is a single index created using two or more columns. It helps the database find records faster when searching using those columns.

Column order matters because the index organizes data by the first column and then by the second column. An index on `(a, b)` works well when searching by `a` or both `a` and `b`, but is generally less efficient when searching only by `b`. The order of conditions in WHERE does not matter.

**Example:**

```
Index: (department_id, salary)
Search by department_id: efficient
Search by both columns: efficient
Search by salary alone: generally less efficient
```

---

##### 23. How would you choose an index for a query that filters by customer and status and sorts by date?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

I would consider a composite index on customer_id, status and created_at. The first two columns help filter records, and the last helps sort them. I would choose the order of the first two based on other queries and check the execution plan.

---

##### 24. Why might a database ignore an index?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

The database may ignore an index if reading the whole table is cheaper, such as when the table is small or most rows match. Functions on columns, leading wildcards, type conversions and the wrong composite index order can also make index searches inefficient. Check the execution plan to find the actual reason.

---

##### 25. What is a covering index?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

A covering index contains all the columns a query needs. This can allow the database to return results without reading the table. PostgreSQL may still check the table to see whether a row is visible to the current transaction.

**Example:**

```
Index: (customer_id, status)
Query needs only customer_id and status
The index contains both required columns.
```

---

##### 26. What are cardinality, selectivity and database statistics?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**Cardinality:** The number of unique values in a column.

**Selectivity:** The proportion of rows that match a search condition. If fewer rows match, an index is generally more useful.

**Database statistics:** Information about the data in a table that helps the database optimizer choose the best execution plan. Outdated statistics can lead to slow queries.

**Example:**

```
Employees: 10,000 rows
Distinct departments: 10 (cardinality)
IT employees: 500 (5% of rows match)
Statistics help estimate these counts.
```

---

##### 27. How do you read EXPLAIN in MySQL?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

EXPLAIN shows how MySQL plans to run a query. Check type for the access method, key for the index used, rows for the estimated number of rows examined and Extra for additional work. ALL means a full table scan. Using filesort or temporary can indicate extra work, but is not always a problem.

---

##### 28. How do you read EXPLAIN ANALYZE in PostgreSQL?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

EXPLAIN ANALYZE actually runs the query and shows the time, rows and loops for each step. Compare estimated rows with actual rows and look for slow scans, joins or sorts. Buffer information helps explain data reads. Be careful with UPDATE or DELETE because the statement really runs.

---

##### 29. What are sequential, index and bitmap scans?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**Sequential scan:** Reads the table directly.

**Index scan:** Uses an index to find matching rows.

**Bitmap scan:** Collects matching row locations and reads them in groups. The database chooses the method it expects to be cheapest.

---

##### 30. What is a SARGable query?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

A SARGable query lets the database search an index efficiently. For example, comparing salary directly to 49,000 is usually better than adding 1,000 to salary before comparing it to 50,000, unless a suitable expression index exists.

**Example:**

```
Less index-friendly: salary + 1000 = 50000
Index-friendly:      salary = 49000
```

---

##### 31. An API became slow after a table grew to 10 million rows. What would you do?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

I would first find the slow query using logs or monitoring. Then I would check its execution plan, indexes, number of rows read, locks and number of queries. Based on the actual problem, I would improve the query, pagination or caching and compare performance before and after.

---

##### 32. You added an index but the query is still slow. What would you check?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

I would check whether the database uses the index and whether its column order matches the query. I would also check how many rows are returned and whether sorting, joins, locks or disk reads are slowing it down. If statistics are outdated, I would update them.

---

##### 33. What is the N+1 query problem?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

The N+1 problem happens when one query loads a list and another query runs for every item in that list. For example, loading 100 employees and then fetching each department separately can result in 101 queries. Use a JOIN or load related records together.

**Example:**

```
1 query to load 100 employees
100 extra queries to load their departments
Total: 101 queries
Fetch related departments together instead.
```

---

##### 34. Why is OFFSET pagination slow on large tables?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

OFFSET becomes slow because the database often finds and skips many rows before returning the next page. Keyset pagination starts from the last row of the previous page instead. Use an index matching the sort order and a unique column such as ID to break ties.

**Example:**

```
OFFSET: skip the first 100,000 rows
Keyset: start after the last row already displayed
```

---

### Transactions and concurrency

##### 35. What is a transaction and what is autocommit?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**Transaction:** A group of related database operations that are saved together or rolled back together.

**Autocommit:** Automatically saves each successful statement separately unless an explicit transaction is started.

---

##### 36. What is ACID?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**Atomicity:** All changes happen together or none happen.

**Consistency:** Data must follow database rules.

**Isolation:** Controls how transactions running at the same time affect each other.

**Durability:** Committed changes survive failures according to the database durability settings.

**Example:**

```
Transfer 500 from A to B
Both balance changes succeed -> commit
Either change fails -> rollback
```

---

##### 37. What is concurrency? What problems can happen?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

Concurrency means multiple transactions are active at the same time.

**Dirty read:** Reading changes that are not committed.

**Non-repeatable read:** Reading the same row twice and getting different values.

**Phantom read:** Running the same search twice and getting new or missing matching rows.

**Lost update:** One update overwrites another update.

---

##### 38. What are the four transaction isolation levels?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**Read Uncommitted:** May read uncommitted changes where supported.

**Read Committed:** Reads only committed data, but repeated reads can differ.

**Repeatable Read:** Keeps a stable view for ordinary reads within a transaction.

**Serializable:** Aims to produce the same result as running transactions one by one. Stronger isolation may require retries. PostgreSQL treats Read Uncommitted as Read Committed.

**Example:**

```
Read Committed: a second read may see a newer committed value.
Repeatable Read: ordinary snapshot reads keep a consistent view.
```

---

##### 39. What is MVCC and how does it differ between MySQL and PostgreSQL?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

MVCC keeps different versions of a row so ordinary reads can see consistent data while other transactions update it. MySQL InnoDB keeps old versions in undo logs. PostgreSQL keeps versions in the table and VACUUM cleans up old versions. Conflicting writes can still block each other.

---

##### 40. What is the difference between row-level and table-level locking?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**Row-level locking:** Locks particular rows, allowing other rows to be used concurrently.

**Table-level locking:** Affects operations on the entire table. What gets blocked depends on the lock type. InnoDB can also lock index ranges.

---

##### 41. What is optimistic and pessimistic locking?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**Pessimistic locking:** Locks a row before changing it.

**Optimistic locking:** Checks whether the row has changed since it was read, usually using a version number. If it changed, retry or report a conflict.

**Example:**

```
Optimistic: read version 3, update only if version is still 3
Pessimistic: lock the row before changing it
```

---

##### 42. What is a deadlock? How do you handle it?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

A deadlock happens when transactions hold locks and each waits for a lock held by another. The database detects the cycle and cancels one transaction. Keep transactions short, lock rows in the same order and safely retry failed transactions. A lock timeout simply means a transaction waited too long, even without a deadlock.

**Example:**

```
Transaction A holds row 1, waits for row 2
Transaction B holds row 2, waits for row 1
Database aborts one transaction to break the deadlock.
```

---

##### 43. Only one product is left. Two users buy it at the same time. How do you prevent overselling?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

I would reduce stock in a single database update only if stock is greater than zero. Then I would check whether a row was updated. Only one buyer can succeed. I would save the order in the same transaction. Another option is to lock the product row before checking stock.

**Example:**

```
Stock = 1
Buyer A: conditional update succeeds -> stock = 0
Buyer B: conditional update affects 0 rows -> sold out
```

---

##### 44. How would you safely transfer money between two accounts?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

I would use one transaction. First, deduct money only if the balance is sufficient and check that the deduction succeeded. Then credit the destination account and check that it exists. Commit only when both steps succeed; otherwise roll back. Lock accounts in a consistent order and use a unique transfer reference to prevent duplicate transfers.

---

##### 45. Two users register with the same email simultaneously. How do you prevent duplicates?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

I would add a unique constraint to the email column, using the required case sensitivity. Checking whether an email exists before inserting is not enough because both requests may pass that check. The database rejects the duplicate, and the application handles the error.

---

##### 46. How do you implement idempotency using a database?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

Idempotency means repeating the same request does not repeat its effect. I would give each operation a unique request key and save it with the result in a transaction. A repeated request returns the saved result. External payments also need provider idempotency or reliable coordination.

**Example:**

```
Request key: payment-123
First request: process payment and store result
Repeated request: return stored result
```

---

### Connections and security

##### 47. What is connection pooling?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

Connection pooling keeps database connections open and reuses them. This saves the time needed to open a new connection for every request and limits the number of connections used by the application.

---

##### 48. What happens when the pool is exhausted? What is a connection leak?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**Pool exhaustion:** All connections are busy, so new requests wait or fail after a timeout.

**Connection leak:** A borrowed connection is never returned to the pool. Always return connections even after errors, keep transactions short and monitor pool usage across application instances.

**Example:**

```
Pool size: 10
10 connections busy -> next request waits or times out
Release a connection -> waiting request can continue
```

---

##### 49. How do you prevent SQL injection?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

I would use parameterized queries so user input is treated as data, not SQL instructions. For dynamic table or column names, I would allow only known valid names. Never directly join untrusted input into SQL.

---

##### 50. How do you secure a production database?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

I would give each database account only the permissions it needs, restrict network access, use encrypted connections, protect passwords and apply updates. I would keep tested backups and separate application accounts from administration and migration accounts.

---

### MySQL and PostgreSQL

##### 51. What are the main differences between MySQL and PostgreSQL? When would you choose each?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

Both are relational databases with transactions and indexes. MySQL InnoDB defaults to Repeatable Read, while PostgreSQL defaults to Read Committed. PostgreSQL provides JSONB, partial indexes, materialized views and extensions. I would choose MySQL for existing MySQL systems or familiar workloads, and PostgreSQL when its features are useful. Neither is always faster.

---

##### 52. What are common syntax and data type differences?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**MySQL:** Uses AUTO_INCREMENT, backticks and ON DUPLICATE KEY UPDATE. Boolean is an alias for TINYINT(1).

**PostgreSQL:** Uses IDENTITY, double quotes, ON CONFLICT and RETURNING. It has native Boolean, UUID and array types.

Both support decimal values and JSON.

---

##### 53. How do MySQL and PostgreSQL handle case sensitivity?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

MySQL string comparisons depend on collation, which is often case-insensitive. PostgreSQL LIKE normally checks case, while ILIKE ignores case. PostgreSQL converts unquoted identifiers to lowercase. MySQL table-name case sensitivity depends on the operating system and settings.

---

##### 54. What is the difference between MySQL JSON and PostgreSQL JSON/JSONB?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**MySQL JSON:** Stores JSON in an optimized binary format.

**PostgreSQL JSON:** Keeps the original text.

**PostgreSQL JSONB:** Stores processed JSON data for efficient searching and supports GIN indexes. It does not keep original spaces or key order.

---

##### 55. What is the difference between InnoDB and MyISAM?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**InnoDB:** Supports transactions, foreign keys, row-level locks and crash recovery.

**MyISAM:** Does not support transactions and uses table-level locks. InnoDB is the normal choice today.

---

##### 56. What are VACUUM, VACUUM FULL and ANALYZE in PostgreSQL?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**VACUUM:** Makes space from old row versions available for reuse.

**VACUUM FULL:** Rewrites the table to return disk space and takes a strong lock.

**ANALYZE:** Updates statistics used to choose query plans. Autovacuum normally handles routine cleanup and statistics.

---

### Redis and caching

##### 57. What is Redis and why is it fast?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

Redis is a data store commonly used for caching, counters and sessions. It is fast because it mainly stores data in RAM and uses efficient data structures. Most commands run on one thread, but some network and background work uses other threads or processes.

---

##### 58. What are the main Redis data types?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**String:** Stores a value.

**Hash:** Stores named fields.

**List:** Stores ordered items.

**Set:** Stores unique items.

**Sorted set:** Stores items ordered by scores.

**Stream:** Stores events for later processing. Redis also supports bitmaps, HyperLogLog and geospatial operations.

**Example:**

```
String: cached response
Hash: user details
List: ordered items
Set: unique tags
Sorted set: leaderboard
Stream: event history
```

---

##### 59. What is the difference between Redis and an application memory cache?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

An application memory cache stores data inside one application process. It is very fast but is not automatically shared with other processes. Redis runs separately, so multiple application instances can share cached data. It requires network access and separate memory management.

---

##### 60. What are TTL, expiration and eviction?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**TTL:** How long a key should live.

**Expiration:** Redis removes keys after their TTL ends, checking them on access and through background checks.

**Eviction:** Redis removes keys to free memory according to its configured policy.

**Example:**

```
TTL: key expires after 60 seconds
Eviction: key removed because memory is full
```

---

##### 61. What are cache-aside, write-through and write-behind?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**Cache-aside:** Check cache first. If data is missing, read the database and save it in cache.

**Write-through:** Update the database and cache as part of the write operation.

**Write-behind:** Save to cache first and update the database later. Reliable handling is needed to prevent data loss.

**Example:**

```
Cache-aside: read cache -> miss -> read DB -> fill cache
Write-through: write through cache to DB before success
Write-behind: write cache -> DB updated later
```

---

##### 62. Users receive outdated cached data. How would you fix it?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

I would delete or update cached data after the database change commits. I would set a TTL as a backup and check that every update removes the correct cache keys. If the data must always be current, I would use stronger coordination or read directly from the database.

---

##### 63. What are cache stampede, avalanche and penetration?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**Cache stampede:** Many requests try to rebuild the same expired key. Allow only one request to rebuild it.

**Cache avalanche:** Many keys expire together. Spread out their expiry times.

**Cache penetration:** Requests for missing data repeatedly reach the database. Cache not-found results briefly where safe.

**Example:**

```
Stampede: one popular key expires, many requests hit DB
Avalanche: many keys expire together
Penetration: repeated requests for missing records hit DB
```

---

##### 64. What happens when Redis memory is full? What are LRU and LFU?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

Redis follows its configured memory policy.

**noeviction:** Rejects writes that need more memory.

**LRU:** Removes approximately the least recently used keys.

**LFU:** Removes approximately the least frequently used keys. Allkeys policies consider all keys; volatile policies consider only keys with expiry.

---

##### 65. Does Redis lose data after a restart?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

Redis loses its data on restart if persistence is disabled. RDB saves snapshots of data, while AOF records write operations. AOF can still lose recent writes depending on how often it saves them to disk. Choose persistence and backups based on how important the data is.

---

##### 66. What happens if Redis becomes unavailable?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

If Redis is only used for caching, I would use short timeouts and read from the database when Redis fails. I would limit traffic to avoid overloading the database. If Redis is used for sessions, locks or queues, I would make sure failures do not bypass important checks and restore service safely.

---

##### 67. Should you store sessions in Redis or a relational database?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

Redis is fast and can automatically expire sessions. A relational database is useful for durable session records and auditing. I would choose based on whether losing sessions is acceptable, how sessions are revoked and what persistence and availability are required.

---

##### 68. How would you build a rate limiter using Redis?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

I would keep a request counter for each user within a fixed time window. Increase the counter on each request and reject requests above the limit. Set the counter expiry and increase it in one atomic operation so a failure cannot leave a permanent counter.

---

##### 69. What is Redis Pub/Sub? How is it different from Streams?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**Pub/Sub:** Sends live messages to connected subscribers. Missed messages are not replayed.

**Streams:** Stores events so consumers can read them later and acknowledge processing. Use Streams when replay or reliable processing is needed.

**Example:**

```
Pub/Sub: live notification; offline subscriber misses it
Streams: stored event; consumer can read it later
```

---

##### 70. Why is KEYS dangerous in production?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

KEYS searches all keys in one command and can delay other Redis requests. SCAN searches in smaller steps instead. Keys can change during scanning, and SCAN may return duplicates.

---

## Often asked

### Production databases and scaling

##### 71. What is the difference between partitioning and sharding?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**Partitioning:** Divides a large table into smaller parts, usually inside one database.

**Sharding:** Distributes data across separate database instances. It makes joins, transactions and request routing more complex.

**Example:**

```
Partitioning: orders split by month in one database
Sharding: customers split across database servers
```

---

##### 72. What is vertical and horizontal scaling?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**Vertical scaling:** Adds more CPU, RAM or storage to one server.

**Horizontal scaling:** Adds more servers, such as replicas or shards. Read replicas help handle reads but do not automatically increase primary write capacity.

---

##### 73. How does database replication work?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

Replication copies changes from a primary database to replicas. MySQL commonly uses binary logs, while PostgreSQL physical streaming replication uses WAL. Replicas can handle reads or take over after failure. Asynchronous replication can lag; synchronous replication waits for the configured acknowledgement.

---

##### 74. A read replica returns old data immediately after an update. What would you do?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

This happens because the replica has not received or applied the latest changes yet. I would read from the primary immediately after a write when fresh data is required. I would monitor replication lag and use replicas only for reads where a small delay is acceptable.

**Example:**

```
Write order to primary -> immediately read from primary
Replica may not have received the new order yet.
```

---

##### 75. Reports are slowing down your main database. What would you do?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

I would first optimize the report queries. If they still affect normal traffic, I would use a read replica, summary table, materialized view or separate reporting database. I would also schedule expensive reports outside peak hours when possible.

---

##### 76. What is the difference between OLTP and OLAP?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**OLTP:** Handles frequent small operations, such as orders and payments.

**OLAP:** Handles large analytical queries, such as monthly revenue reports.

---

##### 77. How would you handle a production schema migration on a large table?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

I would test the migration on staging, make changes that work with both old and new application versions, add fields safely and fill existing records in small batches. I would apply constraints later, monitor locks and prepare recovery steps. PostgreSQL concurrent index creation and MySQL online DDL can help, but have restrictions.

---

##### 78. How would you delete millions of records without slowing production?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

I would delete records in small batches using an index and short transactions. I would monitor locks, replication lag and disk usage. If old data is already stored in separate date partitions, dropping a partition may be faster. Check retention rules and backups first.

---

##### 79. Your database CPU reaches 100%. How would you investigate?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

I would check active queries, slow query statistics, how often queries run and their execution plans. I would look for large scans, repeated queries, expensive sorting and recent application changes. Then I would fix the biggest measured cause first.

---

##### 80. A query is fast locally but slow in production. Why?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

Production may have more data, different indexes or statistics, more concurrent users, locks, slower storage or different settings. I would compare execution plans and actual measurements in both environments to find the reason.

---

##### 81. How would you recover accidentally deleted production data?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

I would first stop further damage. If the transaction is still open, roll it back. Otherwise, restore a backup and replay logs up to the time before deletion, preferably on a separate database instance. Verify the recovered data before restoring the required records.

---

##### 82. What would you check when migrating MySQL to PostgreSQL?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

I would check data types, auto-generated IDs, case sensitivity, SQL syntax, constraints, routines, indexes and time zones. I would compare record counts, test important queries and performance, and prepare a plan to switch databases or roll back if needed.

---

##### 83. What is a view and a materialized view?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**View:** A saved query that reads the original data when used.

**Materialized view:** Stores query results for faster reads but needs refreshing. PostgreSQL supports it directly. MySQL can use a maintained summary table instead.

**Example:**

```
View: saved query for monthly sales
Materialized view: stored monthly sales result, refreshed later
```

---

##### 84. What is the difference between a stored procedure and a function?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**Stored procedure:** Called to perform database operations.

**Function:** Returns a value or result and can often be used inside a query. Transaction control depends on the database and how the routine is called. Routines reduce network trips but can be harder to test and maintain.

---

##### 85. What is a trigger? When would you use it?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

A trigger is database logic that runs automatically when an event occurs, such as inserting or updating a row. It can be used for audit records or certain data rules. Too many triggers make writes harder to understand, debug and maintain.

---

##### 86. Should business logic be in the database or application?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

I would keep essential data rules in the database using constraints. I would normally keep changing business workflows in the application because they are easier to test. Database routines can be useful for heavy data processing.

---

##### 87. What is a SAVEPOINT?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

A SAVEPOINT is a named point inside a transaction. It allows you to undo changes made after that point without cancelling the entire transaction.

**Example:**

```
Start transaction -> update A -> savepoint -> update B
Rollback to savepoint -> undo B, keep A pending
```

---

##### 88. What are WAL, redo logs, undo logs and binary logs?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**WAL:** PostgreSQL log used for crash recovery and replication.

**Redo log:** MySQL log used to recover changes after a crash.

**Undo log:** MySQL log used to roll back changes and read older row versions.

**Binary log:** MySQL log used for replication and recovery to a specific time. Durability depends on disk flush settings.

---

##### 89. What is PostgreSQL table bloat?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

Table bloat means a table or index uses extra space because of old row versions and unused space. VACUUM helps make space reusable. Long-running transactions can delay cleanup. Rewriting the table can reclaim disk space but may require strong locks.

---

##### 90. What index types are available in MySQL and PostgreSQL?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**MySQL InnoDB:** Supports B-tree, FULLTEXT, SPATIAL, prefix and functional indexes.

**PostgreSQL:** Also supports Hash for equality, GIN for JSONB and arrays, GiST for ranges and spatial data, BRIN for large naturally ordered tables and partial indexes for selected rows.

---

##### 91. Why can random UUID primary keys slow MySQL inserts?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

InnoDB stores rows in clustered key order. Random UUIDs cause new rows to be inserted in different parts of the index, which can lead to more page splits and larger secondary indexes. Sequential IDs or ordered UUIDs may improve performance depending on the workload.

---

##### 92. How do you identify unused or duplicate indexes?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

I would check index usage statistics and compare index definitions over a meaningful period. An index may still be needed for unique constraints, foreign keys or occasional important queries. I would test before removing it.

---

##### 93. How does InnoDB locking differ from PostgreSQL locking?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

Both databases support row locks and locking reads. MySQL InnoDB can also lock gaps and ranges in indexes, especially under Repeatable Read. PostgreSQL Serializable tracks conflicts and may cancel transactions that cannot safely run together. Ordinary snapshot reads generally do not block writers in either database.

---

##### 94. What should you know about MySQL partitioning?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

MySQL supports range, list, hash and key partitioning. Every unique key must include the columns used to partition the table. Queries can skip unnecessary partitions when their conditions allow it. Partitioning also helps manage old data.

---

##### 95. What is full-text search in MySQL and PostgreSQL?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

Full-text search finds matching words and ranks results instead of only comparing exact strings. MySQL uses FULLTEXT indexes. PostgreSQL uses text search vectors, commonly with GIN indexes. Both have limitations based on language and matching rules.

---

##### 96. What is the difference between CHAR, VARCHAR and TEXT?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**CHAR:** Fixed-length text padded with spaces.

**VARCHAR:** Variable-length text with a maximum length.

**TEXT:** Stores longer text. PostgreSQL VARCHAR and TEXT generally perform similarly. MySQL ordinary indexes on TEXT normally need a prefix length.

---

##### 97. What is the difference between a database and a schema?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

In MySQL, database and schema mean effectively the same thing. In PostgreSQL, one database can contain multiple schemas. A schema organizes tables and other database objects into named groups.

---

### Redis advanced practical theory

##### 98. What is Redis pipelining?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

Redis pipelining sends multiple commands without waiting for each response separately. This reduces network trips and improves speed. It does not make the commands an atomic transaction.

**Example:**

```
Without pipeline: send command, wait, repeat
With pipeline: send several commands, then receive replies
```

---

##### 99. How do Redis MULTI, EXEC and WATCH work?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**MULTI:** Queues commands for a transaction.

**EXEC:** Runs the queued commands without other clients interrupting the batch.

**WATCH:** Cancels execution if watched keys change before EXEC. Redis does not automatically roll back commands that fail during execution.

---

##### 100. How would you implement a distributed lock using Redis?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

I would create a lock key only if it does not already exist, with an expiry and a unique owner token. I would remove it only if the token still matches, using an atomic operation. Expiry or failover can still allow overlapping owners, so critical operations may need database constraints or fencing tokens that reject older owners.

---

##### 101. What is the difference between Redis Sentinel and Redis Cluster?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**Redis Sentinel:** Monitors a primary and replicas and helps automatically switch to a replica after failure. It does not shard data.

**Redis Cluster:** Distributes keys across multiple primary nodes and supports failover. It helps spread data and workload across servers.

**Example:**

```
Sentinel: monitor primary and replicas, manage failover
Cluster: distribute keys across nodes and support failover
```

---

##### 102. How would you measure whether Redis caching improved performance?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

I would compare response times, cache hit rate, database query count and resource usage before and after adding Redis under similar traffic. I would report measured results instead of guessing improvement percentages.

---

### PostgreSQL vector search

##### 103. What is pgvector and how does vector search work?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

pgvector is a PostgreSQL extension that stores embeddings, which are lists of numbers representing data such as text. Vector search compares these numbers to find similar items. Cosine distance compares direction, while L2 compares straight-line distance. Use the distance recommended for the embedding model.

---

##### 104. What is the difference between HNSW and IVFFlat?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

**HNSW:** Usually offers good search speed and accuracy but needs more memory and takes longer to build.

**IVFFlat:** Groups vectors and searches selected groups. It needs representative data and tuning. Both are approximate indexes, so compare speed and accuracy on your own data.

---

##### 105. When would you use pgvector instead of a separate vector database?

*(Not asked in a real interview yet · From: Technical interview plan)*

Ans :

I would use pgvector when vectors belong with normal relational data and I need joins, transactions and one database to manage. A separate vector database may be useful when search or scaling needs differ. I would compare actual workload, filtering, response time and maintenance cost.

---

## Interview preparation note

For experience-based questions, explain the actual problem, how you investigated it, what you changed and how you measured the result. Do not claim example record counts, performance improvements or implementation details unless they are true for your project.
