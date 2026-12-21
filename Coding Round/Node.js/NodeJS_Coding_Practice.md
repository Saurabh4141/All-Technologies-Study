# Node.js Coding Interview Plan — Developer (3–6 years)

| **Level** | **Meaning** | **Time to give** |
| --- | --- | --- |
| 🔴 **Must know** | Core live coding (5–15 min) | ~60% |
| 🟡 **Often asked** | Advanced practical tasks (15–30 min) | ~30% |
| ⚪ **Rare / additional** | Specialized tasks or machine coding (45–90 min for assignments) | ~10% |

Finish Must know first. Experience labels indicate suggested depth, not eligibility. Times and priorities are study estimates, not verified interview statistics. Coding only.

Node.js 22 / CommonJS. Save each answer as `app.cjs`, run `node app.cjs` (or `node --test app.cjs` for tests). Install Express with `npm install express@5`; extra dependencies are listed per exercise. Stop the previous server before using port 3000. API paths use http://localhost:3000. PostgreSQL exercises need a running database and DATABASE_URL; use a fresh practice schema. In PowerShell set variables using `$env:JWT_SECRET = "your-long-random-secret"` or `$env:DATABASE_URL = "postgresql://user:password@localhost:5432/practice"`. Demo storage is not production persistence.

---

## 🔴 MUST KNOW — Live coding

##### 1. [3–5 years] Run independent operations in parallel

**ANS :**

```javascript
async function getUsers() { return ['Amit', 'Saurabh']; }
async function getOrders() { return [101, 102]; }

async function main() {
  const [users, orders] = await Promise.all([getUsers(), getOrders()]);
  console.log({ users, orders });
}

main().catch(console.error);
```

How it works:
- `Promise.all` starts both calls at the same time and waits for both to finish.
- If one call fails, `Promise.all` fails, but the other call is not stopped.

##### 2. [3–5 years] Create a GET API with route and query parameters

**ANS :**

```javascript
const express = require('express');
const app = express();
app.use(express.json());

app.get('/users/:id', (req, res) => {
  res.json({
    id: req.params.id,               // from the path: /users/42
    search: req.query.search ?? ''   // from the query: ?search=phone
  });
});

app.listen(3000, () => console.log('Server running on port 3000'));
```

Test: `GET http://localhost:3000/users/42?search=phone`

How it works:
- `req.params` holds values from the path (`:id`).
- `req.query` holds values after `?` in the URL.

##### 3. [3–5 years] Create a POST API with input validation

**ANS :**

```javascript
const express = require('express');
const app = express();
app.use(express.json());

const users = [];

async function createUser(data) {
  const user = { id: users.length + 1, ...data };
  users.push(user);
  return user;
}

app.post('/users', async (req, res) => {
  const name = req.body?.name;

  // Validate first
  if (typeof name !== 'string' || !name.trim()) {
    return res.status(400).json({ error: 'Name required' });
  }

  const user = await createUser({ name: name.trim() });
  res.status(201).json(user);
});

app.listen(3000, () => console.log('Server running on port 3000'));
```

How it works:
- `express.json()` reads the JSON body into `req.body`.
- Bad input returns **400**. A new user returns **201 Created**.

##### 4. [3–5 years] Write centralized Express error middleware

**ANS :**

```javascript
const express = require('express');
const app = express();
app.use(express.json());

app.get('/error', async (req, res) => {
  throw new Error('Example failure');
});

// Error middleware: 4 arguments, registered after all routes
app.use((err, req, res, next) => {
  if (res.headersSent) return next(err);
  console.error(err);
  res.status(500).json({ error: 'Internal server error' });
});

app.listen(3000, () => console.log('Server running on port 3000'));
```

How it works:
- Express knows it is error middleware because it has **4 arguments** `(err, req, res, next)`.
- In Express 5, an error thrown inside an `async` route reaches this middleware automatically.

##### 5. [3–5 years] Write authentication middleware using a supplied token verifier

**ANS :**

```javascript
const express = require('express');
const app = express();
app.use(express.json());

// Demo verifier only; replace with real token verification in production.
async function verifyToken(token) {
  return token === 'demo-token' ? { id: 1 } : null;
}

async function authenticate(req, res, next) {
  // Read "Bearer <token>" from the Authorization header
  const header = req.headers.authorization ?? '';
  const token = /^Bearer (\S+)$/i.exec(header)?.[1];
  if (!token) return res.sendStatus(401);

  const user = await verifyToken(token); // null means invalid token
  if (!user) return res.sendStatus(401);

  req.user = user;  // pass the user to the next handler
  next();
}

app.get('/profile', authenticate, (req, res) => res.json(req.user));

app.listen(3000, () => console.log('Server running on port 3000'));
```

How it works:
- No token or a bad token returns **401 Unauthorized**.
- A good token saves the user on `req.user` and calls `next()`.

##### 6. [3–5 years] Write a unit test using the built-in Node.js test runner

**ANS :**

```javascript
const test = require('node:test');
const assert = require('node:assert/strict');

test('adds two numbers', () => {
  assert.equal(2 + 3, 5);
});
```

Run: `node --test app.cjs`

How it works:
- `node:test` is built into Node.js, so you don't need to install anything.
- `assert.equal` fails the test if the two values are not equal.

##### 7. [3–5 years] Write request logging middleware

**ANS :**

Install: `npm install express@5`

```javascript
const express = require('express');
const app = express();
app.use(express.json());

app.use((req, res, next) => {
  const start = process.hrtime.bigint();

  // 'finish' fires when the response has been sent
  res.once('finish', () => {
    const ms = Number(process.hrtime.bigint() - start) / 1e6;
    console.log(req.method, req.path, res.statusCode, ms, 'ms');
  });

  next();
});

app.get('/health', (req, res) => res.json({ ok: true }));

app.listen(3000, () => console.log('Server running on port 3000'));
```

Test: GET /health, then look at the terminal.

How it works:
- Save the start time, then log the method, path, status and time taken when the response finishes.

##### 8. [3–5 years] Implement reusable request validation middleware

**ANS :**

Install: `npm install express@5`

```javascript
const express = require('express');
const app = express();
app.use(express.json());

function validateName(req, res, next) {
  const name = req.body?.name;
  if (typeof name !== 'string' || !name.trim()) {
    return res.status(400).json({ error: 'Name required' });
  }
  next();
}

// Reuse validateName on any route that needs it
app.post('/users', validateName, (req, res) => {
  res.status(201).json({ name: req.body.name.trim() });
});

app.listen(3000, () => console.log('Server running on port 3000'));
```

Test: POST /users with `{}` returns 400.

How it works:
- The check sits in its own function, so you can add it to many routes.
- Bad input stops at **400**. Good input goes on with `next()`.

##### 9. [3–5 years] Create a PATCH API to update a user

**ANS :**

```javascript
const express = require('express');
const app = express();
app.use(express.json());

const user = { id: 1, name: 'Amit' };

app.patch('/users/:id', (req, res) => {
  if (req.params.id !== '1') return res.sendStatus(404);

  const name = req.body?.name;
  if (typeof name !== 'string' || !name.trim()) return res.sendStatus(400);

  user.name = name.trim();   // update only the sent field
  res.json(user);
});

app.listen(3000, () => console.log('Server running on port 3000'));
```

Test: PATCH /users/1 with `{"name":"Neha"}` → 200, updated user.

How it works:
- **PATCH** changes only the fields you send. PUT replaces the whole object.
- The user is not found → **404**. Bad input → **400**.

##### 10. [3–5 years] Create a DELETE API

**ANS :**

```javascript
const express = require('express');
const app = express();
app.use(express.json());

const users = new Map([['1', { name: 'Amit' }]]);

app.delete('/users/:id', (req, res) => {
  const deleted = users.delete(req.params.id); // true if it existed
  res.sendStatus(deleted ? 204 : 404);
});

app.listen(3000, () => console.log('Server running on port 3000'));
```

Test: DELETE /users/1 → 204; repeat → 404.

How it works:
- **204 No Content** means it was deleted and there is no body to send.
- `Map.delete` returns `false` if the id did not exist, so we send **404**.

##### 11. [3–5 years] Paginate an array of users

**ANS :**

```javascript
const express = require('express');
const app = express();
app.use(express.json());

const users = [{ name: 'Amit', active: true }, { name: 'Neha', active: false }];

app.get('/users', (req, res) => {
  const page = Number(req.query.page ?? 1);
  const limit = Number(req.query.limit ?? 2);

  const validPage = Number.isSafeInteger(page) && page >= 1;
  const validLimit = Number.isSafeInteger(limit) && limit >= 1 && limit <= 100;
  if (!validPage || !validLimit) return res.sendStatus(400);

  const start = (page - 1) * limit;
  res.json({ total: users.length, data: users.slice(start, start + limit) });
});

app.listen(3000, () => console.log('Server running on port 3000'));
```

Test: GET /users?page=2&limit=1 → Neha

How it works:
- Start index = `(page - 1) * limit`. `slice` returns only that page.
- Limit the page size (max 100) so nobody can ask for everything at once.

##### 12. [3–5 years] Search users by name

**ANS :**

```javascript
const express = require('express');
const app = express();
app.use(express.json());

const users = [{ name: 'Amit', active: true }, { name: 'Neha', active: false }];

app.get('/users', (req, res) => {
  const search = req.query.search ?? '';
  if (typeof search !== 'string') return res.sendStatus(400);

  const text = search.toLowerCase();
  res.json(users.filter(u => u.name.toLowerCase().includes(text)));
});

app.listen(3000, () => console.log('Server running on port 3000'));
```

Test: GET /users?search=neh → Neha

How it works:
- Change both sides to lowercase so the search ignores case.
- `includes` matches any part of the name.

##### 13. [3–5 years] Filter active users

**ANS :**

```javascript
const express = require('express');
const app = express();
app.use(express.json());

const users = [{ name: 'Amit', active: true }, { name: 'Neha', active: false }];

app.get('/users', (req, res) => {
  res.json(users.filter(u => u.active));
});

app.listen(3000, () => console.log('Server running on port 3000'));
```

Test: GET /users → Amit

How it works:
- `filter` keeps only the users where `active` is `true`.

##### 14. [3–5 years] Sort users by name

**ANS :**

```javascript
const express = require('express');
const app = express();
app.use(express.json());

const users = [{ name: 'Amit', active: true }, { name: 'Neha', active: false }];

app.get('/users', (req, res) => {
  const sort = req.query.sort ?? 'asc';
  if (!['asc', 'desc'].includes(sort)) return res.sendStatus(400);

  const direction = sort === 'asc' ? 1 : -1;
  const sorted = [...users].sort((a, b) => direction * a.name.localeCompare(b.name));
  res.json(sorted);
});

app.listen(3000, () => console.log('Server running on port 3000'));
```

Test: GET /users?sort=desc → Neha, Amit

How it works:
- `[...users]` makes a copy, so the original array is not changed.
- `localeCompare` compares text. Multiplying by `-1` reverses the order.

##### 15. [3–5 years] Hash a password using bcrypt

**ANS :**

Install: `npm install bcrypt`. Output: a salted bcrypt hash (different on each run).

```javascript
const bcrypt = require('bcrypt');

async function main() {
  const hash = await bcrypt.hash('DemoPass123', 12); // 12 = cost (salt rounds)
  console.log(hash);
}

main().catch(console.error);
```

How it works:
- bcrypt adds a random **salt**, so the same password gives a different hash each time.
- A higher cost makes hashing slower, which makes guessing passwords harder.

##### 16. [3–5 years] Verify a password using bcrypt

**ANS :**

Install: `npm install bcrypt`.

```javascript
const bcrypt = require('bcrypt');

async function main() {
  const hash = await bcrypt.hash('DemoPass123', 12);

  console.log(await bcrypt.compare('DemoPass123', hash)); // true
  console.log(await bcrypt.compare('wrong', hash));       // false
}

main().catch(console.error);
```

How it works:
- You can't turn a hash back into the password. `compare` hashes the typed password again and checks if it matches.

##### 17. [3–5 years] Generate a JWT

**ANS :**

Install: `npm install jsonwebtoken`. Set JWT_SECRET to a strong random secret of at least 32 characters. Output: a signed token.

```javascript
const jwt = require('jsonwebtoken');

const secret = process.env.JWT_SECRET;
if (!secret || secret.length < 32) throw new Error('Set JWT_SECRET');

const token = jwt.sign(
  { sub: '1' },                              // payload: user id
  secret,
  { algorithm: 'HS256', expiresIn: '15m' }   // token expires in 15 minutes
);
console.log(token);
```

How it works:
- `jwt.sign` creates a token from the payload and signs it with the secret.
- Keep tokens short-lived with `expiresIn`.

##### 18. [3–5 years] Verify a JWT

**ANS :**

Install: `npm install jsonwebtoken`. The random key is only for this standalone demo.

```javascript
const jwt = require('jsonwebtoken');
const { randomBytes } = require('node:crypto');

const secret = randomBytes(32);
const token = jwt.sign({ sub: '1' }, secret, { algorithm: 'HS256', expiresIn: '15m' });

const payload = jwt.verify(token, secret, { algorithms: ['HS256'] });
console.log(payload.sub); // 1
```

How it works:
- `jwt.verify` checks the signature and the expiry time. If either is wrong, it **throws an error**.
- Always pass `algorithms`, so only the algorithm you expect is accepted.

##### 19. [3–5 years] Create a registration API

**ANS :**

Install: `npm install express@5 bcrypt`. Test: POST /register with email and password → 201; duplicate → 409. Demo in-memory storage.

```javascript
const express = require('express');
const bcrypt = require('bcrypt');
const app = express();
app.use(express.json());

const users = new Map(); // email -> password hash

app.post('/register', async (req, res) => {
  const { email, password } = req.body ?? {};

  const validEmail = typeof email === 'string' && email.includes('@');
  const validPassword = typeof password === 'string'
    && password.length >= 8
    && Buffer.byteLength(password) <= 72;   // bcrypt uses only 72 bytes
  if (!validEmail || !validPassword) return res.sendStatus(400);

  const key = email.trim().toLowerCase();
  const hash = await bcrypt.hash(password, 12);

  if (users.has(key)) return res.sendStatus(409); // email already used
  users.set(key, hash);
  res.sendStatus(201);
});

app.listen(3000, () => console.log('Server running on port 3000'));
```

How it works:
- Check the input, then save **only the hash**, never the plain password.
- If the email is already used, return **409 Conflict**.

##### 20. [3–5 years] Create a login API

**ANS :**

Install: `npm install express@5 bcrypt jsonwebtoken`. Set JWT_SECRET (32+ random characters). Test: POST /login with demo@example.com and DemoPass123 → token. Demo in-memory storage.

```javascript
const express = require('express');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const app = express();
app.use(express.json());

const users = new Map(); // email -> password hash

const secret = process.env.JWT_SECRET;
if (!secret || secret.length < 32) throw new Error('Set JWT_SECRET (at least 32 characters)');

app.post('/login', async (req, res) => {
  const { email, password } = req.body ?? {};
  if (typeof email !== 'string' || typeof password !== 'string'
      || Buffer.byteLength(password) > 72) {
    return res.sendStatus(400);
  }

  const key = email.trim().toLowerCase();
  const hash = users.get(key);

  // Same 401 for "no user" and "wrong password"
  if (!hash || !(await bcrypt.compare(password, hash))) return res.sendStatus(401);

  const token = jwt.sign({ sub: key }, secret, { algorithm: 'HS256', expiresIn: '15m' });
  res.json({ token });
});

async function start() {
  users.set('demo@example.com', await bcrypt.hash('DemoPass123', 12)); // demo user
  app.listen(3000, () => console.log('Server running on port 3000'));
}

start().catch(console.error);
```

How it works:
- Find the user, compare the password with bcrypt, and return a JWT if they match.
- Use the same **401** for a wrong email and a wrong password, so attackers can't find out which emails exist.

##### 21. [3–5 years] Write JWT authentication middleware

**ANS :**

Install: `npm install express@5 jsonwebtoken`. Set JWT_SECRET (32+ random characters). The printed token is for local practice only.

Test: GET /profile with `Authorization: Bearer <printed token>` → 200; without → 401.

```javascript
const express = require('express');
const jwt = require('jsonwebtoken');
const app = express();
app.use(express.json());

const secret = process.env.JWT_SECRET;
if (!secret || secret.length < 32) throw new Error('Set JWT_SECRET');

function auth(req, res, next) {
  try {
    const token = req.get('authorization')?.match(/^Bearer (\S+)$/i)?.[1];
    req.user = jwt.verify(token, secret, { algorithms: ['HS256'] });
  } catch {
    return res.sendStatus(401); // missing, wrong or expired token
  }
  next();
}

console.log('Demo token:', jwt.sign({ sub: '1' }, secret, { algorithm: 'HS256', expiresIn: '15m' }));

app.get('/profile', auth, (req, res) => res.json({ id: req.user.sub }));

app.listen(3000, () => console.log('Server running on port 3000'));
```

How it works:
- Take the token from the `Authorization: Bearer ...` header.
- `jwt.verify` throws on a bad token, so the `catch` returns **401**.

##### 22. [3–5 years] Write role-based authorization middleware

**ANS :**

```javascript
const express = require('express');
const app = express();
app.use(express.json());

// Returns a middleware that allows only the given role
function allow(role) {
  return (req, res, next) => {
    if (req.user?.role === role) return next();
    res.sendStatus(403);
  };
}

// Simulate a trusted authentication middleware for this exercise.
app.use((req, res, next) => {
  req.user = { role: 'admin' };
  next();
});

app.get('/admin', allow('admin'), (req, res) => res.json({ ok: true }));

app.listen(3000, () => console.log('Server running on port 3000'));
```

Test: GET /admin → 200; change the demo role to `user` → 403. This is not real authentication.

How it works:
- `allow('admin')` checks the role of the logged-in user.
- A wrong role returns **403 Forbidden** (we know who you are, but you are not allowed).

##### 23. [3–5 years] Fetch a user using a parameterized PostgreSQL query

**ANS :**

Install: `npm install express@5 pg`. Set DATABASE_URL. SQL: `CREATE TABLE users(id SERIAL PRIMARY KEY,name TEXT NOT NULL); INSERT INTO users(name) VALUES('Amit');`

Test: GET /users/1 → seeded user.

```javascript
const express = require('express');
const { Pool } = require('pg');
const app = express();
app.use(express.json());

const pool = new Pool({ connectionString: process.env.DATABASE_URL });

app.get('/users/:id', async (req, res) => {
  if (!/^\d+$/.test(req.params.id)) return res.sendStatus(400);

  // $1 is a placeholder; the value is sent separately
  const { rows } = await pool.query('SELECT id, name FROM users WHERE id = $1', [req.params.id]);

  if (!rows.length) return res.sendStatus(404);
  res.json(rows[0]);
});

app.listen(3000, () => console.log('Server running on port 3000'));
```

How it works:
- `$1` is a placeholder. The value goes in a separate array, so user input never becomes part of the SQL. This stops **SQL injection**.

##### 24. [3–5 years] Write an integration test for an Express API

**ANS :**

Install: `npm install express@5 supertest`

```javascript
const express = require('express');
const request = require('supertest');
const { test } = require('node:test');

const app = express();
app.use(express.json());

app.post('/users', (req, res) => {
  if (typeof req.body?.name !== 'string') return res.sendStatus(400);
  res.status(201).json({ name: req.body.name });
});

test('creates user', async () => {
  await request(app).post('/users').send({ name: 'Amit' }).expect(201, { name: 'Amit' });
});

test('rejects missing name', async () => {
  await request(app).post('/users').send({}).expect(400);
});
```

Run `node --test app.cjs`.

How it works:
- `supertest` sends real HTTP requests to the app without starting it on a port.
- `.expect()` checks the status code and the response body.

##### 25. [5–6 years] Implement API rate limiting

**ANS :**

Install: `npm install express@5 express-rate-limit`

```javascript
const express = require('express');
const { rateLimit } = require('express-rate-limit');
const app = express();
app.use(express.json());

app.use(rateLimit({
  windowMs: 60000,          // 1 minute
  limit: 10,                // max 10 requests per IP per minute
  standardHeaders: 'draft-8',
  legacyHeaders: false
}));

app.get('/api', (req, res) => res.json({ ok: true }));

app.listen(3000, () => console.log('Server running on port 3000'));
```

Send 11 requests within one minute; the last one gets 429.

How it works:
- Each IP can send 10 requests per minute. Request 11 gets **429 Too Many Requests**.
- The counts are kept in this server's memory. If you run many servers, use a shared store such as Redis.

##### 26. [5–6 years] Implement an idempotent POST API

**ANS :**

Install: `npm install express@5`

```javascript
const express = require('express');
const { randomUUID } = require('node:crypto');
const app = express();
app.use(express.json());

const orders = new Map(); // Idempotency-Key -> order

app.post('/orders', (req, res) => {
  const key = req.get('Idempotency-Key');
  const product = req.body?.product;
  if (!key || typeof product !== 'string' || !product.trim()) return res.sendStatus(400);

  const old = orders.get(key);
  if (old) {
    // Same key again: return the same order, do not create a new one
    if (old.product === product) return res.status(200).json(old);
    return res.sendStatus(409); // same key, different data
  }

  const order = { id: randomUUID(), product };
  orders.set(key, order);
  res.status(201).json(order);
});

app.listen(3000, () => console.log('Server running on port 3000'));
```

Send the same key and product twice; the ID stays the same.

How it works:
- The client sends a unique `Idempotency-Key`. If it retries with the same key, it gets the same order back, so no duplicate is created.
- This demo keeps keys in memory. In a real app, store them in a database.

##### 27. [5–6 years] Prevent overselling using an atomic database update

**ANS :**

Install: `npm install express@5 pg`

```javascript
const express = require('express');
const { Pool } = require('pg');
const app = express();
app.use(express.json());

const pool = new Pool({ connectionString: process.env.DATABASE_URL });

app.post('/products/:id/buy', async (req, res) => {
  if (!/^\d+$/.test(req.params.id)) return res.sendStatus(400);

  // Check and update in ONE query
  const { rows } = await pool.query(
    'UPDATE products SET stock = stock - 1 WHERE id = $1 AND stock > 0 RETURNING stock',
    [req.params.id]
  );

  if (!rows.length) return res.status(409).json({ error: 'Unavailable' });
  res.json(rows[0]);
});

app.listen(3000, () => console.log('Server running on port 3000'));
```

Setup: `CREATE TABLE products(id INT PRIMARY KEY, stock INT NOT NULL CHECK(stock>=0)); INSERT INTO products VALUES(1,1);` Set DATABASE_URL. Send two POST /products/1/buy requests at the same time; only one succeeds.

How it works:
- The stock check (`stock > 0`) and the update happen in **one query**, so two requests can't both see stock 1 and both buy.
- If no row was updated, the stock is 0, so we return **409**.

##### 28. [3–5 years] Predict the output of a program using console.log and process.nextTick, and explain its execution sequence

*(Asked in LD Interview Question)*

**ANS :**

```javascript
console.log('1. Start');

process.nextTick(() => {
    console.log('2. Next Tick');
});

console.log('3. End');
```

Output:

```text
1. Start
3. End
2. Next Tick
```

1. Synchronous code runs first, line by line: `1. Start`, then `3. End`.
2. `process.nextTick()` puts its callback in the **nextTick queue**. That queue runs as soon as
   the current synchronous code finishes, before Promises, timers and I/O callbacks:
   `2. Next Tick`.


##### 29. [3–5 years] Read a single-line JSON string from standard input with readline and print its name property (handle invalid JSON)

*(Asked in LD Interview Question)*

**ANS :**

```javascript
const readline = require('readline');

const rl = readline.createInterface({ input: process.stdin });

rl.once('line', (line) => {
  try {
    const data = JSON.parse(line);
    if (data !== null && typeof data === 'object' && 'name' in data) {
      console.log(data.name);
    } else {
      console.log('name property not found');
    }
  } catch (err) {
    console.log('Invalid JSON');
  }
  rl.close();
});
```

Run `node app.cjs`, type the line and press Enter.

```text
Input: {"name":"Saurabh"}   Output: Saurabh
Input: {name:Saurabh}       Output: Invalid JSON
Input: {"age":30}           Output: name property not found
```

`JSON.parse` throws on invalid JSON, so it sits inside `try/catch`. `rl.once('line')` reads only
the first line, then `rl.close()` ends the input.


---

## 🟡 OFTEN ASKED — Advanced coding

##### 30. [5–6 years] Process 1,000 async tasks with at most 5 running concurrently

**ANS :**

```javascript
async function mapLimit(items, limit, fn) {
  if (!Number.isInteger(limit) || limit < 1) throw new RangeError('Invalid limit');

  const results = [];
  let next = 0; // index of the next item to process

  // Each worker keeps taking the next item until none are left
  async function worker() {
    while (next < items.length) {
      const i = next++;
      try {
        results[i] = { status: 'fulfilled', value: await fn(items[i]) };
      } catch (reason) {
        results[i] = { status: 'rejected', reason };
      }
    }
  }

  // Start only `limit` workers
  const workers = Array.from({ length: Math.min(limit, items.length) }, worker);
  await Promise.all(workers);
  return results;
}

async function main() {
  const items = Array.from({ length: 1000 }, (_, i) => i + 1);

  const results = await mapLimit(items, 5, async n => {
    await new Promise(r => setTimeout(r, 10));
    return n * 2;
  });

  console.log(results);
}

main().catch(console.error);
```

How it works:
- Start only 5 workers. Each one picks the next item, finishes it, then picks another.
- `results[i]` keeps the original order. A failed task is saved as `rejected` and does not stop the others.

##### 31. [5–6 years] Transfer money using a database transaction

**ANS :**

Install: `npm install pg`

```javascript
const { Pool } = require('pg');
const pool = new Pool({ connectionString: process.env.DATABASE_URL });

async function transfer(from, to, amount) {
  if (!Number.isSafeInteger(amount) || amount <= 0 || from === to) {
    throw new Error('Invalid transfer');
  }

  const client = await pool.connect();
  try {
    await client.query('BEGIN');

    // Lock both rows (in id order, to avoid deadlocks)
    const locked = await client.query(
      'SELECT id FROM accounts WHERE id IN ($1, $2) ORDER BY id FOR UPDATE',
      [from, to]
    );
    if (locked.rowCount !== 2) throw new Error('Account missing');

    // Take money only if the balance is enough
    const debit = await client.query(
      'UPDATE accounts SET balance = balance - $1 WHERE id = $2 AND balance >= $1',
      [amount, from]
    );
    if (!debit.rowCount) throw new Error('Insufficient balance');

    await client.query('UPDATE accounts SET balance = balance + $1 WHERE id = $2', [amount, to]);

    await client.query('COMMIT');
  } catch (err) {
    await client.query('ROLLBACK'); // undo everything
    throw err;
  } finally {
    client.release();
  }
}

transfer(1, 2, 100)
  .then(() => console.log('Transferred'))
  .catch(console.error)
  .finally(() => pool.end());
```

Setup: `CREATE TABLE accounts(id INT PRIMARY KEY,balance BIGINT NOT NULL CHECK(balance>=0)); INSERT INTO accounts VALUES(1,500),(2,0);` Set DATABASE_URL. Amounts are whole numbers in the smallest unit (for example, paise).

How it works:
- `BEGIN ... COMMIT` makes the debit and the credit happen **together or not at all**. On any error, `ROLLBACK` undoes both.
- `FOR UPDATE` locks both accounts, so another transfer can't change them at the same time.

##### 32. [5–6 years] Implement an LRU cache

**ANS :**

```javascript
class LRU {
  constructor(limit) {
    if (!Number.isInteger(limit) || limit < 1) throw new Error('Invalid limit');
    this.limit = limit;
    this.cache = new Map(); // Map keeps insertion order
  }

  get(key) {
    if (!this.cache.has(key)) return undefined;
    const value = this.cache.get(key);
    // Move the key to the end = most recently used
    this.cache.delete(key);
    this.cache.set(key, value);
    return value;
  }

  set(key, value) {
    this.cache.delete(key);
    this.cache.set(key, value);
    // Too many items: remove the first key = least recently used
    if (this.cache.size > this.limit) {
      const oldestKey = this.cache.keys().next().value;
      this.cache.delete(oldestKey);
    }
  }
}

const cache = new LRU(2);
cache.set('a', 1);
cache.set('b', 2);
cache.get('a');       // 'a' is now most recently used
cache.set('c', 3);    // removes 'b'
console.log(cache.get('b'), cache.get('a'));
```

Expected: `undefined 1`

How it works:
- A `Map` remembers the order you added keys. The **first** key is the oldest, and the **last** key is the newest.
- On every use, move the key to the end. When the cache is full, delete the first key.

##### 33. [3–5 years] Read two files concurrently using Node.js

**ANS :**

```javascript
const { readFile, writeFile } = require('node:fs/promises');

async function readBoth(a, b) {
  return Promise.all([readFile(a, 'utf8'), readFile(b, 'utf8')]);
}

async function main() {
  // Create the two sample files first
  await Promise.all([writeFile('a.txt', 'Hello'), writeFile('b.txt', 'World')]);

  console.log(await readBoth('a.txt', 'b.txt')); // [ 'Hello', 'World' ]
}

main().catch(console.error);
```

How it works:
- `Promise.all` reads both files at the same time, not one after the other.

##### 34. [3–5 years] Create and consume a custom event

*(Asked in LD Interview Question)*

**ANS :**

```javascript
const { EventEmitter } = require('node:events');

const bus = new EventEmitter();

bus.on('saved', id => console.log(id));   // listen
bus.emit('saved', 42);                    // fire → prints 42
```

How it works:
- `on` registers a listener for an event name. `emit` fires the event and passes data to the listener.

##### 35. [3–5 years] Upload a file with a size limit

**ANS :**

Install: `npm install express@5 multer`

```javascript
const express = require('express');
const multer = require('multer');
const app = express();
app.use(express.json());

const upload = multer({
  dest: 'uploads/',
  limits: { fileSize: 2 * 1024 * 1024, files: 1 } // max 2 MB, 1 file
});

app.post('/upload', upload.single('file'), (req, res) => {
  if (!req.file) return res.sendStatus(400);
  res.status(201).json({ id: req.file.filename, size: req.file.size });
});

// File too large → 413, other upload errors → 400
app.use((err, req, res, next) => {
  res.sendStatus(err.code === 'LIMIT_FILE_SIZE' ? 413 : 400);
});

app.listen(3000, () => console.log('Server running on port 3000'));
```

Test: send a multipart form with the field `file`.

How it works:
- `multer` reads the uploaded file and stops it if it is bigger than 2 MB.
- A file that is too big returns **413 Payload Too Large**.

##### 36. [5–6 years] Retry a transient failure with exponential backoff

**ANS :**

```javascript
async function retry(fn, isRetryable, attempts = 3) {
  if (!Number.isInteger(attempts) || attempts < 1) throw new RangeError('Invalid attempts');

  for (let i = 0; i < attempts; i++) {
    try {
      return await fn();
    } catch (err) {
      const lastTry = i === attempts - 1;
      if (lastTry || !isRetryable(err)) throw err;

      // Wait longer each time: up to 200ms, 400ms, 800ms... (random part = jitter)
      const delay = Math.random() * 200 * 2 ** i;
      await new Promise(r => setTimeout(r, delay));
    }
  }
}

let calls = 0;
retry(
  async () => {
    if (++calls < 3) throw new Error('Temporary failure');
    return 'Success';
  },
  err => err.message === 'Temporary failure'
).then(console.log).catch(console.error);
```

How it works:
- On failure, wait and try again. The wait **doubles** each time (exponential backoff).
- The random part (jitter) stops many clients from retrying at the same moment.
- Retry only temporary errors, and only operations that are safe to repeat.

##### 37. [5–6 years] Implement an HTTP request timeout

**ANS :**

```javascript
const http = require('node:http');

// Small test server that replies after 100 ms
const server = http.createServer((req, res) => {
  setTimeout(() => res.end(JSON.stringify({ ok: true })), 100);
});

server.listen(0, '127.0.0.1', async () => {
  try {
    const url = `http://127.0.0.1:${server.address().port}`;

    // Cancel the request if it takes more than 5 seconds
    const response = await fetch(url, { signal: AbortSignal.timeout(5000) });
    if (!response.ok) throw new Error(`HTTP ${response.status}`);

    console.log(await response.json());
  } catch (err) {
    console.error(err); // a timeout ends up here
  } finally {
    server.close();
  }
});
```

How it works:
- `AbortSignal.timeout(5000)` cancels the `fetch` after 5 seconds, and the error goes to `catch`.

##### 38. [5–6 years] Copy a large file without loading it fully into memory

**ANS :**

```javascript
const { createReadStream, createWriteStream } = require('node:fs');
const { pipeline } = require('node:stream/promises');

// Create input.csv before running.
async function main() {
  await pipeline(createReadStream('input.csv'), createWriteStream('output.csv'));
  console.log('Copy complete');
}

main().catch(console.error);
```

How it works:
- Streams read and write the file in **small chunks**, so memory use stays low even for huge files.
- `pipeline` connects the streams and closes them properly if there is an error.

##### 39. [5–6 years] Prevent concurrent cache misses from calling the same loader repeatedly

**ANS :**

```javascript
const pending = new Map(); // key -> promise that is still loading

function loadOnce(key, loader) {
  if (!pending.has(key)) {
    const promise = Promise.resolve()
      .then(loader)
      .finally(() => pending.delete(key)); // remove when done
    pending.set(key, promise);
  }
  return pending.get(key); // everyone shares the same promise
}

async function main() {
  const loader = async () => {
    console.log('Loading once');
    return { id: 1 };
  };

  console.log(await Promise.all([loadOnce('user:1', loader), loadOnce('user:1', loader)]));
}

main().catch(console.error);
```

How it works:
- The first call starts the loader and saves its promise. Calls that come in at the same time get **the same promise**, so the loader runs only once.
- When it finishes, the key is removed, so the next call loads fresh data.

---

## ⚪ RARE / ADDITIONAL — Specialized coding

##### 40. [3–5 years] Write a native HTTP server returning JSON

**ANS :**

```javascript
const http = require('node:http');

http.createServer((req, res) => {
  res.writeHead(200, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify({ ok: true }));
}).listen(3000);
```

How it works:
- The built-in `http` module needs no install. Set the status and the JSON header, then send the body with `res.end`.

##### 41. [5–6 years] Implement graceful HTTP server shutdown

**ANS :**

```javascript
const express = require('express');
const app = express();
app.use(express.json());

app.get('/', (req, res) => res.json({ ok: true }));

const server = app.listen(3000);

function shutdown() {
  // Force exit if it takes more than 10 seconds
  const timer = setTimeout(() => process.exit(1), 10000);

  // Stop new connections, let current requests finish
  server.close(err => {
    clearTimeout(timer);
    process.exitCode = err ? 1 : 0;
  });
}

process.once('SIGTERM', shutdown); // sent by Docker / Kubernetes
process.once('SIGINT', shutdown);  // Ctrl + C
```

How it works:
- `server.close()` stops taking new requests but lets the current ones finish.
- The 10-second timer makes sure the process does not hang forever.

##### 42. [5–6 years] Compress a large file using streams

**ANS :**

```javascript
const fs = require('node:fs');
const { createGzip } = require('node:zlib');
const { pipeline } = require('node:stream/promises');

async function compress(src, dest) {
  await pipeline(
    fs.createReadStream(src),   // read in chunks
    createGzip(),               // compress each chunk
    fs.createWriteStream(dest)  // write in chunks
  );
}

// Create input.csv before running.
compress('input.csv', 'output.csv.gz')
  .then(() => console.log('Done'))
  .catch(console.error);
```

How it works:
- Data goes read → gzip → write in chunks, so the whole file is never held in memory.

##### 43. [5–6 years] Measure event loop delay in milliseconds

**ANS :**

```javascript
const { monitorEventLoopDelay } = require('node:perf_hooks');

const h = monitorEventLoopDelay({ resolution: 20 });
h.enable();

// Every 5 seconds print the p99 delay in ms
const timer = setInterval(() => {
  console.log(h.percentile(99) / 1e6); // nanoseconds → milliseconds
  h.reset();
}, 5000);

// Stop after 15 seconds
setTimeout(() => {
  clearInterval(timer);
  h.disable();
}, 15000);
```

How it works:
- It measures how late the event loop runs. A high delay means something is **blocking** the loop.
- The values are in nanoseconds, so divide by `1e6` to get milliseconds.

---

## ⚪ ADDITIONAL — Machine coding / integrated assignments

##### 44. [3–5 years | integrated practice] Build complete CRUD APIs for users

**ANS :**

Install: `npm install express@5`

```javascript
const express = require('express');
const { randomUUID } = require('node:crypto');
const app = express();
app.use(express.json());

const users = new Map(); // id -> user

function validName(body) {
  return typeof body?.name === 'string' && body.name.trim() !== '';
}

// Read all
app.get('/users', (req, res) => res.json([...users.values()]));

// Read one
app.get('/users/:id', (req, res) => {
  const user = users.get(req.params.id);
  if (!user) return res.sendStatus(404);
  res.json(user);
});

// Create
app.post('/users', (req, res) => {
  if (!validName(req.body)) return res.sendStatus(400);
  const user = { id: randomUUID(), name: req.body.name.trim() };
  users.set(user.id, user);
  res.status(201).json(user);
});

// Update
app.patch('/users/:id', (req, res) => {
  const user = users.get(req.params.id);
  if (!user) return res.sendStatus(404);
  if (!validName(req.body)) return res.sendStatus(400);
  user.name = req.body.name.trim();
  res.json(user);
});

// Delete
app.delete('/users/:id', (req, res) => {
  res.sendStatus(users.delete(req.params.id) ? 204 : 404);
});

app.listen(3000, () => console.log('Server running on port 3000'));
```

Test: POST /users with `{"name":"Amit"}`, then GET, PATCH and DELETE using the returned ID.

How it works:
- One route for each action: GET (read), POST (create, 201), PATCH (update), DELETE (204).
- A missing user returns **404**. Bad input returns **400**.

##### 45. [3–5 years | integrated practice] Implement pagination, searching, filtering and sorting

**ANS :**

Install: `npm install express@5`

```javascript
const express = require('express');
const app = express();
app.use(express.json());

const users = [
  { id: 1, name: 'Amit', active: true },
  { id: 2, name: 'Neha', active: false }
];

app.get('/users', (req, res) => {
  const { page = '1', limit = '10', search = '', active, sort = 'asc' } = req.query;
  const p = Number(page);
  const l = Number(limit);

  // 1. Validate
  const badPage = !Number.isSafeInteger(p) || p < 1;
  const badLimit = !Number.isSafeInteger(l) || l < 1 || l > 100;
  const badSearch = typeof search !== 'string';
  const badSort = !['asc', 'desc'].includes(sort);
  const badActive = active !== undefined && !['true', 'false'].includes(active);
  if (badPage || badLimit || badSearch || badSort || badActive) return res.sendStatus(400);

  // 2. Search + filter
  let rows = users.filter(u =>
    u.name.toLowerCase().includes(search.toLowerCase()) &&
    (active === undefined || String(u.active) === active)
  );

  // 3. Sort
  const direction = sort === 'asc' ? 1 : -1;
  rows = rows.sort((a, b) => direction * a.name.localeCompare(b.name));

  // 4. Paginate
  const start = (p - 1) * l;
  res.json({ total: rows.length, page: p, data: rows.slice(start, start + l) });
});

app.listen(3000, () => console.log('Server running on port 3000'));
```

Test: GET /users?page=1&limit=1&active=true

How it works:
- Do the steps in this order: **validate → search/filter → sort → paginate**.
- Count `total` after filtering and before cutting the page, so the client knows how many results there are in all.

##### 46. [3–5 years | integrated practice] Implement registration, login and JWT authentication

**ANS :**

Install: `npm install express@5 bcrypt jsonwebtoken`

```javascript
const express = require('express');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const app = express();
app.use(express.json());

const users = new Map(); // email -> password hash

const secret = process.env.JWT_SECRET;
if (!secret || secret.length < 32) throw new Error('Set JWT_SECRET (at least 32 characters)');

// 1. Register
app.post('/register', async (req, res) => {
  const { email, password } = req.body ?? {};
  const validEmail = typeof email === 'string' && email.includes('@');
  const validPassword = typeof password === 'string'
    && password.length >= 8
    && Buffer.byteLength(password) <= 72;
  if (!validEmail || !validPassword) return res.sendStatus(400);

  const key = email.trim().toLowerCase();
  const hash = await bcrypt.hash(password, 12);
  if (users.has(key)) return res.sendStatus(409);
  users.set(key, hash);
  res.sendStatus(201);
});

// 2. Login
app.post('/login', async (req, res) => {
  const { email, password } = req.body ?? {};
  if (typeof email !== 'string' || typeof password !== 'string'
      || Buffer.byteLength(password) > 72) {
    return res.sendStatus(400);
  }

  const key = email.trim().toLowerCase();
  const hash = users.get(key);
  if (!hash || !(await bcrypt.compare(password, hash))) return res.sendStatus(401);

  const token = jwt.sign({ sub: key }, secret, { algorithm: 'HS256', expiresIn: '15m' });
  res.json({ token });
});

// 3. Protect routes
function auth(req, res, next) {
  try {
    const token = req.get('authorization')?.match(/^Bearer (\S+)$/i)?.[1];
    req.user = jwt.verify(token, secret, { algorithms: ['HS256'] });
  } catch {
    return res.sendStatus(401);
  }
  next();
}

app.get('/profile', auth, (req, res) => res.json({ email: req.user.sub }));

app.listen(3000, () => console.log('Server running on port 3000'));
```

Set JWT_SECRET in your environment. Register and log in with email and password, then send the returned token as `Authorization: Bearer TOKEN` to /profile. The demo uses in-memory storage.

How it works:
- **Register**: save the bcrypt hash of the password.
- **Login**: compare the password, then return a JWT.
- **auth middleware**: check the JWT on protected routes. A bad token returns **401**.

##### 47. [3–5 years | integrated practice] Implement PostgreSQL CRUD using parameterized queries

**ANS :**

Install: `npm install express@5 pg`

```javascript
const express = require('express');
const { Pool } = require('pg');
const app = express();
app.use(express.json());

const pool = new Pool({ connectionString: process.env.DATABASE_URL });

const isId = id => /^\d+$/.test(id);
const validName = body => typeof body?.name === 'string' && body.name.trim() !== '';

// Read all
app.get('/users', async (req, res) => {
  const { rows } = await pool.query('SELECT * FROM users ORDER BY id');
  res.json(rows);
});

// Read one
app.get('/users/:id', async (req, res) => {
  if (!isId(req.params.id)) return res.sendStatus(400);
  const { rows } = await pool.query('SELECT * FROM users WHERE id = $1', [req.params.id]);
  if (!rows.length) return res.sendStatus(404);
  res.json(rows[0]);
});

// Create
app.post('/users', async (req, res) => {
  if (!validName(req.body)) return res.sendStatus(400);
  const { rows } = await pool.query(
    'INSERT INTO users(name) VALUES($1) RETURNING *',
    [req.body.name.trim()]
  );
  res.status(201).json(rows[0]);
});

// Update
app.patch('/users/:id', async (req, res) => {
  if (!isId(req.params.id) || !validName(req.body)) return res.sendStatus(400);
  const { rows } = await pool.query(
    'UPDATE users SET name = $1 WHERE id = $2 RETURNING *',
    [req.body.name.trim(), req.params.id]
  );
  if (!rows.length) return res.sendStatus(404);
  res.json(rows[0]);
});

// Delete
app.delete('/users/:id', async (req, res) => {
  if (!isId(req.params.id)) return res.sendStatus(400);
  const result = await pool.query('DELETE FROM users WHERE id = $1', [req.params.id]);
  res.sendStatus(result.rowCount ? 204 : 404);
});

// Database errors → 500
app.use((err, req, res, next) => {
  console.error(err);
  res.sendStatus(500);
});

app.listen(3000, () => console.log('Server running on port 3000'));
```

Setup: set DATABASE_URL and run `CREATE TABLE users(id SERIAL PRIMARY KEY, name TEXT NOT NULL);`.

How it works:
- Every query uses `$1`, `$2` placeholders, so user input never goes into the SQL text. This stops **SQL injection**.
- `RETURNING *` gives back the saved row without a second query.
