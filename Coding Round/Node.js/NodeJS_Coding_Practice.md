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
Promise.all does not cancel remaining work on failure.

##### 2. [3–5 years] Create a GET API with route and query parameters

**ANS :**

```javascript
const express = require('express');
const app = express();
app.use(express.json());

app.get('/users/:id', (req, res) => {
  res.json({ id: req.params.id, search: req.query.search ?? '' });
});

app.listen(3000, () => console.log('Server running on port 3000'));
```

Test: `GET http://localhost:3000/users/42?search=phone`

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
  if (typeof name !== 'string' || !name.trim()) return res.status(400).json({ error: 'Name required' });
  const user = await createUser({ name: name.trim() });
  res.status(201).json(user);
});

app.listen(3000, () => console.log('Server running on port 3000'));
```

##### 4. [3–5 years] Write centralized Express error middleware

**ANS :**

```javascript
const express = require('express');
const app = express();
app.use(express.json());

app.get('/error', async (req, res) => {
  throw new Error('Example failure');
});

// Register after all routes (Express 5).
app.use((err, req, res, next) => {
  if (res.headersSent) return next(err);
  console.error(err);
  res.status(500).json({ error: 'Internal server error' });
});

app.listen(3000, () => console.log('Server running on port 3000'));
```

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
  const token = /^Bearer (\S+)$/i.exec(req.headers.authorization ?? '')?.[1];
  if (!token) return res.sendStatus(401);
  const user = await verifyToken(token); // Returns null for invalid tokens.
  if (!user) return res.sendStatus(401);
  req.user = user;
  next();
}

app.get('/profile', authenticate, (req, res) => res.json(req.user));

app.listen(3000, () => console.log('Server running on port 3000'));
```

##### 6. [3–5 years] Write a unit test using the built-in Node.js test runner

**ANS :**

```javascript
const test = require('node:test');
const assert = require('node:assert/strict');
test('adds two numbers', () => {
  assert.equal(2 + 3, 5);
});
```

##### 7. [3–5 years] Write request logging middleware

**ANS :**

Install: `npm install express@5`

```javascript
const express = require('express');

const app = express();
app.use(express.json());
app.use((req,res,next)=>{
  const start=process.hrtime.bigint();
  res.once('finish',()=>console.log(req.method,req.path,res.statusCode,Number(process.hrtime.bigint()-start)/1e6,'ms'));
  next();
});
app.get('/health',(req,res)=>res.json({ok:true}));
app.listen(3000, () => console.log('Server running on port 3000'));
```

Test: GET /health; inspect terminal.

##### 8. [3–5 years] Implement reusable request validation middleware

**ANS :**

Install: `npm install express@5`

```javascript
const express = require('express');

const app = express();
app.use(express.json());
function validateName(req,res,next){
  if(typeof req.body?.name!=='string'||!req.body.name.trim()) return res.status(400).json({error:'Name required'});
  next();
}
app.post('/users',validateName,(req,res)=>res.status(201).json({name:req.body.name.trim()}));
app.listen(3000, () => console.log('Server running on port 3000'));
```

Test: POST /users with `{}` returns 400.

##### 9. [3–5 years] Create a PATCH API to update a user

**ANS :**



Test: PATCH /users/1 with {"name":"Neha"} → 200, updated user.

```javascript
const express = require('express');

const app = express();
app.use(express.json());
const user = { id: 1, name: 'Amit' };
app.patch('/users/:id', (req,res) => {
  if (req.params.id !== '1') return res.sendStatus(404);
  if (typeof req.body?.name !== 'string' || !req.body.name.trim()) return res.sendStatus(400);
  user.name = req.body.name.trim(); res.json(user);
});
app.listen(3000, () => console.log('Server running on port 3000'));
```


##### 10. [3–5 years] Create a DELETE API

**ANS :**



Test: DELETE /users/1 → 204; repeat → 404.

```javascript
const express = require('express');

const app = express();
app.use(express.json());
const users = new Map([['1', {name:'Amit'}]]);
app.delete('/users/:id', (req,res) => res.sendStatus(users.delete(req.params.id) ? 204 : 404));
app.listen(3000, () => console.log('Server running on port 3000'));
```


##### 11. [3–5 years] Paginate an array of users

**ANS :**



Test: GET /users?page=2&limit=1 → Neha

```javascript
const express = require('express');

const app = express();
app.use(express.json());
const users = [{name:'Amit',active:true},{name:'Neha',active:false}];
app.get('/users',(req,res) => {
  const page = Number(req.query.page ?? 1), limit = Number(req.query.limit ?? 2);
  if (!Number.isSafeInteger(page) || page < 1 || !Number.isSafeInteger(limit) || limit < 1 || limit > 100) return res.sendStatus(400);
  res.json({total: users.length, data: users.slice((page-1)*limit,page*limit)});
});
app.listen(3000, () => console.log('Server running on port 3000'));
```


##### 12. [3–5 years] Search users by name

**ANS :**



Test: GET /users?search=neh → Neha

```javascript
const express = require('express');

const app = express();
app.use(express.json());
const users = [{name:'Amit',active:true},{name:'Neha',active:false}];
app.get('/users',(req,res) => {
  const search = req.query.search ?? '';
  if (typeof search !== 'string') return res.sendStatus(400);
  res.json(users.filter(u => u.name.toLowerCase().includes(search.toLowerCase())));
});
app.listen(3000, () => console.log('Server running on port 3000'));
```


##### 13. [3–5 years] Filter active users

**ANS :**



Test: GET /users → Amit

```javascript
const express = require('express');

const app = express();
app.use(express.json());
const users = [{name:'Amit',active:true},{name:'Neha',active:false}];
app.get('/users',(req,res) => {
  res.json(users.filter(u => u.active));
});
app.listen(3000, () => console.log('Server running on port 3000'));
```


##### 14. [3–5 years] Sort users by name

**ANS :**



Test: GET /users?sort=desc → Neha, Amit

```javascript
const express = require('express');

const app = express();
app.use(express.json());
const users = [{name:'Amit',active:true},{name:'Neha',active:false}];
app.get('/users',(req,res) => {
  const sort = req.query.sort ?? 'asc';
  if (!['asc','desc'].includes(sort)) return res.sendStatus(400);
  res.json([...users].sort((a,b) => (sort === 'asc' ? 1 : -1)*a.name.localeCompare(b.name)));
});
app.listen(3000, () => console.log('Server running on port 3000'));
```


##### 15. [3–5 years] Hash a password using bcrypt

**ANS :**

Install: `npm install bcrypt`. Output: a salted bcrypt hash (varies each run).

```javascript
const bcrypt = require('bcrypt');
async function main() { console.log(await bcrypt.hash('DemoPass123',12)); }
main().catch(console.error);
```


##### 16. [3–5 years] Verify a password using bcrypt

**ANS :**

Install: `npm install bcrypt`.

```javascript
const bcrypt = require('bcrypt');
async function main() {
  const hash = await bcrypt.hash('DemoPass123',12);
  console.log(await bcrypt.compare('DemoPass123',hash)); // true
  console.log(await bcrypt.compare('wrong',hash)); // false
}
main().catch(console.error);
```


##### 17. [3–5 years] Generate a JWT

**ANS :**

Install: `npm install jsonwebtoken`. Set JWT_SECRET to a strong random secret of at least 32 characters. Output: signed token.

```javascript
const jwt = require('jsonwebtoken');
const secret = process.env.JWT_SECRET;
if (!secret || secret.length < 32) throw new Error('Set JWT_SECRET');
console.log(jwt.sign({sub:'1'},secret,{algorithm:'HS256',expiresIn:'15m'}));
```


##### 18. [3–5 years] Verify a JWT

**ANS :**

Install: `npm install jsonwebtoken`. Random key is for this standalone demonstration.

```javascript
const jwt = require('jsonwebtoken');
const {randomBytes} = require('node:crypto');
const secret = randomBytes(32);
const token = jwt.sign({sub:'1'},secret,{algorithm:'HS256',expiresIn:'15m'});
console.log(jwt.verify(token,secret,{algorithms:['HS256']}).sub); // 1
```


##### 19. [3–5 years] Create a registration API

**ANS :**

Install: `npm install express@5 bcrypt`. Test: POST /register with email and password → 201; duplicate → 409. Demo in-memory storage.

```javascript
const express = require('express');
const bcrypt=require('bcrypt');
const app = express();
app.use(express.json());
const users=new Map();
app.post('/register',async(req,res)=>{
  const {email,password}=req.body??{};
  if(typeof email!=='string'||!email.includes('@')||typeof password!=='string'||password.length<8||Buffer.byteLength(password)>72) return res.sendStatus(400);
  const key=email.trim().toLowerCase();
  const hash=await bcrypt.hash(password,12);
  if(users.has(key)) return res.sendStatus(409);
  users.set(key,hash); res.sendStatus(201);
});
app.listen(3000);
```


##### 20. [3–5 years] Create a login API

**ANS :**

Install: `npm install express@5 bcrypt jsonwebtoken`. Set JWT_SECRET (32+ random characters). Test: POST /login with demo@example.com and DemoPass123 → token. Demo in-memory storage.

```javascript
const express = require('express');
const bcrypt=require('bcrypt');
const jwt=require('jsonwebtoken');
const app = express();
app.use(express.json());
const users=new Map();
const secret=process.env.JWT_SECRET;
if(!secret||secret.length<32) throw new Error('Set JWT_SECRET (at least 32 characters)');
app.post('/login',async(req,res)=>{
  const {email,password}=req.body??{};
  if(typeof email!=='string'||typeof password!=='string'||Buffer.byteLength(password)>72) return res.sendStatus(400);
  const key=email.trim().toLowerCase(), hash=users.get(key);
  if(!hash||!await bcrypt.compare(password,hash)) return res.sendStatus(401);
  res.json({token:jwt.sign({sub:key},secret,{algorithm:'HS256',expiresIn:'15m'})});
});

async function start(){ users.set('demo@example.com',await bcrypt.hash('DemoPass123',12)); app.listen(3000); }
start().catch(console.error);
```


##### 21. [3–5 years] Write JWT authentication middleware

**ANS :**

Install: `npm install express@5 jsonwebtoken`. Set JWT_SECRET (32+ random characters). Printed token is for local practice only.

Test: GET /profile with Authorization: Bearer <printed token> → 200; without → 401.

```javascript
const express = require('express');
const jwt = require('jsonwebtoken');
const app = express();
app.use(express.json());
const secret = process.env.JWT_SECRET;
if (!secret || secret.length < 32) throw new Error('Set JWT_SECRET');
function auth(req,res,next) {
  try { req.user = jwt.verify(req.get('authorization')?.match(/^Bearer (\S+)$/i)?.[1],secret,{algorithms:['HS256']}); }
  catch { return res.sendStatus(401); }
  next();
}
console.log('Demo token:',jwt.sign({sub:'1'},secret,{expiresIn:'15m'}));
app.get('/profile',auth,(req,res)=>res.json({id:req.user.sub}));
app.listen(3000, () => console.log('Server running on port 3000'));
```


##### 22. [3–5 years] Write role-based authorization middleware

**ANS :**



Test: GET /admin → 200; change demo role to user → 403. Not real authentication.

```javascript
const express = require('express');

const app = express();
app.use(express.json());
function allow(role) { return (req,res,next) => req.user?.role === role ? next() : res.sendStatus(403); }
// Simulate a trusted authentication middleware for this exercise.
app.use((req,res,next)=>{ req.user={role:'admin'}; next(); });
app.get('/admin',allow('admin'),(req,res)=>res.json({ok:true}));
app.listen(3000, () => console.log('Server running on port 3000'));
```


##### 23. [3–5 years] Fetch a user using a parameterized PostgreSQL query

**ANS :**

Install: `npm install express@5 pg`. Set DATABASE_URL. SQL: `CREATE TABLE users(id SERIAL PRIMARY KEY,name TEXT NOT NULL); INSERT INTO users(name) VALUES('Amit');`

Test: GET /users/1 → seeded user.

```javascript
const express = require('express');
const {Pool} = require('pg');
const app = express();
app.use(express.json());
const pool = new Pool({connectionString:process.env.DATABASE_URL});
app.get('/users/:id',async(req,res)=>{
  if (!/^\d+$/.test(req.params.id)) return res.sendStatus(400);
  const {rows} = await pool.query('SELECT id,name FROM users WHERE id=$1',[req.params.id]);
  return rows.length ? res.json(rows[0]) : res.sendStatus(404);
});
app.listen(3000, () => console.log('Server running on port 3000'));
```


##### 24. [3–5 years] Write an integration test for an Express API

**ANS :**

Install: `npm install express@5 supertest`

```javascript
const express=require('express');
const request=require('supertest');
const {test}=require('node:test');
const app=express();app.use(express.json());
app.post('/users',(req,res)=>typeof req.body?.name==='string'?res.status(201).json({name:req.body.name}):res.sendStatus(400));
test('creates user',async()=>{await request(app).post('/users').send({name:'Amit'}).expect(201,{name:'Amit'});});
test('rejects missing name',async()=>{await request(app).post('/users').send({}).expect(400);});
```

Run `node --test app.cjs`.

##### 25. [5–6 years] Implement API rate limiting

**ANS :**

Install: `npm install express@5 express-rate-limit`

```javascript
const express = require('express');
const {rateLimit}=require('express-rate-limit');
const app = express();
app.use(express.json());
app.use(rateLimit({windowMs:60000,limit:10,standardHeaders:'draft-8',legacyHeaders:false}));
app.get('/api',(req,res)=>res.json({ok:true}));
app.listen(3000, () => console.log('Server running on port 3000'));
```

Send 11 requests within one minute; expect 429 on the last. Default store is single-process.

##### 26. [5–6 years] Implement an idempotent POST API

**ANS :**

Install: `npm install express@5`

```javascript
const express = require('express');
const {randomUUID}=require('node:crypto');
const app = express();
app.use(express.json());
const orders=new Map();
app.post('/orders',(req,res)=>{
  const key=req.get('Idempotency-Key'), product=req.body?.product;
  if(!key||typeof product!=='string'||!product.trim()) return res.sendStatus(400);
  const old=orders.get(key);
  if(old) return old.product===product?res.status(200).json(old):res.sendStatus(409);
  const order={id:randomUUID(),product};orders.set(key,order);res.status(201).json(order);
});
app.listen(3000, () => console.log('Server running on port 3000'));
```

Send the same key and product twice; the ID stays the same. Single-process demo; production requires a durable unique key scoped to the authenticated user.

##### 27. [5–6 years] Prevent overselling using an atomic database update

**ANS :**

Install: `npm install express@5 pg`

```javascript
const express = require('express');
const {Pool}=require('pg');
const app = express();
app.use(express.json());
const pool=new Pool({connectionString:process.env.DATABASE_URL});
app.post('/products/:id/buy',async(req,res)=>{
  if(!/^\d+$/.test(req.params.id)) return res.sendStatus(400);
  const {rows}=await pool.query('UPDATE products SET stock=stock-1 WHERE id=$1 AND stock>0 RETURNING stock',[req.params.id]);
  return rows.length?res.json(rows[0]):res.status(409).json({error:'Unavailable'});
});
app.listen(3000, () => console.log('Server running on port 3000'));
```

Setup: `CREATE TABLE products(id INT PRIMARY KEY, stock INT NOT NULL CHECK(stock>=0)); INSERT INTO products VALUES(1,1);` Set DATABASE_URL. Send two simultaneous POST /products/1/buy requests; only one succeeds.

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
  if (!Number.isInteger(limit) || limit < 1) throw new RangeError("Invalid limit");
  const out = []; let next = 0;
  async function worker() {
    while (next < items.length) {
      const i = next++;
      try { out[i] = {status:"fulfilled", value:await fn(items[i])}; }
      catch (reason) { out[i] = {status:"rejected", reason}; }
    }
  }
  await Promise.all(Array.from({length:Math.min(limit,items.length)}, worker));
  return out;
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
Preserves order and collects individual failures.

##### 31. [5–6 years] Transfer money using a database transaction

**ANS :**

Install: `npm install pg`

```javascript
const {Pool}=require('pg');
const pool=new Pool({connectionString:process.env.DATABASE_URL});
async function transfer(from,to,amount){
  if(!Number.isSafeInteger(amount)||amount<=0||from===to) throw new Error('Invalid transfer');
  const client=await pool.connect();
  try{
    await client.query('BEGIN');
    const locked=await client.query('SELECT id FROM accounts WHERE id IN ($1,$2) ORDER BY id FOR UPDATE',[from,to]);
    if(locked.rowCount!==2) throw new Error('Account missing');
    const debit=await client.query('UPDATE accounts SET balance=balance-$1 WHERE id=$2 AND balance >= $1',[amount,from]);
    if(!debit.rowCount) throw new Error('Insufficient balance');
    await client.query('UPDATE accounts SET balance=balance+$1 WHERE id=$2',[amount,to]);
    await client.query('COMMIT');
  }catch(err){await client.query('ROLLBACK');throw err;}finally{client.release();}
}
transfer(1,2,100).then(()=>console.log('Transferred')).catch(console.error).finally(()=>pool.end());
```

Setup: `CREATE TABLE accounts(id INT PRIMARY KEY,balance BIGINT NOT NULL CHECK(balance>=0)); INSERT INTO accounts VALUES(1,500),(2,0);` Set DATABASE_URL. Amounts are integer minor currency units.

##### 32. [5–6 years] Implement an LRU cache

**ANS :**

```javascript
class LRU {
  constructor(limit){if(!Number.isInteger(limit)||limit<1) throw new Error('Invalid limit');this.limit=limit;this.cache=new Map();}
  get(key){if(!this.cache.has(key)) return undefined;const value=this.cache.get(key);this.cache.delete(key);this.cache.set(key,value);return value;}
  set(key,value){this.cache.delete(key);this.cache.set(key,value);if(this.cache.size>this.limit)this.cache.delete(this.cache.keys().next().value);}
}
const cache=new LRU(2);cache.set('a',1);cache.set('b',2);cache.get('a');cache.set('c',3);console.log(cache.get('b'),cache.get('a'));
```

Expected: undefined 1.

##### 33. [3–5 years] Read two files concurrently using Node.js

**ANS :**

```javascript
const { readFile } = require('node:fs/promises');
async function readBoth(a, b) {
  return Promise.all([readFile(a, 'utf8'), readFile(b, 'utf8')]);
}
async function main() {
  const { writeFile } = require('node:fs/promises');
  await Promise.all([writeFile('a.txt', 'Hello'), writeFile('b.txt', 'World')]);
  console.log(await readBoth('a.txt', 'b.txt'));
}
main().catch(console.error);
```

##### 34. [3–5 years] Create and consume a custom event

*(Asked in LD Interview Question)*

**ANS :**

```javascript
const { EventEmitter } = require('node:events');
const bus = new EventEmitter();
bus.on('saved', id => console.log(id));
bus.emit('saved', 42);
```

##### 35. [3–5 years] Upload a file with a size limit

**ANS :**

Install: `npm install express@5 multer`

```javascript
const express = require('express');
const multer=require('multer');
const app = express();
app.use(express.json());
const upload=multer({dest:'uploads/',limits:{fileSize:2*1024*1024,files:1}});
app.post('/upload',upload.single('file'),(req,res)=>{
  if(!req.file) return res.sendStatus(400);
  res.status(201).json({id:req.file.filename,size:req.file.size});
});
app.use((err,req,res,next)=>res.sendStatus(err.code==='LIMIT_FILE_SIZE'?413:400));
app.listen(3000, () => console.log('Server running on port 3000'));
```

Test: send multipart form field file. Files are stored locally; production needs content inspection and access controls.

##### 36. [5–6 years] Retry a transient failure with exponential backoff

**ANS :**

```javascript
async function retry(fn, isRetryable, attempts=3) {
  if (!Number.isInteger(attempts) || attempts < 1) throw new RangeError("Invalid attempts");
  for (let i=0; i<attempts; i++) {
    try { return await fn(); }
    catch (err) {
      if (i===attempts-1 || !isRetryable(err)) throw err;
      await new Promise(r => setTimeout(r, Math.random()*200*2**i));
    }
  }
}

let calls = 0;
retry(async () => {
  if (++calls < 3) throw new Error('Temporary failure');
  return 'Success';
}, err => err.message === 'Temporary failure').then(console.log).catch(console.error);
```
Retry only safe or idempotent operations; honor Retry-After when applicable.

##### 37. [5–6 years] Implement an HTTP request timeout

**ANS :**

```javascript
const http = require('node:http');
const server = http.createServer((req, res) => {
  setTimeout(() => res.end(JSON.stringify({ ok: true })), 100);
});
server.listen(0, '127.0.0.1', async () => {
  try {
    const url = `http://127.0.0.1:${server.address().port}`;
    const response = await fetch(url, {signal: AbortSignal.timeout(5000)});
    if (!response.ok) throw new Error(`HTTP ${response.status}`);
    const data = await response.json();
    console.log(data);
  } catch (err) { console.error(err); }
  finally { server.close(); }
});
```
Cancellation must be supported by the underlying operation.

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

##### 39. [5–6 years] Prevent concurrent cache misses from calling the same loader repeatedly

**ANS :**

```javascript
const pending = new Map();
function loadOnce(key, loader) {
  if (!pending.has(key)) {
    pending.set(key, Promise.resolve().then(loader).finally(() => pending.delete(key)));
  }
  return pending.get(key);
}

async function main() {
  const loader = async () => { console.log('Loading once'); return { id: 1 }; };
  console.log(await Promise.all([loadOnce('user:1', loader), loadOnce('user:1', loader)]));
}
main().catch(console.error);
```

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

##### 41. [5–6 years] Implement graceful HTTP server shutdown

**ANS :**

```javascript
const express = require('express');
const app = express();
app.use(express.json());

app.get('/', (req, res) => res.json({ ok: true }));
const server = app.listen(3000);

function shutdown() {
  const timer = setTimeout(() => process.exit(1), 10000);
  server.close(err => {
    clearTimeout(timer);
    process.exitCode = err ? 1 : 0;
  });
}
process.once('SIGTERM', shutdown);
process.once('SIGINT', shutdown);
```

##### 42. [5–6 years] Compress a large file using streams

**ANS :**

```javascript
const fs = require('node:fs');
const { createGzip } = require('node:zlib');
const { pipeline } = require('node:stream/promises');
async function compress(src, dest) {
  await pipeline(fs.createReadStream(src), createGzip(), fs.createWriteStream(dest));
}
// Create input.csv before running.
compress('input.csv', 'output.csv.gz').then(() => console.log('Done')).catch(console.error);
```

##### 43. [5–6 years] Measure event loop delay in milliseconds

**ANS :**

```javascript
const { monitorEventLoopDelay } = require('node:perf_hooks');
const h = monitorEventLoopDelay({ resolution: 20 });
h.enable();
const timer = setInterval(() => { console.log(h.percentile(99) / 1e6); h.reset(); }, 5000);
setTimeout(() => { clearInterval(timer); h.disable(); }, 15000);
```

---

## ⚪ ADDITIONAL — Machine coding / integrated assignments

##### 44. [3–5 years | integrated practice] Build complete CRUD APIs for users

**ANS :**

Install: `npm install express@5`

```javascript
const express = require('express');

const app = express();
app.use(express.json());
const { randomUUID } = require('node:crypto');
const users = new Map();
app.get('/users', (req,res) => res.json([...users.values()]));
app.get('/users/:id', (req,res) => {
  const user = users.get(req.params.id);
  return user ? res.json(user) : res.sendStatus(404);
});
app.post('/users', (req,res) => {
  if (typeof req.body?.name !== 'string' || !req.body.name.trim()) return res.sendStatus(400);
  const user = { id: randomUUID(), name: req.body.name.trim() };
  users.set(user.id,user); res.status(201).json(user);
});
app.patch('/users/:id', (req,res) => {
  const user = users.get(req.params.id);
  if (!user) return res.sendStatus(404);
  if (typeof req.body?.name !== 'string' || !req.body.name.trim()) return res.sendStatus(400);
  user.name = req.body.name.trim(); res.json(user);
});
app.delete('/users/:id', (req,res) => res.sendStatus(users.delete(req.params.id) ? 204 : 404));
app.listen(3000, () => console.log('Server running on port 3000'));
```

Test: POST /users with `{"name":"Amit"}`, then GET, PATCH and DELETE using the returned ID.

##### 45. [3–5 years | integrated practice] Implement pagination, searching, filtering and sorting

**ANS :**

Install: `npm install express@5`

```javascript
const express = require('express');

const app = express();
app.use(express.json());
const users = [{id:1,name:'Amit',active:true},{id:2,name:'Neha',active:false}];
app.get('/users', (req,res) => {
  const { page='1', limit='10', search='', active, sort='asc' } = req.query;
  const p=Number(page), l=Number(limit);
  if (!Number.isSafeInteger(p)||p<1||!Number.isSafeInteger(l)||l<1||l>100||typeof search!=='string'||!['asc','desc'].includes(sort)|| (active!==undefined&&!['true','false'].includes(active))) return res.sendStatus(400);
  const rows=users.filter(u=>u.name.toLowerCase().includes(search.toLowerCase())&&(active===undefined||String(u.active)===active)).sort((a,b)=>(sort==='asc'?1:-1)*a.name.localeCompare(b.name));
  res.json({total:rows.length,page:p,data:rows.slice((p-1)*l,p*l)});
});
app.listen(3000, () => console.log('Server running on port 3000'));
```

Test: GET /users?page=1&limit=1&active=true

##### 46. [3–5 years | integrated practice] Implement registration, login and JWT authentication

**ANS :**

Install: `npm install express@5 bcrypt jsonwebtoken`

```javascript
const express = require('express');
const bcrypt=require('bcrypt');
const jwt=require('jsonwebtoken');
const app = express();
app.use(express.json());
const users=new Map();
const secret=process.env.JWT_SECRET;
if(!secret||secret.length<32) throw new Error('Set JWT_SECRET (at least 32 characters)');
app.post('/register',async(req,res)=>{
  const {email,password}=req.body??{};
  if(typeof email!=='string'||!email.includes('@')||typeof password!=='string'||password.length<8||Buffer.byteLength(password)>72) return res.sendStatus(400);
  const key=email.trim().toLowerCase();
  const hash=await bcrypt.hash(password,12);
  if(users.has(key)) return res.sendStatus(409);
  users.set(key,hash); res.sendStatus(201);
});
app.post('/login',async(req,res)=>{
  const {email,password}=req.body??{};
  if(typeof email!=='string'||typeof password!=='string'||Buffer.byteLength(password)>72) return res.sendStatus(400);
  const key=email.trim().toLowerCase(), hash=users.get(key);
  if(!hash||!await bcrypt.compare(password,hash)) return res.sendStatus(401);
  res.json({token:jwt.sign({sub:key},secret,{algorithm:'HS256',expiresIn:'15m'})});
});
function auth(req,res,next){
  try { const token=req.get('authorization')?.match(/^Bearer (\S+)$/i)?.[1]; req.user=jwt.verify(token,secret,{algorithms:['HS256']}); }
  catch { return res.sendStatus(401); } next();
}
app.get('/profile',auth,(req,res)=>res.json({email:req.user.sub}));
app.listen(3000, () => console.log('Server running on port 3000'));
```

Set JWT_SECRET in your environment. Register and login with email/password; send returned token as Authorization: Bearer TOKEN to /profile. Demo uses in-memory storage.

##### 47. [3–5 years | integrated practice] Implement PostgreSQL CRUD using parameterized queries

**ANS :**

Install: `npm install express@5 pg`

```javascript
const express = require('express');
const {Pool}=require('pg');
const app = express();
app.use(express.json());
const pool=new Pool({connectionString:process.env.DATABASE_URL});
app.get('/users',async(req,res)=>res.json((await pool.query('SELECT * FROM users ORDER BY id')).rows));
app.get('/users/:id',async(req,res)=>{
  if(!/^\d+$/.test(req.params.id)) return res.sendStatus(400);
  const {rows}=await pool.query('SELECT * FROM users WHERE id=$1',[req.params.id]);
  return rows.length?res.json(rows[0]):res.sendStatus(404);
});
app.post('/users',async(req,res)=>{
  if(typeof req.body?.name!=='string'||!req.body.name.trim()) return res.sendStatus(400);
  const {rows}=await pool.query('INSERT INTO users(name) VALUES($1) RETURNING *',[req.body.name.trim()]); res.status(201).json(rows[0]);
});
app.patch('/users/:id',async(req,res)=>{
  if(!/^\d+$/.test(req.params.id)||typeof req.body?.name!=='string'||!req.body.name.trim()) return res.sendStatus(400);
  const {rows}=await pool.query('UPDATE users SET name=$1 WHERE id=$2 RETURNING *',[req.body.name.trim(),req.params.id]); return rows.length?res.json(rows[0]):res.sendStatus(404);
});
app.delete('/users/:id',async(req,res)=>{
  if(!/^\d+$/.test(req.params.id)) return res.sendStatus(400);
  const result=await pool.query('DELETE FROM users WHERE id=$1',[req.params.id]); res.sendStatus(result.rowCount?204:404);
});
app.use((err,req,res,next)=>{console.error(err);res.sendStatus(500);});
app.listen(3000, () => console.log('Server running on port 3000'));
```

Setup: set DATABASE_URL and execute `CREATE TABLE users(id SERIAL PRIMARY KEY, name TEXT NOT NULL);`.
