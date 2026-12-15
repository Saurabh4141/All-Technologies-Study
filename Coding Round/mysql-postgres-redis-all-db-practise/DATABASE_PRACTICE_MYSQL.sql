-- Practice tables for DATABASE_INTERVIEW_PLAN.md (MySQL 8)
-- Run the whole file once. It creates the tables and adds sample data.
-- Some rows use dates relative to today (CURDATE()), so the "last 30 days",
-- "last month" and "this month" queries always return rows. Re-run the file
-- if you practise again in a later month.

CREATE DATABASE IF NOT EXISTS interview_practice;
USE interview_practice;

DROP TABLE IF EXISTS student_courses;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS courses;
DROP TABLE IF EXISTS order_audit;
DROP TABLE IF EXISTS sessions;
DROP TABLE IF EXISTS posts;
DROP TABLE IF EXISTS accounts;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS t;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS users;

-- ---------- Tables ----------

CREATE TABLE departments (
  id   INT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(50) NOT NULL
);

CREATE TABLE employees (
  id         INT PRIMARY KEY AUTO_INCREMENT,
  name       VARCHAR(50) NOT NULL,
  salary     DECIMAL(10,2) NOT NULL,
  dept_id    INT NULL,
  manager_id INT NULL,
  hire_date  DATE NOT NULL,
  FOREIGN KEY (dept_id)    REFERENCES departments(id),
  FOREIGN KEY (manager_id) REFERENCES employees(id)
);

CREATE TABLE customers (
  id         INT PRIMARY KEY AUTO_INCREMENT,
  name       VARCHAR(50) NOT NULL,
  email      VARCHAR(100) NOT NULL,       -- not UNIQUE on purpose, to practise finding duplicates
  city       VARCHAR(50),
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE orders (
  id          INT PRIMARY KEY AUTO_INCREMENT,
  customer_id INT NOT NULL,
  amount      DECIMAL(10,2) NOT NULL,
  status      VARCHAR(20) NOT NULL,       -- paid / cancelled / pending
  created_at  DATETIME NOT NULL,
  FOREIGN KEY (customer_id) REFERENCES customers(id),
  INDEX (customer_id, created_at)
);

CREATE TABLE products (
  id    INT PRIMARY KEY AUTO_INCREMENT,
  name  VARCHAR(50) NOT NULL,
  stock INT NOT NULL
);

CREATE TABLE order_items (
  order_id   INT NOT NULL,
  product_id INT NOT NULL,
  quantity   INT NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,     -- price at the time of buying
  PRIMARY KEY (order_id, product_id),
  FOREIGN KEY (order_id)   REFERENCES orders(id),
  FOREIGN KEY (product_id) REFERENCES products(id)
);

CREATE TABLE users (
  id    INT PRIMARY KEY AUTO_INCREMENT,
  name  VARCHAR(50) NOT NULL,
  email VARCHAR(100) NOT NULL,
  phone VARCHAR(20) NULL
);

CREATE TABLE t (
  id  INT PRIMARY KEY,
  col CHAR(1) NOT NULL
);

CREATE TABLE accounts (
  id      INT PRIMARY KEY AUTO_INCREMENT,
  name    VARCHAR(50) NOT NULL,
  balance DECIMAL(10,2) NOT NULL CHECK (balance >= 0)
);

CREATE TABLE order_audit (
  id         INT PRIMARY KEY AUTO_INCREMENT,
  order_id   INT NOT NULL,
  old_status VARCHAR(20),
  new_status VARCHAR(20),
  changed_at DATETIME NOT NULL
);

CREATE TABLE students (
  id   INT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(50) NOT NULL
);

CREATE TABLE courses (
  id    INT PRIMARY KEY AUTO_INCREMENT,
  title VARCHAR(50) NOT NULL
);

CREATE TABLE sessions (
  id         INT PRIMARY KEY AUTO_INCREMENT,
  user_id    INT NOT NULL,
  created_at DATETIME NOT NULL,
  expires_at DATETIME NOT NULL,
  revoked_at DATETIME NULL,
  FOREIGN KEY (user_id) REFERENCES users(id),
  INDEX (user_id)
);

CREATE TABLE posts (
  id           INT PRIMARY KEY AUTO_INCREMENT,
  platform     VARCHAR(20) NOT NULL,       -- linkedin / twitter / medium
  title        VARCHAR(100) NOT NULL,
  published_at DATETIME NOT NULL,
  INDEX (platform, published_at)
);

CREATE TABLE bookings (
  id           INT PRIMARY KEY AUTO_INCREMENT,
  room_id      INT NOT NULL,
  booking_date DATE NOT NULL
);

-- ---------- Sample data ----------

-- Marketing (id 4) has no employees.
INSERT INTO departments (id, name) VALUES
(1, 'Engineering'),
(2, 'Sales'),
(3, 'HR'),
(4, 'Marketing');

-- Engineering has 6 people (for HAVING COUNT(*) > 5).
-- Priya and Amit have the same salary (for RANK vs DENSE_RANK and "same salary").
-- Rahul earns more than his manager Priya; Pooja earns more than her manager Neha.
-- Rohan has no department.
-- Reporting to manager 1 (Ravi): Priya, Amit, Rohan directly; Sneha, Rahul, Kiran indirectly.
INSERT INTO employees (id, name, salary, dept_id, manager_id, hire_date) VALUES
(1,  'Ravi',   150000, 1,    NULL, '2019-01-10'),
(2,  'Priya',  120000, 1,    1,    '2020-03-15'),
(3,  'Amit',   120000, 1,    1,    '2020-07-01'),
(4,  'Sneha',   95000, 1,    2,    '2021-02-20'),
(5,  'Rahul',  130000, 1,    2,    '2021-06-11'),
(6,  'Kiran',   80000, 1,    2,    '2022-09-05'),
(7,  'Neha',    90000, 2,    NULL, '2019-11-25'),
(8,  'Arjun',   70000, 2,    7,    '2022-01-17'),
(9,  'Pooja',   95000, 2,    7,    '2021-08-30'),
(10, 'Vikas',   60000, 3,    NULL, '2020-05-12'),
(11, 'Anjali',  55000, 3,    10,   '2023-04-03'),
(12, 'Rohan',   50000, NULL, 1,    '2024-01-08');

-- Meghna joined 10 days ago (for "joined in the last 30 days").
INSERT INTO employees (id, name, salary, dept_id, manager_id, hire_date) VALUES
(13, 'Meghna',  65000, 3,    10,   CURDATE() - INTERVAL 10 DAY);

-- Dev has the same email as Meera, and Aditya the same as Karan (duplicates).
-- Tanvi, Dev and Aditya have no orders (so you can delete the duplicates without a foreign key error).
INSERT INTO customers (id, name, email, city, created_at) VALUES
(1, 'Saurabh', 'saurabh@example.com', 'Pune',   '2025-12-01 10:00:00'),
(2, 'Meera',   'meera@example.com',   'Mumbai', '2025-12-03 11:30:00'),
(3, 'Karan',   'karan@example.com',   'Delhi',  '2025-12-10 09:15:00'),
(4, 'Isha',    'isha@example.com',    'Pune',   '2025-12-15 14:45:00'),
(5, 'Dev',     'meera@example.com',   'Nagpur', '2025-12-20 16:00:00'),
(6, 'Tanvi',   'tanvi@example.com',   'Pune',   '2026-01-02 12:00:00'),
(7, 'Aditya',  'karan@example.com',   'Mumbai', '2026-01-05 18:20:00');

-- Orders across January, February and March 2026 (for monthly revenue and LAG).
-- Saurabh ordered on 10, 11 and 12 February (3 days in a row).
INSERT INTO orders (id, customer_id, amount, status, created_at) VALUES
(1,  1, 2500, 'paid',      '2026-01-05 10:00:00'),
(2,  2, 1200, 'paid',      '2026-01-12 13:20:00'),
(3,  3,  800, 'cancelled', '2026-01-20 17:05:00'),
(4,  1, 1500, 'paid',      '2026-02-10 09:30:00'),
(5,  1,  700, 'paid',      '2026-02-11 18:00:00'),
(6,  1,  950, 'pending',   '2026-02-12 12:15:00'),
(7,  4, 3000, 'paid',      '2026-02-15 11:40:00'),
(8,  2,  450, 'cancelled', '2026-02-20 19:10:00'),
(9,  3, 2200, 'paid',      '2026-03-02 10:25:00'),
(10, 3, 1800, 'paid',      '2026-03-03 15:50:00'),
(11, 2,  600, 'paid',      '2026-03-04 08:45:00'),
(12, 4, 1300, 'paid',      '2026-03-18 20:30:00');

-- Orders in last month and this month, based on today's date.
-- Saurabh: 4 orders last month (for "more than 3 orders in the last month").
-- Isha: ordered last month but not this month.
-- IDs 13 and 14 are skipped on purpose (for "find missing IDs").
INSERT INTO orders (id, customer_id, amount, status, created_at) VALUES
(15, 1,  400, 'paid', DATE_FORMAT(CURDATE() - INTERVAL 1 MONTH, '%Y-%m-01') + INTERVAL 1 DAY),
(16, 1,  650, 'paid', DATE_FORMAT(CURDATE() - INTERVAL 1 MONTH, '%Y-%m-01') + INTERVAL 4 DAY),
(17, 1,  300, 'paid', DATE_FORMAT(CURDATE() - INTERVAL 1 MONTH, '%Y-%m-01') + INTERVAL 8 DAY),
(18, 1,  900, 'paid', DATE_FORMAT(CURDATE() - INTERVAL 1 MONTH, '%Y-%m-01') + INTERVAL 19 DAY),
(19, 4, 1100, 'paid', DATE_FORMAT(CURDATE() - INTERVAL 1 MONTH, '%Y-%m-01') + INTERVAL 10 DAY),
(20, 1,  500, 'paid', DATE_FORMAT(CURDATE(), '%Y-%m-01')),
(21, 2,  750, 'paid', DATE_FORMAT(CURDATE(), '%Y-%m-01'));

-- Phone has only 1 left (for the "last item in stock" query).
INSERT INTO products (id, name, stock) VALUES
(1, 'Laptop',     5),
(2, 'Phone',      1),
(3, 'Headphones', 0),
(4, 'Keyboard',  25),
(5, 'Mouse',     40);

-- Items for orders 1-12 (for "percentage of total sales" and "top 3 products every month").
-- Each order's items add up to that order's amount.
-- In February, Laptop, Headphones and Keyboard tie on 3 units (DENSE_RANK gives more than 3 rows).
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1,  1, 1, 1500), (1,  2, 1, 1000),
(2,  2, 1, 1000), (2,  4, 1,  200),
(3,  3, 2,  300), (3,  5, 4,   50),
(4,  1, 1, 1500),
(5,  3, 2,  300), (5,  5, 2,   50),
(6,  3, 1,  300), (6,  4, 2,  200), (6,  5, 5,   50),
(7,  1, 2, 1500),
(8,  4, 1,  200), (8,  5, 5,   50),
(9,  1, 1, 1500), (9,  3, 1,  300), (9,  4, 2,  200),
(10, 2, 1, 1000), (10, 4, 4,  200),
(11, 3, 2,  300),
(12, 2, 1, 1000), (12, 5, 6,   50);

-- For SUBSTRING, REPLACE and CHAR_LENGTH practice.
-- Saurabh Gaikwad and Rahul Deshpande tie for the longest name (15 characters).
-- Amit Kumar has exactly 10 characters (not "more than 10").
-- Phones: hyphens, a space, too short, and one NULL.
INSERT INTO users (id, name, email, phone) VALUES
(1, 'Saurabh Gaikwad', 'saurabh@gmail.com',  '987-654-3210'),
(2, 'Priya',           'priya@outlook.com',  '9876500001'),
(3, 'Amit Kumar',      'amit@gmail.com',     '98765 43210'),
(4, 'Neha Sharma',     'neha@yahoo.com',     '98765432'),
(5, 'Rahul Deshpande', 'rahul@gmail.com',    '9123456789'),
(6, 'Isha',            'isha@example.com',   NULL);

-- ---------- Extra tables for the other SQL examples in the plan ----------

-- "Swap A and B in one query": UPDATE t SET col = ...
INSERT INTO t (id, col) VALUES
(1, 'A'), (2, 'B'), (3, 'A'), (4, 'B'), (5, 'A');

-- Transactions and "transfer money" examples. Account 2 has only 100,
-- so "WHERE balance >= 500" fails for it.
INSERT INTO accounts (id, name, balance) VALUES
(1, 'Saurabh', 5000),
(2, 'Meera',    100),
(3, 'Karan',   2000);

-- Trigger example: order_audit starts empty. Create the trigger from the plan,
-- then run: UPDATE orders SET status = 'cancelled' WHERE id = 12;
-- and check: SELECT * FROM order_audit;

-- Many-to-many: students and courses exist. Create student_courses yourself
-- (the plan's answer), then insert enrolments.
INSERT INTO students (id, name) VALUES
(1, 'Riya'), (2, 'Om'), (3, 'Sara');
INSERT INTO courses (id, title) VALUES
(1, 'SQL Basics'), (2, 'Node.js'), (3, 'Redis');

-- Gatehouse sessions: user 1 has 3 sessions (one already revoked) for "sign out everywhere":
-- UPDATE sessions SET revoked_at = <now> WHERE user_id = 1 AND revoked_at IS NULL;
-- (Dates are relative to now.)

INSERT INTO sessions (id, user_id, created_at, expires_at, revoked_at) VALUES
(1, 1, NOW() - INTERVAL 2 DAY,  NOW() + INTERVAL 5 DAY, NULL),
(2, 1, NOW() - INTERVAL 1 DAY,  NOW() + INTERVAL 6 DAY, NULL),
(3, 1, NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 5 DAY),
(4, 2, NOW() - INTERVAL 1 DAY,  NOW() + INTERVAL 6 DAY, NULL);

-- 2 LinkedIn posts today, 1 yesterday.
INSERT INTO posts (id, platform, title, published_at) VALUES
(1, 'linkedin', 'Indexes in 5 minutes',   CURDATE() + INTERVAL 9 HOUR),
(2, 'linkedin', 'Why I moved to Postgres', CURDATE() + INTERVAL 11 HOUR),
(3, 'linkedin', 'Redis caching basics',   CURDATE() - INTERVAL 1 DAY + INTERVAL 10 HOUR),
(4, 'twitter',  'Tip: EXPLAIN ANALYZE',   CURDATE() + INTERVAL 8 HOUR);

-- Room 101 is already booked twice on the same date: remove one row, then add the UNIQUE constraint.
INSERT INTO bookings (id, room_id, booking_date) VALUES
(1, 101, '2026-12-20'),
(2, 101, '2026-12-20'),
(3, 102, '2026-12-20'),
(4, 101, '2026-12-21');
