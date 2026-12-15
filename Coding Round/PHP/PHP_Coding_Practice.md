# PHP Coding Interview Practice — 3–5 and 5–6 years

| Level | Meaning | Time to give |
|---|---|---|
| 🔴 Must know | Live coding (5–15 min) | ~60% |
| 🟡 Often asked | Advanced coding (15–30 min) | ~30% |
| ⚪ Rare / additional | Specialized or machine coding (45–90 min for assignments) | ~10% |

Where applicable, practise Way 1 (without built-in solution functions) and Way 2 (with built-in functions). Basic helpers such as strlen() and output functions are allowed unless explicitly prohibited. For security and database operations, use standard APIs only. Prefer short, efficient solutions; retain validation and error handling where needed. Finish Must know first. Priorities are study recommendations, not measured interview frequencies.

Use PHP 8.2+. Save each example as practice.php and run `php practice.php`. Each example is independent. String exercises assume ASCII unless stated otherwise.

---

# 🔴 MUST KNOW — 3–5 years

**Q. Reverse a string.**

**ANS :**

**Way 1: Without built-in solution functions**

```php
<?php
$s = 'hello';
$result = '';
for ($i = strlen($s) - 1; $i >= 0; $i--) $result .= $s[$i];
echo $result;
```

**Way 2: Using built-in functions**

```php
<?php
echo strrev('hello');
```

Output: `olleh` (ASCII input).

**Q. Check whether a string is a palindrome.**

**ANS :**

**Way 1: Without built-in solution functions**

```php
<?php
$s = 'madam';
$ok = true;
for ($i = 0, $j = strlen($s)-1; $i < $j; $i++, $j--) {
    if ($s[$i] !== $s[$j]) { $ok = false; break; }
}
echo $ok ? 'Yes' : 'No';
```

**Way 2: Using built-in functions**

```php
<?php
$s = 'madam';
echo $s === strrev($s) ? 'Yes' : 'No';
```

Output: `Yes`.

**Q. Count character frequencies.**

**ANS :**

**Way 1: Without built-in solution functions**

```php
<?php
$s = 'banana';
$counts = [];
for ($i = 0, $n = strlen($s); $i < $n; $i++) {
    $c = $s[$i];
    $counts[$c] = ($counts[$c] ?? 0) + 1;
}
print_r($counts);
```

**Way 2: Using built-in functions**

```php
<?php
$s = 'banana';
print_r(array_count_values(str_split($s)));
```

Output: b=1, a=3, n=2.

**Q. Find the first non-repeating character.**

**ANS :**

**Way 1: Without built-in solution functions**

```php
<?php
$s = 'swiss';
$counts = [];
for ($i = 0, $n = strlen($s); $i < $n; $i++) {
    $c = $s[$i];
    $counts[$c] = ($counts[$c] ?? 0) + 1;
}
foreach ($counts as $c => $count) {
    if ($count === 1) { echo $c; break; }
}
```

**Way 2: Using built-in functions**

```php
<?php
$counts = array_count_values(str_split('swiss'));
foreach ($counts as $char => $count) {
    if ($count === 1) { echo $char; break; }
}
```

Output: `w`.

**Q. Remove duplicates from an array.**

**ANS :**

**Way 1: Without built-in solution functions**

```php
<?php
$a = [1,2,2,3,1];
$seen = []; $result = [];
foreach ($a as $v) {
    if (!isset($seen[$v])) { $result[] = $v; $seen[$v] = true; }
}
print_r($result);
```

**Way 2: Using built-in functions**

```php
<?php
$a = [1,2,2,3,1];
print_r(array_values(array_unique($a)));
```

Output: [1,2,3]. Both examples assume integer input.

**Q. Find the second largest distinct number.**

**ANS :**

**Way 1: Without built-in solution functions**

```php
<?php
$a = [5,9,9,7];
$first = $second = null;
foreach ($a as $v) {
    if ($first === null || $v > $first) { $second = $first; $first = $v; }
    elseif ($v < $first && ($second === null || $v > $second)) $second = $v;
}
echo $second ?? 'Not found';
```

**Way 2: Using built-in functions**

```php
<?php
$a = array_unique([5, 9, 9, 7]);
rsort($a, SORT_NUMERIC);
echo $a[1] ?? 'Not found';
```

Output: 7.

**Q. Find two numbers that sum to a target.**

**ANS :**

```php
<?php
function twoSum(array $a, int $target): ?array {
    $seen = [];
    foreach ($a as $i => $v) {
        if (isset($seen[$target-$v])) return [$seen[$target-$v], $i];
        $seen[$v] = $i;
    }
    return null;
}
print_r(twoSum([2,7,11,15],9));
```

Output: indices [0,1].

**Q. Group employees by department.**

**ANS :**

```php
<?php
$employees = [['name'=>'A','dept'=>'IT'], ['name'=>'B','dept'=>'HR'], ['name'=>'C','dept'=>'IT']];
$groups = [];
foreach ($employees as $e) $groups[$e['dept']][] = $e['name'];
print_r($groups);
```

Output: IT => [A,C], HR => [B].

**Q. Sort employees by salary descending.**

**ANS :**

**Way 1: Without built-in solution functions**

```php
<?php
$a = [['name'=>'A','salary'=>30],['name'=>'B','salary'=>50]];
for ($i = 1, $n = count($a); $i < $n; $i++) {
    $item = $a[$i]; $j = $i - 1;
    while ($j >= 0 && $a[$j]['salary'] < $item['salary']) {
        $a[$j+1] = $a[$j]; $j--;
    }
    $a[$j+1] = $item;
}
print_r($a);
```

**Way 2: Using built-in functions**

```php
<?php
$a = [['name'=>'A','salary'=>30],['name'=>'B','salary'=>50]];
usort($a, fn($x,$y) => $y['salary'] <=> $x['salary']);
print_r($a);
```

Output: B before A. Prefer usort() for general use; manual insertion sort is for interview practice.

**Q. Find missing number from 1 to N.**

**ANS :**

**Way 1: Without built-in solution functions**

```php
<?php
$a = [1,2,4,5]; $n = 5;
$sum = 0;
foreach ($a as $v) $sum += $v;
echo ($n * ($n+1) / 2) - $sum;
```

**Way 2: Using built-in functions**

```php
<?php
$a = [1,2,4,5]; $n = 5;
echo intdiv($n*($n+1),2) - array_sum($a);
```

Output: 3. Assumes exactly one missing number and no duplicates.

**Q. Check if two strings are anagrams.**

**ANS :**

**Way 1: Without built-in solution functions**

```php
<?php
$a = 'listen'; $b = 'silent';
$counts = [];
for ($i = 0; $i < strlen($a); $i++) $counts[$a[$i]] = ($counts[$a[$i]] ?? 0) + 1;
for ($i = 0; $i < strlen($b); $i++) $counts[$b[$i]] = ($counts[$b[$i]] ?? 0) - 1;
$ok = true;
foreach ($counts as $count) if ($count !== 0) { $ok = false; break; }
var_export($ok);
```

**Way 2: Using built-in functions**

```php
<?php
$a = count_chars(strtolower('listen'), 1);
$b = count_chars(strtolower('silent'), 1);
var_export($a === $b);
```

Output: true (ASCII). Way 1 assumes lowercase input; Way 2 normalizes case.

**Q. Flatten a nested array.**

**ANS :**

**Way 1: Without built-in solution functions**

```php
<?php
function flatten(array $a): array {
    $out = [];
    foreach ($a as $v) {
        if (is_array($v)) { foreach (flatten($v) as $item) $out[] = $item; }
        else $out[] = $v;
    }
    return $out;
}
print_r(flatten([1,[2,[3]],4]));
```

**Way 2: Using built-in functions**

```php
<?php
$out = [];
array_walk_recursive([1, [2, [3]], 4], function ($value) use (&$out) {
    $out[] = $value;
});
print_r($out);
```

Output: [1,2,3,4].

**Q. Hash and verify a password.**

**ANS :**

```php
<?php
$hash = password_hash('ExamplePassword123!', PASSWORD_DEFAULT);
var_export(password_verify('ExamplePassword123!', $hash));
```

Output: true.

**Q. Implement an interface and inject its implementation.**

**ANS :**

```php
<?php
interface Notifier { public function send(string $message): void; }
class EmailNotifier implements Notifier { public function send(string $message): void { echo $message; } }
class Service {
    public function __construct(private Notifier $notifier) {}
    public function run(): void { $this->notifier->send('Done'); }
}
(new Service(new EmailNotifier()))->run();
```

Output: Done. The notifier is a demo, not actual email delivery.

**Q. Handle invalid JSON using exceptions.**

**ANS :**

```php
<?php
try { $data = json_decode('{bad}', true, 512, JSON_THROW_ON_ERROR); print_r($data); }
catch (JsonException $e) { echo 'Invalid JSON'; }
```

Output: Invalid JSON.

**Q. Create a counter using a closure, and an arrow function that captures a variable.**

**ANS :**

```php
<?php
function makeCounter(): Closure {
    $count = 0;
    return function () use (&$count): int { return ++$count; };
}
$counter = makeCounter();
echo $counter(), $counter(), $counter(), PHP_EOL;

$rate = 0.1;
$withTax = fn(float $price): float => $price + $price * $rate;
echo $withTax(100);
```

Output: 123, then 110. `use (&$count)` captures by reference; an arrow function (`fn`) captures outer variables by value automatically.

**Q. Share a method between two unrelated classes using a trait.**

**ANS :**

```php
<?php
trait Loggable {
    public function log(string $message): void { echo static::class . ": $message" . PHP_EOL; }
}
class User { use Loggable; }
class Order { use Loggable; }
(new User())->log('created');
(new Order())->log('paid');
```

Output: User: created, then Order: paid. A trait is code copied into each class that uses it.

**Q. Use magic methods: __set, __get, __isset, __call and __toString.**

**ANS :**

```php
<?php
class Product {
    private array $data = [];
    public function __construct(private string $name) {}
    public function __set(string $key, mixed $value): void { $this->data[$key] = $value; }
    public function __get(string $key): mixed { return $this->data[$key] ?? null; }
    public function __isset(string $key): bool { return isset($this->data[$key]); }
    public function __call(string $method, array $args): string { return "$method(" . implode(', ', $args) . ") is not defined"; }
    public function __toString(): string { return "Product: {$this->name}"; }
}
$p = new Product('Pen');
$p->price = 10;                          // __set
echo $p->price, PHP_EOL;                 // __get
var_export(isset($p->price)); echo PHP_EOL;  // __isset
echo $p->discount(5), PHP_EOL;           // __call
echo $p;                                 // __toString
```

Output: 10, true, discount(5) is not defined, Product: Pen.

**Q. Use two classes with the same name from different namespaces.**

**ANS :**

```php
<?php
namespace App\Models {
    class User { public function who(): string { return __CLASS__; } }
}
namespace Admin\Models {
    class User { public function who(): string { return __CLASS__; } }
}
namespace {
    use App\Models\User;
    use Admin\Models\User as AdminUser;
    echo (new User())->who(), PHP_EOL;
    echo (new AdminUser())->who();
}
```

Output: App\Models\User, then Admin\Models\User. `use ... as` gives one of them an alias.

**Q. Escape user input before printing it in HTML (prevent XSS).**

**ANS :**

```php
<?php
$name = '<script>alert("hi")</script>';
echo htmlspecialchars($name, ENT_QUOTES, 'UTF-8');
```

Output: `&lt;script&gt;alert(&quot;hi&quot;)&lt;/script&gt;` (the browser shows it as text and does not run it).

**Q. Decode and encode JSON while avoiding common pitfalls.**

**ANS :**

```php
<?php
$json = '{"name":"Amit","tags":[]}';
$obj = json_decode($json);         // stdClass object
$arr = json_decode($json, true);   // associative array
echo $obj->name, ' ', $arr['name'], PHP_EOL;

var_dump(json_decode('{bad}'));    // NULL, no exception by default
echo json_last_error_msg(), PHP_EOL;

$data = ['city' => 'पुणे', 'url' => 'a/b'];
echo json_encode($data), PHP_EOL;
echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
```

Output: Amit Amit, NULL, Syntax error, then escaped vs readable JSON. Pass `true` for arrays, check errors (or use JSON_THROW_ON_ERROR), and use flags to keep Unicode and slashes readable.

---

# 🟡 OFTEN ASKED — 5–6 years

**Q. Use PDO prepared statements to prevent SQL injection.**

**ANS :**

```php
<?php
$pdo = new PDO('sqlite::memory:');
$pdo->exec('CREATE TABLE users (id INTEGER PRIMARY KEY, email TEXT)');
$pdo->exec("INSERT INTO users(email) VALUES ('a@example.com')");
$stmt = $pdo->prepare('SELECT * FROM users WHERE email = ?'); $stmt->execute(['a@example.com']);
print_r($stmt->fetchAll(PDO::FETCH_ASSOC));
```

Requires pdo_sqlite. Output: one user.

**Q. Implement a database transaction.**

**ANS :**

```php
<?php
$db = new PDO('sqlite::memory:');
$db->exec('CREATE TABLE accounts(id INTEGER PRIMARY KEY, balance INTEGER)');
$db->exec('INSERT INTO accounts VALUES (1,100),(2,0)');
$db->beginTransaction();
try {
    $s=$db->prepare('UPDATE accounts SET balance=balance-? WHERE id=? AND balance>=?'); $s->execute([30,1,30]);
    if ($s->rowCount()!==1) throw new RuntimeException('Insufficient balance');
    $s=$db->prepare('UPDATE accounts SET balance=balance+? WHERE id=?'); $s->execute([30,2]);
    if ($s->rowCount()!==1) throw new RuntimeException('Missing account');
    $db->commit();
} catch (Throwable $e) { $db->rollBack(); throw $e; }
print_r($db->query('SELECT * FROM accounts')->fetchAll(PDO::FETCH_ASSOC));
```

Requires pdo_sqlite. Balances: 70 and 30.

**Q. Read a large file line by line using a generator.**

**ANS :**

```php
<?php
function lines(string $path): Generator {
    $f = fopen($path,'r'); if (!$f) throw new RuntimeException('Cannot open file');
    try { while (($line=fgets($f))!==false) yield rtrim($line,"\r\n"); } finally { fclose($f); }
}
$p=tempnam(sys_get_temp_dir(),'demo');
try { file_put_contents($p,"one\ntwo\n"); foreach(lines($p) as $line) echo $line.PHP_EOL; } finally { unlink($p); }
```

Output: one and two on separate lines.

**Q. Implement retry logic for a failing operation.**

**ANS :**

```php
<?php
function retry(callable $fn,int $attempts=3): mixed {
    if ($attempts<1) throw new InvalidArgumentException('Invalid attempts');
    for ($i = 1; ; $i++) {
        try { return $fn(); }
        catch (RuntimeException $e) {
            if ($i >= $attempts) throw $e;
            usleep(10000 * $i);
        }
    }
}
$n=0; echo retry(function() use (&$n) { if(++$n<2) throw new RuntimeException('Temporary failure'); return 'OK'; });
```

Output: OK. Retry only transient failures in production.

**Q. Write a PSR-4 autoloader with spl_autoload_register().**

**ANS :**

```php
<?php
$base = sys_get_temp_dir() . '/psr4demo';
@mkdir("$base/src/Models", 0777, true);
file_put_contents("$base/src/Models/User.php", '<?php namespace App\Models; class User { public string $name = "Amit"; }');

spl_autoload_register(function (string $class) use ($base): void {
    $prefix = 'App\\';                                   // namespace prefix → src/
    if (!str_starts_with($class, $prefix)) return;
    $file = "$base/src/" . str_replace('\\', '/', substr($class, strlen($prefix))) . '.php';
    if (is_file($file)) require $file;
});

echo (new App\Models\User())->name;   // App\Models\User → src/Models/User.php
```

Output: Amit. The class file is loaded only when the class is first used. With Composer, the same mapping is `"autoload": {"psr-4": {"App\\": "src/"}}` and `require 'vendor/autoload.php';`.

**Q. Generate and verify a CSRF token.**

**ANS :**

```php
<?php
session_start();
$_SESSION['csrf'] ??= bin2hex(random_bytes(32));
echo '<input type="hidden" name="csrf" value="' . $_SESSION['csrf'] . '">', PHP_EOL;

function checkCsrf(?string $sent): bool {
    return is_string($sent) && hash_equals($_SESSION['csrf'], $sent);
}
var_export(checkCsrf($_SESSION['csrf'])); echo PHP_EOL;   // real form
var_export(checkCsrf('forged'));                          // attacker's form
```

Output: the hidden input, then true, then false. `hash_equals()` compares in constant time.

**Q. Secure a session against hijacking.**

**ANS :**

```php
<?php
ini_set('session.use_strict_mode', '1');   // reject session IDs the server didn't create
session_set_cookie_params([
    'httponly' => true,                    // JavaScript cannot read the cookie
    'secure'   => true,                    // sent only over HTTPS
    'samesite' => 'Lax',
]);
session_start();
$oldId = session_id();

// after a successful login:
session_regenerate_id(true);               // new ID, old session deleted
$_SESSION['user_id'] = 42;
var_export($oldId !== session_id());
```

Output: true. Regenerating the ID on login stops session fixation; httponly, secure and strict mode make the ID harder to steal or plant.

**Q. Read and write data using streams (php://memory, php://output).**

**ANS :**

```php
<?php
$stream = fopen('php://memory', 'r+');
fwrite($stream, "line 1\nline 2\n");
rewind($stream);                                   // back to the start before reading
while (($line = fgets($stream)) !== false) echo strtoupper($line);
fclose($stream);

file_put_contents('php://output', 'written to output' . PHP_EOL);
```

Output: LINE 1, LINE 2, written to output. Streams use the same fopen/fwrite/fgets functions for memory, files, output and network.

**Q. Use SPL data structures: SplStack and SplQueue.**

**ANS :**

```php
<?php
function isBalanced(string $s): bool {
    $stack = new SplStack();
    $pairs = [')' => '(', ']' => '[', '}' => '{'];
    foreach (str_split($s) as $ch) {
        if (in_array($ch, $pairs, true)) $stack->push($ch);
        elseif (isset($pairs[$ch]) && ($stack->isEmpty() || $stack->pop() !== $pairs[$ch])) return false;
    }
    return $stack->isEmpty();
}
var_export(isBalanced('{[()]}')); echo PHP_EOL;
var_export(isBalanced('([)]')); echo PHP_EOL;

$queue = new SplQueue();
$queue->enqueue('first');
$queue->enqueue('second');
echo $queue->dequeue();
```

Output: true, false, first. SplStack is last in, first out; SplQueue is first in, first out.

---

# ⚪ RARE / ADDITIONAL — 5–6 years

**Q. Implement a simple in-memory TTL cache.**

**ANS :**

```php
<?php
class Cache {
    private array $items=[];
    public function set(string $key,mixed $value,int $ttl): void { $this->items[$key]=[$value,microtime(true)+$ttl]; }
    public function get(string $key): mixed { if (!isset($this->items[$key])) return null; if ($this->items[$key][1]<=microtime(true)) { unset($this->items[$key]); return null; } return $this->items[$key][0]; }
}
$c=new Cache(); $c->set('name','A',60); echo $c->get('name');
```

Output: A. Single-process demo.
