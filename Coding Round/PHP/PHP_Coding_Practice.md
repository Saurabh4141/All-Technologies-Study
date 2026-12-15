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

##### 1. Reverse a string

**ANS :**

###### Way 1: Without built-in solution functions

```php
<?php
$s = 'hello';
$result = '';
for ($i = strlen($s) - 1; $i >= 0; $i--) $result .= $s[$i];
echo $result;
```

###### Way 2: Using built-in functions

```php
<?php
echo strrev('hello');
```

Output: `olleh` (ASCII input).

##### 2. Check whether a string is a palindrome

**ANS :**

###### Way 1: Without built-in solution functions

```php
<?php
$s = 'madam';
$ok = true;
for ($i = 0, $j = strlen($s)-1; $i < $j; $i++, $j--) {
    if ($s[$i] !== $s[$j]) { $ok = false; break; }
}
echo $ok ? 'Yes' : 'No';
```

###### Way 2: Using built-in functions

```php
<?php
$s = 'madam';
echo $s === strrev($s) ? 'Yes' : 'No';
```

Output: `Yes`.

##### 3. Count character frequencies

**ANS :**

###### Way 1: Without built-in solution functions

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

###### Way 2: Using built-in functions

```php
<?php
$s = 'banana';
print_r(array_count_values(str_split($s)));
```

Output: b=1, a=3, n=2.

##### 4. Find the first non-repeating character

**ANS :**

###### Way 1: Without built-in solution functions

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

###### Way 2: Using built-in functions

```php
<?php
$counts = array_count_values(str_split('swiss'));
foreach ($counts as $char => $count) {
    if ($count === 1) { echo $char; break; }
}
```

Output: `w`.

##### 5. Remove duplicates from an array

**ANS :**

###### Way 1: Without built-in solution functions

```php
<?php
$a = [1,2,2,3,1];
$seen = []; $result = [];
foreach ($a as $v) {
    if (!isset($seen[$v])) { $result[] = $v; $seen[$v] = true; }
}
print_r($result);
```

###### Way 2: Using built-in functions

```php
<?php
$a = [1,2,2,3,1];
print_r(array_values(array_unique($a)));
```

Output: [1,2,3]. Both examples assume integer input.

##### 6. Find the second largest distinct number

**ANS :**

###### Way 1: Without built-in solution functions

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

###### Way 2: Using built-in functions

```php
<?php
$a = array_unique([5, 9, 9, 7]);
rsort($a, SORT_NUMERIC);
echo $a[1] ?? 'Not found';
```

Output: 7.

##### 7. Find two numbers that sum to a target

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

##### 8. Group employees by department

**ANS :**

```php
<?php
$employees = [['name'=>'A','dept'=>'IT'], ['name'=>'B','dept'=>'HR'], ['name'=>'C','dept'=>'IT']];
$groups = [];
foreach ($employees as $e) $groups[$e['dept']][] = $e['name'];
print_r($groups);
```

Output: IT => [A,C], HR => [B].

##### 9. Sort employees by salary descending

**ANS :**

###### Way 1: Without built-in solution functions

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

###### Way 2: Using built-in functions

```php
<?php
$a = [['name'=>'A','salary'=>30],['name'=>'B','salary'=>50]];
usort($a, fn($x,$y) => $y['salary'] <=> $x['salary']);
print_r($a);
```

Output: B before A. Prefer usort() for general use; manual insertion sort is for interview practice.

##### 10. Find missing number from 1 to N

**ANS :**

###### Way 1: Without built-in solution functions

```php
<?php
$a = [1,2,4,5]; $n = 5;
$sum = 0;
foreach ($a as $v) $sum += $v;
echo ($n * ($n+1) / 2) - $sum;
```

###### Way 2: Using built-in functions

```php
<?php
$a = [1,2,4,5]; $n = 5;
echo intdiv($n*($n+1),2) - array_sum($a);
```

Output: 3. Assumes exactly one missing number and no duplicates.

##### 11. Check if two strings are anagrams

**ANS :**

###### Way 1: Without built-in solution functions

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

###### Way 2: Using built-in functions

```php
<?php
$a = count_chars(strtolower('listen'), 1);
$b = count_chars(strtolower('silent'), 1);
var_export($a === $b);
```

Output: true (ASCII). Way 1 assumes lowercase input; Way 2 normalizes case.

##### 12. Flatten a nested array

**ANS :**

###### Way 1: Without built-in solution functions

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

###### Way 2: Using built-in functions

```php
<?php
$out = [];
array_walk_recursive([1, [2, [3]], 4], function ($value) use (&$out) {
    $out[] = $value;
});
print_r($out);
```

Output: [1,2,3,4].

##### 13. Hash and verify a password

**ANS :**

```php
<?php
$hash = password_hash('ExamplePassword123!', PASSWORD_DEFAULT);
var_export(password_verify('ExamplePassword123!', $hash));
```

Output: true.

##### 14. Implement an interface and inject its implementation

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

##### 15. Handle invalid JSON using exceptions

**ANS :**

```php
<?php
try { $data = json_decode('{bad}', true, 512, JSON_THROW_ON_ERROR); print_r($data); }
catch (JsonException $e) { echo 'Invalid JSON'; }
```

Output: Invalid JSON.

---

# 🟡 OFTEN ASKED — Pattern printing (3–5 years; revision for 5–6 years)

Practise each in 5–10 minutes. Manual solutions use loops and basic helpers only. Alphabet examples assume 1–26 rows.

##### 16. Print a square star pattern

**ANS :**

###### Way 1: Without built-in solution functions

```php
<?php
$n = 5;
for ($i = 1; $i <= $n; $i++) {
    for ($j = 1; $j <= $n; $j++) echo "*";
    echo PHP_EOL;
}
```

###### Way 2: Using built-in functions

```php
<?php
$n = 5;
for ($i = 1; $i <= $n; $i++) echo str_repeat("*", $n) . PHP_EOL;
```

**Output:**

```text
*****
*****
*****
*****
*****
```

##### 17. Print a right-angled star triangle

**ANS :**

###### Way 1: Without built-in solution functions

```php
<?php
$n = 5;
for ($i = 1; $i <= $n; $i++) {
    for ($j = 1; $j <= $i; $j++) echo "*";
    echo PHP_EOL;
}
```

###### Way 2: Using built-in functions

```php
<?php
$n = 5;
for ($i = 1; $i <= $n; $i++) echo str_repeat("*", $i) . PHP_EOL;
```

**Output:**

```text
*
**
***
****
*****
```

##### 18. Print an inverted star triangle

**ANS :**

###### Way 1: Without built-in solution functions

```php
<?php
$n = 5;
for ($i = $n; $i >= 1; $i--) {
    for ($j = 1; $j <= $i; $j++) echo "*";
    echo PHP_EOL;
}
```

###### Way 2: Using built-in functions

```php
<?php
$n = 5;
for ($i = $n; $i >= 1; $i--) echo str_repeat("*", $i) . PHP_EOL;
```

**Output:**

```text
*****
****
***
**
*
```

##### 19. Print a right-aligned star triangle

**ANS :**

###### Way 1: Without built-in solution functions

```php
<?php
$n = 5;
for ($i = 1; $i <= $n; $i++) {
    for ($j = 1; $j <= $n - $i; $j++) echo " ";
    for ($j = 1; $j <= $i; $j++) echo "*";
    echo PHP_EOL;
}
```

###### Way 2: Using built-in functions

```php
<?php
$n = 5;
for ($i = 1; $i <= $n; $i++) echo str_repeat(" ", $n - $i) . str_repeat("*", $i) . PHP_EOL;
```

**Output:**

```text
    *
   **
  ***
 ****
*****
```

##### 20. Print a centered star pyramid

**ANS :**

###### Way 1: Without built-in solution functions

```php
<?php
$n = 5;
for ($i = 1; $i <= $n; $i++) {
    for ($j = 1; $j <= $n - $i; $j++) echo " ";
    for ($j = 1; $j <= 2 * $i - 1; $j++) echo "*";
    echo PHP_EOL;
}
```

###### Way 2: Using built-in functions

```php
<?php
$n = 5;
for ($i = 1; $i <= $n; $i++) echo str_repeat(" ", $n - $i) . str_repeat("*", 2 * $i - 1) . PHP_EOL;
```

**Output:**

```text
    *
   ***
  *****
 *******
*********
```

##### 21. Print a diamond star pattern

**ANS :**

###### Way 1: Without built-in solution functions

```php
<?php
$n = 5;
for ($r = 1; $r <= 2 * $n - 1; $r++) {
    $i = $r <= $n ? $r : 2 * $n - $r;
    for ($j = 1; $j <= $n - $i; $j++) echo " ";
    for ($j = 1; $j <= 2 * $i - 1; $j++) echo "*";
    echo PHP_EOL;
}
```

###### Way 2: Using built-in functions

```php
<?php
$n = 5;
for ($r = 1; $r <= 2 * $n - 1; $r++) {
    $i = $r <= $n ? $r : 2 * $n - $r;
    echo str_repeat(" ", $n - $i) . str_repeat("*", 2 * $i - 1) . PHP_EOL;
}
```

**Output:**

```text
    *
   ***
  *****
 *******
*********
 *******
  *****
   ***
    *
```

##### 22. Print a hollow square star pattern

**ANS :**

###### Way 1: Without built-in solution functions

```php
<?php
$n = 5;
for ($i = 1; $i <= $n; $i++) {
    for ($j = 1; $j <= $n; $j++) echo ($i == 1 || $i == $n || $j == 1 || $j == $n) ? "*" : " ";
    echo PHP_EOL;
}
```

###### Way 2: Using built-in functions

```php
<?php
$n = 5;
for ($i = 1; $i <= $n; $i++) echo ($i == 1 || $i == $n ? str_repeat("*", $n) : "*" . str_repeat(" ", $n - 2) . "*") . PHP_EOL;
```

**Output:**

```text
*****
*   *
*   *
*   *
*****
```

##### 23. Print an increasing number triangle

**ANS :**

###### Way 1: Without built-in solution functions

```php
<?php
$n = 5;
for ($i = 1; $i <= $n; $i++) {
    for ($j = 1; $j <= $i; $j++) echo $j . ($j == $i ? "" : " ");
    echo PHP_EOL;
}
```

###### Way 2: Using built-in functions

```php
<?php
$n = 5;
for ($i = 1; $i <= $n; $i++) echo implode(" ", range(1, $i)) . PHP_EOL;
```

**Output:**

```text
1
1 2
1 2 3
1 2 3 4
1 2 3 4 5
```

##### 24. Print Floyd’s triangle

**ANS :**

###### Way 1: Without built-in solution functions

```php
<?php
$n = 5;
$num = 1;
for ($i = 1; $i <= $n; $i++) {
    for ($j = 1; $j <= $i; $j++) echo $num++ . ($j == $i ? "" : " ");
    echo PHP_EOL;
}
```

###### Way 2: Using built-in functions

```php
<?php
$n = 5;
$num = 1;
for ($i = 1; $i <= $n; $i++) {
    echo implode(" ", range($num, $num + $i - 1)) . PHP_EOL;
    $num += $i;
}
```

**Output:**

```text
1
2 3
4 5 6
7 8 9 10
11 12 13 14 15
```

##### 25. Print an alphabet triangle

**ANS :**

###### Way 1: Without built-in solution functions

```php
<?php
$n = 5;
for ($i = 1; $i <= $n; $i++) {
    for ($j = 0; $j < $i; $j++) echo chr(65 + $j) . ($j == $i - 1 ? "" : " ");
    echo PHP_EOL;
}
```

###### Way 2: Using built-in functions

```php
<?php
$n = 5;
for ($i = 1; $i <= $n; $i++) echo implode(" ", range("A", chr(64 + $i))) . PHP_EOL;
```

**Output:**

```text
A
A B
A B C
A B C D
A B C D E
```

---

# 🟡 OFTEN ASKED — 5–6 years

##### 26. Use PDO prepared statements to prevent SQL injection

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

##### 27. Implement a database transaction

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

##### 28. Read a large file line by line using a generator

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

##### 29. Implement retry logic for a failing operation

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

---

# ⚪ RARE / ADDITIONAL — 5–6 years

##### 30. Implement a simple in-memory TTL cache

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
