# PostgreSQL – Interview Questions & Answers

## Interview Questions (asked in real interviews)

Questions that were really asked in interviews (reported by candidates on Glassdoor, AmbitionBox
and LeetCode Discuss).
Ordered by priority: the question asked by the most interviewers comes first.

---

##### 1. Explain the PostgreSQL architecture.

*(Asked 4×: Entrata India 2016, Entrata India 2018, Koch Business Solutions 2022, Société Générale 2025)*

==> PostgreSQL is a **client-server** database that uses **one process per connection**. It has
three parts: **processes**, **shared memory** and **files on disk**.

**1. Processes**
- **Postmaster** – the main process. It listens on port 5432 and starts a new **backend
  process** for every client connection.
- **Backend process** – runs that client's queries (parse → plan → execute).
- **Background processes:**
  - **Background writer** – slowly writes dirty pages from memory to disk.
  - **Checkpointer** – at each checkpoint, flushes all dirty pages to disk.
  - **WAL writer** – writes WAL (change log) records to disk.
  - **Autovacuum launcher** – starts workers that clean dead rows.
  - **Archiver** – copies finished WAL files to an archive (if enabled).

**2. Shared memory**
- **shared_buffers** – cache of table and index pages (8 KB each).
- **WAL buffers** – WAL records waiting to be written to disk.

**3. Files on disk (data directory, `PGDATA`)**
- Data files for tables and indexes (`base/`).
- WAL files (`pg_wal/`) – used for crash recovery and replication.
- Config files: `postgresql.conf`, `pg_hba.conf`.

```text
Client --> Postmaster --> Backend process
                              |
                   +----------v-----------+
                   | Shared memory        |
                   | shared_buffers, WAL  |
                   +----------+-----------+
                              |  (bgwriter, checkpointer, WAL writer)
                   +----------v-----------+
                   | Disk: data files,    |
                   | pg_wal, config files |
                   +----------------------+
```

In short: **postmaster** starts a **backend per client**, all of them share **memory buffers**, and
background processes write changes safely to **data files and WAL**.

---

##### 2. Explain PostgreSQL performance tuning.

*(Asked 4×: Entrata India 2016, Entrata India 2018, LexisNexis Risk Solutions 2024, Société Générale 2025)*

==> Performance tuning in PostgreSQL happens at two levels: **queries** and **server settings**.

**1. Find the slow queries**
- Turn on `log_min_duration_statement = 500` (logs queries slower than 500 ms).
- Use the **pg_stat_statements** extension to see the queries that take the most total time.

**2. Fix the query**
- Run `EXPLAIN ANALYZE` to see the real plan and time of each step.
- Add the right **index** when you see a `Seq Scan` on a big table with a small result.
- Don't wrap indexed columns in functions in `WHERE` (or create an expression index).

**3. Keep statistics and tables healthy**
- **autovacuum** must run, so dead rows are cleaned and statistics stay fresh.
- Run `ANALYZE` after big data loads.

**4. Tune memory settings (`postgresql.conf`)**

```text
+----------------------+-------------------------------------------------+
| Setting              | Common starting point                           |
+======================+=================================================+
| shared_buffers       | ~25% of RAM                                     |
+----------------------+-------------------------------------------------+
| effective_cache_size | ~50-75% of RAM (planner hint, not allocated)    |
+----------------------+-------------------------------------------------+
| work_mem             | Memory per sort/hash step (e.g. 16-64 MB)       |
+----------------------+-------------------------------------------------+
| maintenance_work_mem | For VACUUM / CREATE INDEX (e.g. 512 MB - 1 GB)  |
+----------------------+-------------------------------------------------+
| max_connections      | Keep it low; use a connection pooler            |
+----------------------+-------------------------------------------------+
```

In short: **find** slow queries, **EXPLAIN** them, **index** correctly, keep **vacuum/stats**
healthy, then **tune memory**.

---

##### 3. What is replication and how do you configure it?

*(Asked 4×: Skoruz 2021, Entrata India 2018, Ntirety 2023, LexisNexis Risk Solutions 2024)*

==> **Replication** = keeping a copy of the database on another server (**standby**), updated
from the main server (**primary**). Used for **high availability**, **read scaling** and **backup**.

PostgreSQL has two types:
- **Streaming (physical) replication** – the primary sends its **WAL** to the standby, which
  replays it. Whole cluster copied byte for byte. Standby is read-only.
- **Logical replication** – sends row changes for chosen tables (publish/subscribe).

**Configure streaming replication:**

**Step 1 – On the primary**, in `postgresql.conf`:

```ini
listen_addresses = '*'
wal_level = replica
max_wal_senders = 10
```

Create a replication user:

```sql
CREATE ROLE replicator WITH REPLICATION LOGIN PASSWORD 'secret';
```

Allow the standby in `pg_hba.conf`, then restart:

```text
host  replication  replicator  10.0.0.2/32  scram-sha-256
```

**Step 2 – On the standby**, copy the primary with `pg_basebackup`:

```bash
pg_basebackup -h 10.0.0.1 -U replicator -D /var/lib/postgresql/data -R -P
```

`-R` creates `standby.signal` and writes `primary_conninfo`, so it starts as a standby.

**Step 3 – Start the standby and check on the primary:**

```sql
SELECT client_addr, state FROM pg_stat_replication;
-- 10.0.0.2 | streaming
```

In short: primary ships **WAL**, standby **replays** it. Set `wal_level`, create a **REPLICATION**
user, allow it in `pg_hba.conf`, then `pg_basebackup -R` on the standby.

---

##### 4. How would you handle performance tuning in PostgreSQL for a large-scale application?

*(Asked 3×: Amazatic and 2 other companies, per AmbitionBox)*

==> For a large-scale application I tune in this order:

1. **Measure first** – use **pg_stat_statements** to find the queries with the highest total time
   (not just the slowest single one).
2. **EXPLAIN ANALYZE** those queries and fix the plan:
   - Add **B-tree** indexes for filters and joins, **GIN** for JSONB / full-text search.
   - Use **partial indexes** (`WHERE status = 'active'`) when only some rows are queried.
   - Drop **unused indexes** – every index slows down writes.
3. **Partition** very large tables (e.g. by month), so queries scan only the needed partitions.
4. **Connection pooling** – thousands of app connections = thousands of processes. A pooler keeps
   a small number of real connections to PostgreSQL.
5. **Read replicas** – send read-only traffic to streaming replicas.
6. **Tune autovacuum** for busy tables, so dead rows don't cause **bloat**:

   ```sql
   ALTER TABLE orders SET (autovacuum_vacuum_scale_factor = 0.02);
   ```

7. **Memory and checkpoints** – `shared_buffers` (~25% RAM), `work_mem`, and a larger
   `max_wal_size` so checkpoints don't happen too often.

In short: **measure → fix queries and indexes → partition → pool connections → add replicas →
tune vacuum and memory**.

---

##### 5. Explain 5 catalog tables in PostgreSQL.

*(Asked 2×: Entrata India 2016, Entrata India 2018)*

==> **System catalog tables** store PostgreSQL's own metadata: information about databases,
tables, columns, indexes and users. They live in the `pg_catalog` schema.

```text
+--------------+-------------------------------------------------------------+
| Catalog      | What it stores                                              |
+==============+=============================================================+
| pg_database  | All databases in the cluster                                |
+--------------+-------------------------------------------------------------+
| pg_namespace | Schemas                                                     |
+--------------+-------------------------------------------------------------+
| pg_class     | Tables, indexes, views, sequences (type in "relkind")       |
+--------------+-------------------------------------------------------------+
| pg_attribute | Columns of every table                                      |
+--------------+-------------------------------------------------------------+
| pg_index     | Extra details of each index (columns, unique, primary)      |
+--------------+-------------------------------------------------------------+
| pg_proc      | Functions and procedures                                    |
+--------------+-------------------------------------------------------------+
| pg_authid    | Roles/users (read through the safer view "pg_roles")        |
+--------------+-------------------------------------------------------------+
```

Example – list all tables in the `public` schema:

```sql
SELECT c.relname
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'public' AND c.relkind = 'r';
```

In short: catalog tables are **PostgreSQL's data about your data**: `pg_database`,
`pg_namespace`, `pg_class`, `pg_attribute`, `pg_index`.

---

##### 6. What are indexes? What is a clustered index and a non-clustered index?

*(Asked 2×: Agoda 2024, Ntirety 2023)*

==> An **index** is a separate structure that helps PostgreSQL **find rows fast** without reading
the whole table, like the index at the back of a book.

```sql
CREATE INDEX idx_users_email ON users(email);
```

PostgreSQL index types: **B-tree** (default), **Hash**, **GIN**, **GiST**, **SP-GiST**, **BRIN**.

**Clustered vs non-clustered:**
- **Clustered index** – the table rows are **physically stored in the index order**. Only one
  per table.
- **Non-clustered index** – a separate structure that **points** to the rows. Many per table.

**In PostgreSQL:**
- The table is a **heap** (rows in no fixed order), so **every index is non-clustered**. Each
  index entry points to the row's location (`ctid`).
- The `CLUSTER` command reorders the table by an index **once**:

  ```sql
  CLUSTER users USING idx_users_email;
  ```

  New rows are **not** kept in that order, so you must run `CLUSTER` again. It also locks the
  table while running.

In short: indexes make lookups fast. PostgreSQL has **no permanent clustered index**; all indexes
are non-clustered, and `CLUSTER` sorts the table one time only.

---

##### 7. Explain partitioning.

*(Asked 2×: Ntirety 2023, LexisNexis Risk Solutions 2024)*

==> **Partitioning** splits one big table into smaller tables (**partitions**), but you still
query it as **one table**.

**Types:**
- **RANGE** – by ranges, e.g. one partition per month or year.
- **LIST** – by fixed values, e.g. country = 'IN', 'US'.
- **HASH** – spread rows evenly by a hash of the key.

```sql
CREATE TABLE orders (
  id         bigint,
  order_date date NOT NULL,
  amount     numeric
) PARTITION BY RANGE (order_date);

CREATE TABLE orders_2025 PARTITION OF orders
  FOR VALUES FROM ('2025-01-01') TO ('2026-01-01');

CREATE TABLE orders_2026 PARTITION OF orders
  FOR VALUES FROM ('2026-01-01') TO ('2027-01-01');
```

**Benefits:**
- **Partition pruning** – `WHERE order_date >= '2026-06-01'` scans only `orders_2026`.
- Smaller indexes, faster vacuum.
- Remove old data instantly: `DROP TABLE orders_2025;` instead of a slow `DELETE`.

**Rule:** a primary key or unique constraint must include the **partition key**.

In short: **one logical table, many physical pieces**. Queries touch only the pieces they need.

---

##### 8. What backup strategies do you use?

*(Asked 2×: Entrata India 2018, LexisNexis Risk Solutions 2024)*

==> PostgreSQL has three backup methods. A good strategy combines them.

**1. Logical backup – `pg_dump`**
- Exports SQL/objects of one database. Good for small databases and moving data between versions.

```bash
pg_dump -Fc -d shop -f shop.dump
pg_restore -d shop_new shop.dump
```

**2. Physical backup – `pg_basebackup`**
- Copies the whole data directory. Faster for big databases.

```bash
pg_basebackup -D /backup/base -Ft -z -P
```

**3. Continuous WAL archiving + PITR (Point-In-Time Recovery)**
- Save every WAL file, so you can restore to **any second** (e.g. just before a wrong `DELETE`).

```ini
archive_mode = on
archive_command = 'cp %p /archive/%f'
```

**My strategy:**
- **Weekly** full base backup + **continuous WAL archiving** → point-in-time restore.
- **Daily** `pg_dump` of important databases → easy single-table restore.
- Keep a copy **off the server** (another location).
- **Test restores** regularly – a backup you never restored is not a real backup.

In short: **base backup + WAL archive** for full recovery, **pg_dump** for small restores, and
**test** them.

---

##### 9. Explain 5–7 parameters in `postgresql.conf`.

*(Asked 1×: Entrata India 2016)*

==> `postgresql.conf` is PostgreSQL's main configuration file. Important parameters:

```text
+----------------------+------------------------------------------------------+
| Parameter            | What it controls                                     |
+======================+======================================================+
| listen_addresses     | Which IPs the server listens on ('localhost', '*')   |
+----------------------+------------------------------------------------------+
| port                 | Port number (default 5432)                           |
+----------------------+------------------------------------------------------+
| max_connections      | Maximum client connections (default 100)             |
+----------------------+------------------------------------------------------+
| shared_buffers       | Memory to cache data pages (~25% of RAM)             |
+----------------------+------------------------------------------------------+
| work_mem             | Memory for each sort/hash step in a query            |
+----------------------+------------------------------------------------------+
| maintenance_work_mem | Memory for VACUUM, CREATE INDEX                      |
+----------------------+------------------------------------------------------+
| wal_level            | How much WAL to write (minimal / replica / logical)  |
+----------------------+------------------------------------------------------+
```

Check or change a value:

```sql
SHOW shared_buffers;
ALTER SYSTEM SET work_mem = '32MB';
SELECT pg_reload_conf();
```

Some parameters (like `shared_buffers`, `max_connections`) need a **restart**; others need only
a **reload**.

In short: these settings control **connections, memory and WAL**, the main levers of a
PostgreSQL server.

---

##### 10. Explain some PostgreSQL 9.5 features.

*(Asked 1×: Entrata India 2016)*

==> Main features added in PostgreSQL 9.5:

- **UPSERT** – `INSERT ... ON CONFLICT`: insert, or update if the row already exists.

  ```sql
  INSERT INTO users (id, name) VALUES (1, 'Ravi')
  ON CONFLICT (id) DO UPDATE SET name = EXCLUDED.name;
  ```

- **Row-Level Security (RLS)** – policies that decide which rows each user can see.
- **BRIN indexes** – very small indexes for huge, naturally ordered tables (e.g. by date).
- **GROUPING SETS, CUBE, ROLLUP** – many levels of `GROUP BY` totals in one query.
- **SKIP LOCKED** – `SELECT ... FOR UPDATE SKIP LOCKED` skips rows locked by others (job queues).
- **JSONB functions** – `jsonb_set()`, and the `||` and `-` operators to change JSONB.
- **TABLESAMPLE** – read a random sample of a table.
- **pg_rewind** – quickly resync an old primary to become a standby after failover.

In short: 9.5's big wins were **UPSERT**, **Row-Level Security** and **BRIN** indexes.

---

##### 11. Explain the structure of a PostgreSQL database.

*(Asked 1×: Capgemini 2020)*

==> **Logical structure (what you see in SQL):**

```text
Cluster (one PostgreSQL server)
 └── Databases (shop, hr ...)
      └── Schemas (public, sales ...)
           └── Objects: tables, views, indexes, sequences, functions
```

- One **cluster** has many **databases**. A connection uses only one database.
- A database has many **schemas** (namespaces). Default is `public`.
- Tables and other objects live inside schemas: `sales.orders`.

**Physical structure (on disk, the data directory `PGDATA`):**
- `base/` – one folder per database; each table/index is a file (split into 1 GB segments).
- Files are made of **8 KB pages**; rows (**tuples**) live inside pages.
- `global/` – cluster-wide tables (e.g. roles).
- `pg_wal/` – write-ahead log files.
- `postgresql.conf`, `pg_hba.conf` – configuration files.

In short: **cluster → database → schema → table** logically, and **folders → files → 8 KB pages
→ rows** physically.

---

##### 12. What is query optimization?

*(Asked 1×: Agoda 2024)*

==> **Query optimization** = making a query return the same result **faster and with less
work**.

**PostgreSQL's planner** does part of it: it builds possible plans (seq scan vs index scan, join
types) and picks the one with the **lowest estimated cost**, using table **statistics**.

**What you do as a developer:**
- Check the plan with `EXPLAIN ANALYZE`.
- Add **indexes** on columns used in `WHERE`, `JOIN`, `ORDER BY`.
- Select only needed columns, not `SELECT *`.
- Keep conditions index-friendly:

  ```sql
  -- slow: function on column, index on created_at not used
  WHERE DATE(created_at) = '2026-12-01'
  -- fast: range on the column itself
  WHERE created_at >= '2026-12-01' AND created_at < '2026-12-02'
  ```

- Keep statistics fresh with `ANALYZE`.
- Use `LIMIT` and filter early to reduce rows.

In short: the planner chooses the **cheapest plan**, and you help it with **good indexes,
index-friendly SQL and fresh statistics**.

---

##### 13. What are statistics in PostgreSQL?

*(Asked 1×: Agoda 2024)*

==> **Statistics** are a summary of the data in each column. The **query planner** uses them to
estimate how many rows a step will return, and then picks the best plan (index scan or seq scan,
which join type).

**What is stored per column** (readable in the `pg_stats` view):
- `null_frac` – fraction of NULL values.
- `n_distinct` – number of distinct values.
- `most_common_vals` – the most frequent values and their frequencies.
- `histogram_bounds` – how the other values are spread.
- `correlation` – how close the physical row order is to the column's sorted order.

```sql
SELECT attname, n_distinct, most_common_vals
FROM pg_stats
WHERE tablename = 'orders';
```

**How they are collected:**
- `ANALYZE orders;` – reads a sample of the table.
- **autovacuum** runs `ANALYZE` automatically after enough rows change.
- More detail: `ALTER TABLE orders ALTER COLUMN status SET STATISTICS 500;`

**Why it matters:** old statistics → wrong row estimates → bad plan → slow query.

In short: statistics are **data about column values** that the planner uses to **guess row
counts** and choose a plan.

---

##### 14. What are nested loop joins?

*(Asked 1×: Agoda 2024)*

==> A **nested loop join** is the simplest join method: for **each row of the outer table**,
PostgreSQL looks up matching rows in the **inner table**.

```text
for each row in customers (outer):
    find rows in orders (inner) where orders.customer_id = customer.id
```

- **Fast** when the outer side has **few rows** and the inner side has an **index** on the join
  column.
- **Slow** on two big tables without an index (rows × rows comparisons).
- Works with **any join condition** (`=`, `<`, `>`), not only equality.

```sql
EXPLAIN SELECT * FROM customers c JOIN orders o ON o.customer_id = c.id
WHERE c.id = 10;
```

```text
Nested Loop
  -> Index Scan using customers_pkey on customers c
  -> Index Scan using idx_orders_customer on orders o
```

In short: **loop over the small side, look up the other side by index**. Great for small inputs.

---

##### 15. What are merge joins and hash joins?

*(Asked 1×: Agoda 2024)*

==> Both are join methods the PostgreSQL planner picks for **larger** inputs.

**Hash join:**
1. Build a **hash table** in memory from the **smaller** table on the join key.
2. Scan the bigger table and **probe** the hash table for matches.
- Only for **equality** joins (`=`). Needs memory (`work_mem`).

**Merge join:**
1. Both inputs are **sorted** on the join key (by a sort step or an index).
2. Walk through both lists together, like merging two sorted lists.
- Good when both sides are **large and already sorted** (e.g. via indexes).

```text
+------------------+------------------------------+-------------------------------+
|                  | Hash join                    | Merge join                    |
+==================+==============================+===============================+
| Prepares by      | Building a hash table        | Sorting both inputs           |
+------------------+------------------------------+-------------------------------+
| Best when        | One side fits in memory,     | Both sides large and          |
|                  | no useful order              | already sorted                |
+------------------+------------------------------+-------------------------------+
| Join condition   | Equality only                | Equality (mergejoinable)      |
+------------------+------------------------------+-------------------------------+
```

In short: **hash join = build a lookup table and probe it**; **merge join = walk two sorted lists
side by side**.

---

##### 16. Explain vacuum concepts.

*(Asked 1×: Ntirety 2023)*

==> PostgreSQL uses **MVCC**: an `UPDATE` writes a **new row version**, and a `DELETE` only marks
the row as deleted. The old versions are **dead rows (dead tuples)**. **VACUUM** cleans them up.

**What VACUUM does:**
- Marks space of dead rows as **reusable** for new rows.
- Updates the **visibility map** (helps index-only scans).
- **Freezes** old transaction IDs to prevent **transaction ID wraparound**.

**Types:**

```text
+--------------+------------------------------------------+-----------------------------+
| Command      | What it does                             | Lock                        |
+==============+==========================================+=============================+
| VACUUM       | Frees dead-row space for reuse inside    | No blocking of reads/writes |
|              | the table                                |                             |
+--------------+------------------------------------------+-----------------------------+
| VACUUM FULL  | Rewrites the table, returns space to OS  | Exclusive lock (blocks all) |
+--------------+------------------------------------------+-----------------------------+
| VACUUM       | Vacuum + refresh planner statistics      | Same as VACUUM              |
| ANALYZE      |                                          |                             |
+--------------+------------------------------------------+-----------------------------+
```

**Autovacuum** runs VACUUM and ANALYZE automatically when enough rows change (default: 50 rows +
20% of the table).

Check dead rows:

```sql
SELECT relname, n_dead_tup, last_autovacuum
FROM pg_stat_user_tables ORDER BY n_dead_tup DESC;
```

In short: MVCC leaves **dead rows**; **VACUUM** makes their space reusable and prevents
wraparound; **autovacuum** does it for you.

---

##### 17. Have you worked on EDB?

*(Asked 1×: Skoruz 2021)*

==> **EDB (EnterpriseDB)** is a company that builds on PostgreSQL and offers:
- **EDB Postgres Advanced Server (EPAS)** – PostgreSQL plus **Oracle compatibility** (PL/SQL,
  Oracle-style packages and functions). Used to move apps from Oracle to Postgres.
- **EDB Postgres Extended** and support for **community PostgreSQL**.
- Tools: **PEM** (Postgres Enterprise Manager) for monitoring, **Barman** for backups,
  **EDB Failover Manager** for high availability.

**Sample answer:**
"Yes, I have worked on EDB Postgres Advanced Server. I installed and managed it, monitored it
with PEM, and used its Oracle compatibility while migrating PL/SQL code. The core DBA work –
backups, replication, vacuum, tuning – is the same as community PostgreSQL."

(If you haven't: "Not directly, but EPAS is built on PostgreSQL, so my PostgreSQL skills apply
directly; only the Oracle-compatibility features are extra.")

In short: EDB = **enterprise PostgreSQL** with **Oracle compatibility** and its own tools.

---

##### 18. Which backup tools have you used in your company?

*(Asked 1×: Markone Technologies 2024)*

==> **Sample answer:**

"We used:
- **pg_dump / pg_restore** – daily logical backups of each database, and to restore a single
  table.
- **pg_dumpall** – to back up roles and global objects.
- **pg_basebackup** – full physical backups of the cluster.
- **WAL archiving** (`archive_command`) – for point-in-time recovery.
- **pgBackRest** – to manage full, differential and incremental backups, compression,
  retention and parallel restore."

```bash
pg_dump -Fc -d shop -f shop.dump           # logical backup
pg_dumpall --globals-only -f globals.sql   # roles
pg_basebackup -D /backup/base -Ft -z -P    # physical backup
```

In short: **pg_dump** for logical, **pg_basebackup + WAL archive** for physical/PITR, and a tool
like **pgBackRest** to automate it.

---

##### 19. Do you have hands-on experience with disaster recovery methods?

*(Asked 1×: Accenture 2025)*

==> **Sample answer:**

"Yes. I have used two disaster recovery methods in PostgreSQL:

**1. Standby server + failover** – a streaming replica in another data centre. If the primary
fails, I promote the standby:"

```sql
SELECT pg_promote();
```

"**2. Point-In-Time Recovery (PITR)** – for data loss like an accidental `DELETE`. Steps:"

1. Restore the latest **base backup** into an empty data directory.
2. In `postgresql.conf` set:

   ```ini
   restore_command = 'cp /archive/%f %p'
   recovery_target_time = '2026-12-10 14:29:00'
   recovery_target_action = 'promote'
   ```

3. Create an empty `recovery.signal` file in the data directory.
4. Start PostgreSQL – it replays WAL up to that time and opens for use.

"We also defined **RPO** (how much data we can lose) and **RTO** (how fast we must be back), and
ran **DR drills** to test the restore."

In short: **replica + promote** for server failure, **base backup + WAL replay (PITR)** for data
loss, and **test it regularly**.

---

##### 20. Design a high availability architecture.

*(Asked 1×: Paymentology 2023)*

==> **Goal:** if the primary PostgreSQL server fails, the app keeps working with little or no
data loss.

```text
                     Application
                          |
              +-----------v-----------+
              |  Load balancer / VIP  |   (always points to current primary)
              +-----------+-----------+
                          |
                    +-----v-----+   WAL (sync)   +-------------+
                    |  Primary  | -------------> |  Standby 1  |  same region
                    +-----+-----+                +-------------+
                          |       WAL (async)    +-------------+
                          +--------------------> |  Standby 2  |  other region (DR)
                                                 +-------------+
   Failover manager (e.g. Patroni + etcd) checks health and promotes a standby.
   Backups: base backup + WAL archive stored separately.
```

**Parts:**
1. **Primary + standbys** with **streaming replication**.
2. **Synchronous standby** in the same region → **zero data loss** on failover.
3. **Async standby** in another region → survives a full data-centre outage.
4. **Automatic failover manager** – detects failure, promotes the best standby, prevents two
   primaries (**split brain**).
5. **Load balancer / virtual IP** – app always connects to the current primary; reads can go to
   standbys.
6. **Backups + WAL archive** – replication also copies mistakes, so backups are still needed.

In short: **primary + sync and async standbys + automatic failover + one connection endpoint +
backups**.

---

##### 21. How are write operations handled in PostgreSQL?

*(Asked 1×: Tata Digital, Senior Software Engineer)*

==> When you run an `INSERT`, `UPDATE` or `DELETE`:

1. The **backend process** finds the table page in **shared_buffers** (reads it from disk if it
   is not there).
2. It changes the row **in memory** using **MVCC**:
   - `INSERT` – adds a new row version.
   - `UPDATE` – adds a **new row version** and marks the old one as expired.
   - `DELETE` – marks the row as expired.
3. It writes a **WAL record** describing the change into **WAL buffers**.
4. On `COMMIT`, the WAL is **flushed to disk** (`fsync`). Now the change is **durable**.
5. The changed data page (**dirty page**) is written to the data file **later** by the
   **background writer** or **checkpointer**.

**If the server crashes** before the data pages are written, PostgreSQL **replays the WAL** on
restart and nothing committed is lost.

In short: **change in memory → write WAL → flush WAL on commit → write data pages later**. WAL
first makes writes fast and safe.

---

##### 22. What are isolation levels?

*(Asked 1×: PayPay 2026, Backend Engineer)*

==> An **isolation level** decides how much one transaction can **see the changes of other
running transactions**.

**Problems it protects against:**
- **Dirty read** – reading data another transaction has not committed.
- **Non-repeatable read** – the same row gives a different value when read again.
- **Phantom read** – the same query returns new rows when run again.
- **Serialization anomaly** – the result is impossible in any one-by-one order.

```text
+------------------+-------------+-----------------+-------------+---------------+
| Level            | Dirty read  | Non-repeatable  | Phantom     | Serialization |
+==================+=============+=================+=============+===============+
| Read Uncommitted | Not in PG   | Possible        | Possible    | Possible      |
+------------------+-------------+-----------------+-------------+---------------+
| Read Committed   | No          | Possible        | Possible    | Possible      |
| (PG default)     |             |                 |             |               |
+------------------+-------------+-----------------+-------------+---------------+
| Repeatable Read  | No          | No              | Not in PG   | Possible      |
+------------------+-------------+-----------------+-------------+---------------+
| Serializable     | No          | No              | No          | No            |
+------------------+-------------+-----------------+-------------+---------------+
```

**PostgreSQL specifics:**
- **Read Uncommitted** behaves like Read Committed.
- **Read Committed** (default) – each **statement** sees data committed before it started.
- **Repeatable Read** – the whole **transaction** sees one snapshot.
- **Serializable** – may fail with error `40001`; the app must **retry** the transaction.

```sql
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT balance FROM accounts WHERE id = 1;
COMMIT;
```

In short: higher level = **more protection, less concurrency**. PostgreSQL defaults to **Read
Committed**.

---

##### 23. How do you store a binary file?

*(Asked 1×: Stuzo 2022)*

==> PostgreSQL has two ways to store binary files:

**1. `bytea` column (most common)**
- Stores bytes directly in a column (max 1 GB). Large values are compressed and moved out of the
  row automatically (**TOAST**).

```sql
CREATE TABLE documents (
  id        serial PRIMARY KEY,
  file_name text,
  content   bytea
);

INSERT INTO documents (file_name, content)
VALUES ('logo.png', '\x89504e47'::bytea);   -- app sends the real bytes as a parameter
```

**2. Large Objects**
- For very large files (up to 4 TB); can be read in parts (streaming).
- The table stores only the object's **OID**.

```sql
SELECT lo_import('/tmp/video.mp4');   -- returns an OID (runs on the server)
```

**3. Store only the path**
- Keep the file outside the database and save its **path/URL** in a `text` column. Keeps the
  database small and backups fast.

In short: **`bytea`** for normal files, **Large Objects** for huge files, or store the **path**
when files are big or many.

---

##### 24. How do you restrict the value of a column to a specific set of values?

*(Asked 1×: Unilog Content Solutions 2025)*

==> Three ways in PostgreSQL:

**1. CHECK constraint (simplest)**

```sql
CREATE TABLE orders (
  id     serial PRIMARY KEY,
  status text CHECK (status IN ('pending', 'shipped', 'delivered'))
);

INSERT INTO orders (status) VALUES ('lost');
-- ERROR: new row violates check constraint "orders_status_check"
```

**2. ENUM type**

```sql
CREATE TYPE order_status AS ENUM ('pending', 'shipped', 'delivered');
CREATE TABLE orders (id serial PRIMARY KEY, status order_status);
```

New values can be added (`ALTER TYPE ... ADD VALUE`), but removing one is hard.

**3. Foreign key to a lookup table** (best when values change often)

```sql
CREATE TABLE statuses (name text PRIMARY KEY);
INSERT INTO statuses VALUES ('pending'), ('shipped'), ('delivered');

CREATE TABLE orders (
  id     serial PRIMARY KEY,
  status text REFERENCES statuses(name)
);
```

In short: **CHECK** for a small fixed list, **ENUM** for a named type, **lookup table + foreign
key** when the list changes.

---

##### 25. How do you flip the values of a column containing only two possible values, A and B?

*(Asked 1×: Unilog Content Solutions 2025)*

==> Use **one `UPDATE` with `CASE`**:

```sql
UPDATE my_table
SET col = CASE col
            WHEN 'A' THEN 'B'
            WHEN 'B' THEN 'A'
          END
WHERE col IN ('A', 'B');
```

```text
Before: A, B, A, B    After: B, A, B, A
```

**Why it works in one statement:** for every row, the `CASE` reads the **old value** of `col`, so
rows changed from A to B are **not** flipped back again.

**Wrong way:** two separate updates (`A → B`, then `B → A`) – after the first one every row is B,
so the second turns everything into A.

In short: **one `UPDATE` with `CASE` swaps A and B** in a single pass.

---

##### 26. What is a temp table and a temp variable?

*(Asked 1×: Agoda 2024)*

==> **Temp table** – a table that exists only for your **session** (connection).

```sql
CREATE TEMP TABLE tmp_orders AS
SELECT * FROM orders WHERE order_date = CURRENT_DATE;

SELECT count(*) FROM tmp_orders;
```

- Visible **only to your session**; other sessions can have their own with the same name.
- **Dropped automatically** when the session ends. `ON COMMIT DROP` drops it at commit.
- Not written to WAL, so it is fast; use it to hold **intermediate results**.

**Temp variable** – PostgreSQL has no SQL Server-style table variables (`@var`). Variables are
declared inside **PL/pgSQL** code (function, procedure or `DO` block) and exist only while that
code runs.

```sql
DO $$
DECLARE
  total numeric;
BEGIN
  SELECT sum(amount) INTO total FROM orders;
  RAISE NOTICE 'Total = %', total;
END $$;
```

In short: a **temp table** holds many rows for the **session**; a **variable** holds one value
inside **PL/pgSQL code** only.

---

##### 27. What are stored procedures?

*(Asked 1×: Agoda 2024)*

==> A **stored procedure** is a block of SQL/PL/pgSQL code **saved in the database** and run with
`CALL`. Available since **PostgreSQL 11**.

```sql
CREATE PROCEDURE transfer(from_id int, to_id int, amt numeric)
LANGUAGE plpgsql
AS $$
BEGIN
  UPDATE accounts SET balance = balance - amt WHERE id = from_id;
  UPDATE accounts SET balance = balance + amt WHERE id = to_id;
  COMMIT;
END;
$$;

CALL transfer(1, 2, 500);
```

**Procedure vs function in PostgreSQL:**

```text
+------------------------+------------------------+--------------------------+
|                        | Procedure              | Function                 |
+========================+========================+==========================+
| Run with               | CALL                   | SELECT / inside a query  |
+------------------------+------------------------+--------------------------+
| Returns a value        | No (only OUT params)   | Yes                      |
+------------------------+------------------------+--------------------------+
| COMMIT / ROLLBACK      | Allowed inside         | Not allowed              |
+------------------------+------------------------+--------------------------+
```

**Benefits:** logic runs close to the data, fewer round trips, reusable.

In short: a procedure is **saved code you `CALL`**, and unlike a function it can **control
transactions**.

---

##### 28. Write an aggregate. Bonus: embed it into an extension and add testing.

*(Asked 1×: Adjust 2023)*

==> A custom **aggregate** needs a **state function** (called once per row) and a **state
type**. Example: `product()` multiplies all values.

**1. The aggregate**

```sql
CREATE FUNCTION product_step(state numeric, val numeric)
RETURNS numeric
LANGUAGE sql IMMUTABLE STRICT
AS $$ SELECT state * val $$;

CREATE AGGREGATE product(numeric) (
  SFUNC = product_step,
  STYPE = numeric
);

SELECT product(x) FROM (VALUES (2), (3), (4)) AS t(x);
-- 24
```

`STRICT` + no `INITCOND` → the first non-NULL value becomes the starting state, and NULLs are
skipped. Use `FINALFUNC` if the result needs a last step (e.g. sum / count for an average).

**2. Put it in an extension** – three files:

```text
my_agg.control      -> extension metadata
my_agg--1.0.sql     -> the CREATE FUNCTION + CREATE AGGREGATE above
Makefile            -> build/install with PGXS
```

```ini
# my_agg.control
comment = 'product aggregate'
default_version = '1.0'
relocatable = true
```

```makefile
EXTENSION = my_agg
DATA = my_agg--1.0.sql
REGRESS = my_agg_test
PG_CONFIG = pg_config
PGXS := $(shell $(PG_CONFIG) --pgxs)
include $(PGXS)
```

```bash
make install
psql -c "CREATE EXTENSION my_agg;"
```

**3. Add tests (pg_regress)**
- `sql/my_agg_test.sql` – test queries (`CREATE EXTENSION my_agg;`, normal values, NULLs, empty
  table).
- `expected/my_agg_test.out` – the expected output.
- Run `make installcheck` – it runs the SQL and compares output with the expected file.

In short: **state function + `CREATE AGGREGATE`**, package it with **control file + SQL script +
PGXS Makefile**, test with **pg_regress** (`make installcheck`).

---

##### 29. Write PostgreSQL queries to retrieve useful data from a complex backend.

*(Asked 1×: Fambo, SDE Intern)*

==> **Approach:**
1. **Understand the schema** – list tables and relationships (`\dt`, `\d orders` in psql).
2. **Join** related tables.
3. **Aggregate** (`COUNT`, `SUM`, `AVG`) with `GROUP BY`.
4. Use **CTEs** to break a complex query into steps and **window functions** for rankings.

**Example 1 – top 5 customers by spend in the last 30 days:**

```sql
SELECT c.name, COUNT(o.id) AS orders, SUM(o.amount) AS total_spent
FROM customers c
JOIN orders o ON o.customer_id = c.id
WHERE o.created_at >= now() - interval '30 days'
GROUP BY c.id, c.name
ORDER BY total_spent DESC
LIMIT 5;
```

**Example 2 – best-selling product in each category (CTE + window function):**

```sql
WITH sales AS (
  SELECT p.category, p.name, SUM(oi.quantity) AS sold
  FROM order_items oi
  JOIN products p ON p.id = oi.product_id
  GROUP BY p.category, p.name
)
SELECT category, name, sold
FROM (
  SELECT *, RANK() OVER (PARTITION BY category ORDER BY sold DESC) AS rnk
  FROM sales
) ranked
WHERE rnk = 1;
```

In short: **understand the schema → join → aggregate → use CTEs and window functions** for
multi-step questions.

---

##### 30. Why did you choose PostgreSQL?

*(Asked 1×: SAP Labs 2024)*

==> **Sample answer:**

"I chose PostgreSQL because:
- **Reliable** – fully **ACID**, with WAL for crash safety, so data is not lost.
- **Advanced data types** – **JSONB**, arrays, UUID, ranges; I can store structured and
  semi-structured data in one database.
- **Strong SQL** – CTEs, window functions, full-text search, UPSERT.
- **Good concurrency** – **MVCC**, so readers don't block writers.
- **Extensible** – extensions like **PostGIS** (maps) and **pgvector** (vector search).
- **Open source** – free, no licence cost, large community.
- **Scales** – indexes of many types, partitioning, replication."

In short: PostgreSQL is **reliable, feature-rich, extensible and free**.

---

##### 31. What is the difference between RDBMS and non-RDBMS?

*(Asked 1×: SAP Labs 2024)*

==> An **RDBMS** (like PostgreSQL) stores data in **tables with rows and columns** and links them
with **keys**. A **non-RDBMS (NoSQL)** stores data in other shapes: **documents, key-value pairs,
wide columns or graphs**.

```text
+------------------+-------------------------------+----------------------------------+
|                  | RDBMS (e.g. PostgreSQL)       | Non-RDBMS (NoSQL)                |
+==================+===============================+==================================+
| Data model       | Tables, rows, columns         | Documents, key-value, column,    |
|                  |                               | graph                            |
+------------------+-------------------------------+----------------------------------+
| Schema           | Fixed, defined before insert  | Flexible, can change per record  |
+------------------+-------------------------------+----------------------------------+
| Query language   | SQL, with JOINs               | Database-specific API/query      |
+------------------+-------------------------------+----------------------------------+
| Transactions     | Full ACID                     | Often limited / eventual         |
|                  |                               | consistency                      |
+------------------+-------------------------------+----------------------------------+
| Scaling          | Mostly vertical (+ replicas,  | Built for horizontal scaling     |
|                  | partitioning)                 | (sharding)                       |
+------------------+-------------------------------+----------------------------------+
| Best for         | Related data, money, orders   | Huge volume, changing structure, |
|                  |                               | simple lookups                   |
+------------------+-------------------------------+----------------------------------+
```

In short: **RDBMS = structured tables + SQL + ACID**; **non-RDBMS = flexible models + easy
horizontal scaling**.

---

##### 32. Describe SQL to someone who doesn't know SQL.

*(Asked 1×: PGX 2023)*

==> "Imagine a big **Excel workbook**. Each **sheet** is a **table** – like `Employees` – with
**columns** (name, city, salary) and **rows** (one per employee).

**SQL** (Structured Query Language) is the **language you use to talk to the database**. You
write a sentence that is almost English, and the database answers.

```sql
SELECT name FROM employees WHERE city = 'Pune';
```

This reads as: 'show me the **names** of employees **who live in Pune**.'

With SQL you can do four basic things:
- **SELECT** – read data
- **INSERT** – add data
- **UPDATE** – change data
- **DELETE** – remove data"

In short: SQL is a **simple, English-like language to ask questions and change data in
tables**.
