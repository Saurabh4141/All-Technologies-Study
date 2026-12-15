# JavaScript & jQuery Coding Interview Plan — Developer (3–6 years)

| **Level** | **Meaning** | **Time to give** |
| --- | --- | --- |
| 🔴 **Must know** | Core live coding (5–15 min) | ~60% |
| 🟡 **Often asked** | Advanced practical tasks (15–30 min) | ~30% |
| ⚪ **Rare / additional** | Specialized tasks or machine coding (45–90 min for assignments) | ~10% |

Finish Must know first. Experience labels indicate suggested depth, not eligibility. Times and priorities are study estimates, not verified interview statistics. Coding only.

Run each JavaScript answer independently with Node.js 22 (`node app.cjs`). For jQuery, save each full HTML example as `index.html` and open in a browser; internet is required for the CDN. jQuery is lower priority for a Node.js backend role.

---

## JavaScript — 🔴 MUST KNOW

##### 1. [3–5 years] Reverse a string without reverse()

**ANS :**



```javascript
const reverse = s => [...s].reduce((a, c) => c + a, '');
console.log(reverse('hello')); // olleh
```


##### 2. [3–5 years] Check whether a string is a palindrome

**ANS :**



```javascript
const isPalindrome = s => {
  const t = s.toLowerCase().replace(/[^a-z0-9]/g, '');
  return t === [...t].reverse().join('');
};
console.log(isPalindrome('Madam')); // true
```


##### 3. [3–5 years] Find the second-largest distinct number

**ANS :**



```javascript
const secondLargest = arr => [...new Set(arr)].sort((a,b) => b-a)[1];
console.log(secondLargest([5,5,3,1])); // 3
```


##### 4. [3–5 years] Remove duplicate values from an array

**ANS :**



```javascript
const unique = arr => [...new Set(arr)];
console.log(unique([1,2,1])); // [1,2]
```


##### 5. [3–5 years] Count occurrences of each character

**ANS :**



```javascript
function frequency(s) {
  const counts = new Map();
  for (const c of s) counts.set(c, (counts.get(c) ?? 0) + 1);
  return counts;
}
console.log(Object.fromEntries(frequency('aba'))); // {a:2,b:1}
```


##### 6. [3–5 years] Find the first non-repeating character

**ANS :**



```javascript
function firstUnique(s) {
  const counts = new Map();
  for (const c of s) counts.set(c,(counts.get(c) ?? 0)+1);
  return [...s].find(c => counts.get(c) === 1);
}
console.log(firstUnique('aabbc')); // c
```


##### 7. [3–5 years] Check whether two strings are anagrams

**ANS :**



```javascript
const normalize = s => [...s.toLowerCase()].sort().join('');
const isAnagram = (a,b) => normalize(a) === normalize(b);
console.log(isAnagram('listen','silent')); // true
```


##### 8. [3–5 years] Find missing number from 1 to N (one missing, no duplicates)

**ANS :**



```javascript
const missing = (arr,n) => n*(n+1)/2 - arr.reduce((a,b) => a+b,0);
console.log(missing([1,2,4],4)); // 3
```


##### 9. [3–5 years] Find two numbers whose sum equals a target

**ANS :**



```javascript
function twoSum(arr, target) {
  const seen = new Map();
  for (let i=0; i<arr.length; i++) {
    if (seen.has(target-arr[i])) return [seen.get(target-arr[i]), i];
    seen.set(arr[i], i);
  }
  return [];
}
console.log(twoSum([2,7,11],9)); // [0,1]
```


##### 10. [3–5 years] Flatten a nested array without flat()

**ANS :**



```javascript
const flatten = arr => arr.reduce((out,x) => out.concat(Array.isArray(x) ? flatten(x) : [x]), []);
console.log(flatten([1,[2,[3]]])); // [1,2,3]
```


##### 11. [3–5 years] Group employees by department

**ANS :**



```javascript
const employees = [{name:'Amit',dept:'IT',salary:50},{name:'Neha',dept:'HR',salary:70}];
const grouped = employees.reduce((m,e) => {
  (m[e.dept] ??= []).push(e);
  return m;
}, Object.create(null));
console.log(grouped); // groups by dept
```


##### 12. [3–5 years] Sort employees by salary without modifying the original array

**ANS :**



```javascript
const employees = [{name:'Amit',dept:'IT',salary:50},{name:'Neha',dept:'HR',salary:70}];
const sorted = [...employees].sort((a,b) => b.salary-a.salary);
console.log(sorted); // descending salary
```


##### 13. [3–5 years] Find duplicate numbers

**ANS :**



```javascript
const arr = [1,2,1];
const seen = new Set(), duplicates = new Set();
for (const n of arr) {
  if (seen.has(n)) duplicates.add(n);
  seen.add(n);
}
console.log([...duplicates]); // [1]
```


##### 14. [3–5 years] Implement debounce

**ANS :**



```javascript
function debounce(fn, delay) {
  let timer;
  return function (...args) {
    clearTimeout(timer);
    timer = setTimeout(() => fn.apply(this,args), delay);
  };
}
const run = debounce(console.log,100); run('a'); run('b'); // b
```


##### 15. [3–5 years] Implement throttle (leading edge)

**ANS :**



```javascript
function throttle(fn, delay) {
  let last = -Infinity;
  return function (...args) {
    const now = Date.now();
    if (now-last >= delay) { last = now; return fn.apply(this,args); }
  };
}
const run = throttle(console.log,100); run('a'); run('b'); // a
```


##### 16. [3–5 years] Split an array into chunks of size N

**ANS :**



```javascript
function chunk(arr,n) {
  if (!Number.isInteger(n) || n < 1) throw new RangeError("Invalid size");
  const out = [];
  for (let i=0;i<arr.length;i+=n) out.push(arr.slice(i,i+n));
  return out;
}
console.log(chunk([1,2,3],2)); // [[1,2],[3]]
```


##### 17. [3–5 years] Implement a closure-based counter

**ANS :**



```javascript
function counter() {
  let count = 0;
  return () => ++count;
}
const next = counter(); console.log(next(),next()); // 1 2
```


##### 18. [3–5 years] Find intersection of two arrays (unique values)

**ANS :**



```javascript
const a = [1,2], b = [2,3];
const set = new Set(b);
const intersection = [...new Set(a.filter(x => set.has(x)))];
console.log(intersection); // [2]
```


##### 19. [3–5 years] Find the longest substring without repeating characters

**ANS :**

Assume ASCII input.

```javascript
function longest(s) {
  const last = new Map(); let start=0,best='';
  for(let i=0;i<s.length;i++){
    if(last.has(s[i])) start=Math.max(start,last.get(s[i])+1);
    last.set(s[i],i);
    if(i-start+1>best.length) best=s.slice(start,i+1);
  }
  return best;
}
console.log(longest('abcabcbb')); // abc
```


##### 20. [3–5 years] Find the total price of active products

**ANS :**



```javascript
const products=[{price:10,active:true},{price:20,active:false},{price:30,active:true}];
console.log(products.filter(p=>p.active).reduce((sum,p)=>sum+p.price,0)); // 40
```


##### 21. [3–5 years] Implement Promise.all for an iterable

**ANS :**



```javascript
function all(items){
  return new Promise((resolve,reject)=>{
    const list=Array.from(items), results=[]; let remaining=list.length;
    if(!remaining) return resolve([]);
    list.forEach((item,i)=>Promise.resolve(item).then(value=>{
      results[i]=value; if(--remaining===0) resolve(results);
    },reject));
  });
}
all([Promise.resolve(1),2]).then(console.log); // [1,2]
```


##### 22. [3–5 years] Check whether a value is an array

**ANS :**



```javascript
console.log(Array.isArray([1, 2]));        // true
console.log(Array.isArray({ length: 2 })); // false
console.log(Object.prototype.toString.call([]) === '[object Array]'); // true
```


##### 23. [3–5 years] Empty an array (and know which way affects other references)

**ANS :**



```javascript
let a = [1, 2, 3];
const ref = a;
a.length = 0;          // empties the same array: every reference sees it
console.log(ref);      // []

let b = [1, 2, 3];
b = [];                // new array; old references still hold [1, 2, 3]

const c = [1, 2, 3];
c.splice(0);           // also empties in place
console.log(b, c);     // [] []
```


##### 24. [3–5 years] Check whether a number is an integer

**ANS :**



```javascript
console.log(Number.isInteger(5));     // true
console.log(Number.isInteger(5.5));   // false
console.log(Number.isInteger('5'));   // false
const isInt = n => typeof n === 'number' && n % 1 === 0; // manual way
console.log(isInt(10), isInt(10.1));  // true false
```


##### 25. [3–5 years] Find the second-smallest distinct number

**ANS :**



```javascript
const secondSmallest = arr => {
  let first = Infinity, second = Infinity;
  for (const n of arr) {
    if (n < first) { second = first; first = n; }
    else if (n > first && n < second) second = n;
  }
  return second === Infinity ? undefined : second;
};
console.log(secondSmallest([5, 1, 1, 3, 2])); // 2
```


##### 26. [3–5 years] Reverse an array without reverse()

**ANS :**



```javascript
const reverseArray = arr => {
  const out = [...arr];
  for (let i = 0, j = out.length - 1; i < j; i++, j--) [out[i], out[j]] = [out[j], out[i]];
  return out;
};
console.log(reverseArray([1, 2, 3, 4])); // [ 4, 3, 2, 1 ]
```


##### 27. [3–5 years] Check whether two arrays have the same elements (any order)

**ANS :**



```javascript
const sameElements = (a, b) => {
  if (a.length !== b.length) return false;
  const count = new Map();
  for (const x of a) count.set(x, (count.get(x) || 0) + 1);
  for (const x of b) {
    if (!count.get(x)) return false;
    count.set(x, count.get(x) - 1);
  }
  return true;
};
console.log(sameElements([1, 2, 3, 3], [3, 1, 3, 2])); // true
console.log(sameElements([1, 2, 3, 3], [1, 2, 3, 4])); // false
```


##### 28. [3–5 years] Find the union of two arrays (unique values)

**ANS :**



```javascript
const union = (a, b) => [...new Set([...a, ...b])];
console.log(union([1, 2, 3, 3], [3, 4, 6])); // [ 1, 2, 3, 4, 6 ]
```


##### 29. [3–5 years] Reverse an integer (keep the sign)

**ANS :**



```javascript
const reverseInt = n => {
  let rev = 0, x = Math.abs(n);
  while (x > 0) { rev = rev * 10 + (x % 10); x = Math.floor(x / 10); }
  return rev * Math.sign(n);
};
console.log(reverseInt(1230), reverseInt(-56)); // 321 -65
```


##### 30. [3–5 years] Insert an element at a given position without splice()

**ANS :**



```javascript
const insertAt = (arr, pos, value) => {
  const out = [...arr];
  for (let i = out.length; i > pos; i--) out[i] = out[i - 1]; // shift right
  out[pos] = value;
  return out;
};
console.log(insertAt([10, 3, 26, 44], 2, 99)); // [ 10, 3, 99, 26, 44 ]
console.log([10, 3, 26, 44].toSpliced(2, 0, 99)); // built-in way, same result
```


##### 31. [3–5 years] Delete an element at a given position without splice()

**ANS :**



```javascript
const deleteAt = (arr, pos) => {
  const out = [...arr];
  for (let i = pos; i < out.length - 1; i++) out[i] = out[i + 1]; // shift left
  out.length--;
  return out;
};
console.log(deleteAt([10, 3, 26, 44], 1)); // [ 10, 26, 44 ]
console.log([10, 3, 26, 44].toSpliced(1, 1)); // built-in way, same result
```


##### 32. [3–5 years] Merge two arrays, and merge two sorted arrays into one sorted array

**ANS :**



```javascript
console.log([...[1, 5], ...[2, 6]]); // [ 1, 5, 2, 6 ]  (or a.concat(b))

// both arrays already sorted → merge in one pass
const mergeSorted = (a, b) => {
  const out = [];
  let i = 0, j = 0;
  while (i < a.length && j < b.length) out.push(a[i] < b[j] ? a[i++] : b[j++]);
  return out.concat(a.slice(i), b.slice(j));
};
console.log(mergeSorted([3, 7, 12], [4, 9, 25, 45])); // [3, 4, 7, 9, 12, 25, 45]
```


##### 33. [3–5 years] Sort an array using bubble sort

**ANS :**



```javascript
const bubbleSort = arr => {
  const a = [...arr];
  for (let i = 0; i < a.length - 1; i++) {
    let swapped = false;
    for (let j = 0; j < a.length - 1 - i; j++) {
      if (a[j] > a[j + 1]) { [a[j], a[j + 1]] = [a[j + 1], a[j]]; swapped = true; }
    }
    if (!swapped) break; // already sorted
  }
  return a;
};
console.log(bubbleSort([1, 4, 68, 9, 4, 6, 2, 34])); // [1, 2, 4, 4, 6, 9, 34, 68]
```


##### 34. [3–5 years] Add two arrays of different lengths element by element

**ANS :**



```javascript
const addArrays = (a, b) =>
  Array.from({ length: Math.max(a.length, b.length) }, (_, i) => (a[i] ?? 0) + (b[i] ?? 0));
console.log(addArrays([2, 3, 4, 5], [6, 3, 4])); // [ 8, 6, 8, 5 ]
```


##### 35. [3–5 years] Output: an arrow function used as an object method returns this.name

**ANS :**



```javascript
const person = {
  name: 'John',
  greetArrow: () => this.name,          // arrow: `this` comes from the outer scope
  greetNormal() { return this.name; },  // normal method: `this` is person
};
console.log(person.greetArrow());  // undefined (module scope `this` is {})
console.log(person.greetNormal()); // John
```


##### 36. [3–5 years] Find the maximum number of consecutive 1s (or 0s) in a binary array

**ANS :**



```javascript
const maxConsecutive = (arr, bit = 1) => {
  let best = 0, run = 0;
  for (const x of arr) {
    run = x === bit ? run + 1 : 0;
    best = Math.max(best, run);
  }
  return best;
};
const bits = [1, 0, 0, 1, 1, 1, 0, 1, 1, 1, 1];
console.log(maxConsecutive(bits), maxConsecutive(bits, 0)); // 4 2
```


##### 37. [3–5 years] Count how many times a substring appears in a string

**ANS :**



```javascript
const countSubstring = (str, sub) => {
  let count = 0, i = str.indexOf(sub);
  while (i !== -1) { count++; i = str.indexOf(sub, i + sub.length); }
  return count;
};
const text = 'I have 2 oranges, she has 1 orange and 1 Orange.';
console.log(countSubstring(text, 'orange'));                       // 2
console.log(countSubstring(text.toLowerCase(), 'orange'));         // 3 (ignore case)
console.log(text.split('orange').length - 1);                      // 2 (short way)
```


##### 38. [3–5 years] Check whether brackets are balanced

**ANS :**



```javascript
const isBalanced = s => {
  const stack = [], pairs = { ')': '(', ']': '[', '}': '{' };
  for (const ch of s) {
    if ('([{'.includes(ch)) stack.push(ch);
    else if (ch in pairs && stack.pop() !== pairs[ch]) return false;
  }
  return stack.length === 0;
};
console.log(isBalanced('{[()]}'), isBalanced('([)]'), isBalanced('((')); // true false false
```


##### 39. [3–5 years] Write polyfills for forEach, map, filter, reduce, every, some, find, findIndex, indexOf and includes. (For flat, see "Flatten a nested array without flat()".)

**ANS :**



```javascript
Array.prototype.myForEach = function (cb) {
  for (let i = 0; i < this.length; i++) if (i in this) cb(this[i], i, this);
};
Array.prototype.myMap = function (cb) {
  const out = [];
  for (let i = 0; i < this.length; i++) if (i in this) out[i] = cb(this[i], i, this);
  return out;
};
Array.prototype.myFilter = function (cb) {
  const out = [];
  for (let i = 0; i < this.length; i++) if (i in this && cb(this[i], i, this)) out.push(this[i]);
  return out;
};
Array.prototype.myReduce = function (cb, init) {
  let i = 0, acc = init;
  if (arguments.length < 2) {
    if (this.length === 0) throw new TypeError('Reduce of empty array with no initial value');
    acc = this[i++];
  }
  for (; i < this.length; i++) acc = cb(acc, this[i], i, this);
  return acc;
};
Array.prototype.myEvery = function (cb) {
  for (let i = 0; i < this.length; i++) if (!cb(this[i], i, this)) return false;
  return true;
};
Array.prototype.mySome = function (cb) {
  for (let i = 0; i < this.length; i++) if (cb(this[i], i, this)) return true;
  return false;
};
Array.prototype.myFind = function (cb) {
  for (let i = 0; i < this.length; i++) if (cb(this[i], i, this)) return this[i];
  return undefined;
};
Array.prototype.myFindIndex = function (cb) {
  for (let i = 0; i < this.length; i++) if (cb(this[i], i, this)) return i;
  return -1;
};
Array.prototype.myIndexOf = function (value) {
  for (let i = 0; i < this.length; i++) if (this[i] === value) return i;
  return -1;
};
Array.prototype.myIncludes = function (value) {
  for (let i = 0; i < this.length; i++) if (this[i] === value || (value !== value && this[i] !== this[i])) return true;
  return false; // the second check makes NaN match NaN, like includes()
};

const nums = [1, 2, 3, 4];
nums.myForEach(n => process.stdout.write(n + ' '));   // 1 2 3 4
console.log();
console.log(nums.myMap(n => n * 2));                  // [ 2, 4, 6, 8 ]
console.log(nums.myFilter(n => n % 2 === 0));         // [ 2, 4 ]
console.log(nums.myReduce((sum, n) => sum + n, 0));   // 10
console.log(nums.myEvery(n => n > 0), nums.mySome(n => n > 3)); // true true
console.log(nums.myFind(n => n > 2), nums.myFindIndex(n => n > 2)); // 3 2
console.log(nums.myIndexOf(3), [NaN].myIncludes(NaN)); // 2 true
```

##### 40. [3–5 years] Swap two variables using a temporary variable, without a temporary variable, and with array destructuring

*(Asked in LD Interview Question)*

**ANS :**

```javascript
// 1. Using a temporary variable
let a = 5, b = 10;
const temp = a;
a = b;
b = temp;
console.log(a, b); // 10 5

// 2. Without a temporary variable (addition and subtraction)
let x = 5, y = 10;
x = x + y; // x = 15
y = x - y; // y = 5
x = x - y; // x = 10
console.log(x, y); // 10 5

// 3. Using array destructuring
let p = 5, q = 10;
[p, q] = [q, p];
console.log(p, q); // 10 5
```

The addition/subtraction way works only for numbers. Destructuring is the usual way in modern
JavaScript.



---

## JavaScript — 🟡 OFTEN ASKED

##### 41. [5–6 years] Implement memoization for a single primitive argument

**ANS :**



```javascript
function memoize(fn) {
  const cache = new Map();
  return x => { if (!cache.has(x)) cache.set(x,fn(x)); return cache.get(x); };
}
const square = memoize(x=>x*x); console.log(square(4),square(4)); // 16 16
```


##### 42. [5–6 years] Implement a simple LRU cache

**ANS :**



```javascript
class LRU {
  constructor(max) { if (!Number.isInteger(max)||max<1) throw new RangeError(); this.max=max; this.map=new Map(); }
  get(k) { if (!this.map.has(k)) return undefined; const v=this.map.get(k); this.map.delete(k); this.map.set(k,v); return v; }
  set(k,v) { this.map.delete(k); this.map.set(k,v); if(this.map.size>this.max) this.map.delete(this.map.keys().next().value); }
}
const cache = new LRU(2); cache.set('a',1); cache.set('b',2); cache.get('a'); cache.set('c',3); console.log(cache.get('b')); // undefined
```


##### 43. [5–6 years] Implement a Promise-based sleep function

**ANS :**



```javascript
const sleep = ms => new Promise(resolve => setTimeout(resolve, ms));
sleep(100).then(()=>console.log('Done'));
```


##### 44. [5–6 years] Implement function currying for three arguments

**ANS :**



```javascript
const curry = fn => a => b => c => fn(a, b, c);
console.log(curry((a,b,c)=>a+b+c)(1)(2)(3)); // 6
```


##### 45. [5–6 years] Implement a deep clone for plain objects and arrays

**ANS :**

Scope: plain enumerable string-keyed data, including cycles; not Date, Map or class instances.

```javascript
function clone(value,seen=new WeakMap()){
  if(value===null||typeof value!=='object') return value;
  if(seen.has(value)) return seen.get(value);
  const out=Array.isArray(value)?new Array(value.length):Object.create(null);
  seen.set(value,out);
  for(const key of Object.keys(value)) out[key]=clone(value[key],seen);
  return out;
}
const original={a:[1]}; const copy=clone(original); copy.a.push(2);
console.log(original.a,copy.a); // [1] [1,2]
```


##### 46. [5–6 years] Find continuous subarrays whose sum equals a given number

**ANS :**



```javascript
const subarraysWithSum = (arr, target) => {
  const result = [];
  for (let i = 0; i < arr.length; i++) {
    let sum = 0;
    for (let j = i; j < arr.length; j++) {
      sum += arr[j];
      if (sum === target) result.push(arr.slice(i, j + 1));
    }
  }
  return result;
};
console.log(subarraysWithSum([5, 4, 1, 2, 3], 7)); // [ [ 4, 1, 2 ] ]

// only positive numbers → sliding window, O(n)
const firstSubarray = (arr, target) => {
  let start = 0, sum = 0;
  for (let end = 0; end < arr.length; end++) {
    sum += arr[end];
    while (sum > target && start < end) sum -= arr[start++];
    if (sum === target) return arr.slice(start, end + 1);
  }
  return null;
};
console.log(firstSubarray([1, 4, 20, 3, 10, 5], 33)); // [ 20, 3, 10 ]
```


##### 47. [5–6 years] Count distinct elements in every window of size k

**ANS :**



```javascript
const distinctInWindows = (arr, k) => {
  const freq = new Map(), out = [];
  for (let i = 0; i < arr.length; i++) {
    freq.set(arr[i], (freq.get(arr[i]) || 0) + 1);          // add new element
    if (i >= k) {                                           // remove element that left
      const old = arr[i - k];
      freq.get(old) === 1 ? freq.delete(old) : freq.set(old, freq.get(old) - 1);
    }
    if (i >= k - 1) out.push(freq.size);
  }
  return out;
};
console.log(distinctInWindows([1, 2, 1, 3, 4, 2, 3], 4)); // [ 3, 4, 4, 3 ]
```


##### 48. [5–6 years] Find the rotation with the maximum Hamming distance

**ANS :**



```javascript
const maxHammingRotation = arr => {
  const n = arr.length;
  let best = 0;
  for (let r = 1; r < n; r++) {                     // try every rotation
    let diff = 0;
    for (let i = 0; i < n; i++) if (arr[i] !== arr[(i + r) % n]) diff++;
    best = Math.max(best, diff);
  }
  return best;
};
console.log(maxHammingRotation([2, 4, 6, 8])); // 4
console.log(maxHammingRotation([1, 4, 1]));    // 2
```


##### 49. [5–6 years] Check whether a string is a rotation of a palindrome

**ANS :**



```javascript
const isPal = s => s === [...s].reverse().join('');
const isRotatedPalindrome = s => {
  for (let i = 0; i < s.length; i++) {
    if (isPal(s.slice(i) + s.slice(0, i))) return true;  // check every rotation
  }
  return false;
};
console.log(isRotatedPalindrome('aab'));   // true  ("aba" is a rotation)
console.log(isRotatedPalindrome('abcde')); // false
```


##### 50. [5–6 years] Check whether two strings are k-anagrams

**ANS :**



```javascript
const areKAnagrams = (a, b, k) => {
  if (a.length !== b.length) return false;
  const count = {};
  for (const ch of a) count[ch] = (count[ch] || 0) + 1;
  let changes = 0;
  for (const ch of b) {
    if (count[ch] > 0) count[ch]--;
    else changes++;                // this char of b has no match in a
  }
  return changes <= k;
};
console.log(areKAnagrams('anagram', 'grammar', 3)); // true  (2 changes)
console.log(areKAnagrams('geeks', 'eggkf', 1));     // false (2 changes)
```


##### 51. [5–6 years] Find all distinct palindromic substrings of a string

**ANS :**



```javascript
const palindromicSubstrings = s => {
  const found = new Set();
  const expand = (l, r) => {
    while (l >= 0 && r < s.length && s[l] === s[r]) found.add(s.slice(l--, ++r));
  };
  for (let i = 0; i < s.length; i++) {
    expand(i, i);       // odd length, centre is one char
    expand(i, i + 1);   // even length, centre is between two chars
  }
  return [...found];
};
console.log(palindromicSubstrings('abaaa')); // [ 'a', 'b', 'aba', 'aa', 'aaa' ]
```


##### 52. [5–6 years] Check whether a string has a repeated subsequence (length 2 or more)

**ANS :**



```javascript
// A repeated subsequence of length 2+ exists if, after removing chars that appear
// only once, the remaining string is NOT a palindrome (or a char appears 3+ times).
const hasRepeatedSubsequence = s => {
  const count = {};
  for (const ch of s) count[ch] = (count[ch] || 0) + 1;
  if (Object.values(count).some(c => c >= 3)) return true;
  const kept = [...s].filter(ch => count[ch] > 1).join('');
  return kept !== [...kept].reverse().join('');
};
console.log(hasRepeatedSubsequence('XYBAXB'));  // true  ("XB" appears twice)
console.log(hasRepeatedSubsequence('XBXAXB'));  // true  (X appears 3 times)
console.log(hasRepeatedSubsequence('ABCA'));    // false
```

##### 53. [5–6 years] Implement a singly linked list without a library: add, update, delete, remove, search and display

*(Asked in LD Interview Question)*

**ANS :**

```javascript
class Node {
  constructor(data) {
    this.data = data;
    this.next = null;
  }
}

class LinkedList {
  constructor() {
    this.head = null;
  }

  // Insert a node at the end
  add(data) {
    const node = new Node(data);
    if (!this.head) {
      this.head = node;
      return;
    }
    let current = this.head;
    while (current.next) current = current.next;
    current.next = node;
  }

  // Update the first matching node
  update(oldValue, newValue) {
    let current = this.head;
    while (current) {
      if (current.data === oldValue) {
        current.data = newValue;
        return true;
      }
      current = current.next;
    }
    return false; // value not found
  }

  // Delete the first matching node
  delete(value) {
    if (!this.head) return false;        // empty list
    if (this.head.data === value) {      // deleting the head
      this.head = this.head.next;
      return true;
    }
    let prev = this.head;
    while (prev.next && prev.next.data !== value) prev = prev.next;
    if (!prev.next) return false;        // value not found
    prev.next = prev.next.next;          // skip the deleted node
    return true;
  }

  // Alias for delete
  remove(value) {
    return this.delete(value);
  }

  // Check whether a value exists
  search(value) {
    let current = this.head;
    while (current) {
      if (current.data === value) return true;
      current = current.next;
    }
    return false;
  }

  // Display all nodes in sequence
  display() {
    if (!this.head) {
      console.log('List is empty');
      return;
    }
    const values = [];
    let current = this.head;
    while (current) {
      values.push(current.data);
      current = current.next;
    }
    console.log(values.join(' -> '));
  }
}

const list = new LinkedList();
list.display();                // List is empty
console.log(list.delete(5));   // false (empty list)
list.add(10);
list.add(20);
list.add(30);
list.display();                // 10 -> 20 -> 30
list.update(20, 25);
list.display();                // 10 -> 25 -> 30
list.delete(10);               // delete the head
list.display();                // 25 -> 30
console.log(list.remove(99));  // false (value not found)
console.log(list.search(30));  // true
console.log(list.search(10));  // false
```

- **Empty list:** `delete` returns `false` and `display` prints `List is empty`.
- **Deleting the head:** move `head` to the next node.
- **Value not found:** `update`, `delete` and `remove` return `false`.

##### 54. [5–6 years] Reverse a linked list

*(Asked in LD Interview Question)*

**ANS :**

```javascript
class Node {
  constructor(data) {
    this.data = data;
    this.next = null;
  }
}

function reverseList(head) {
  let prev = null;
  let current = head;
  while (current) {
    const next = current.next; // 1. remember the next node
    current.next = prev;       // 2. point this node backwards
    prev = current;            // 3. move prev forward
    current = next;            // 4. move current forward
  }
  return prev;                 // prev is the new head
}

// Build 1 -> 2 -> 3 -> 4
const head = new Node(1);
head.next = new Node(2);
head.next.next = new Node(3);
head.next.next.next = new Node(4);

function print(node) {
  const values = [];
  while (node) {
    values.push(node.data);
    node = node.next;
  }
  console.log(values.join(' -> ') || 'empty');
}

print(head);              // 1 -> 2 -> 3 -> 4
print(reverseList(head)); // 4 -> 3 -> 2 -> 1
print(reverseList(null)); // empty
```

Walk the list once and point each node's `next` to the node **before** it. Keep three
pointers: `prev`, `current` and `next`. When `current` becomes `null`, `prev` is the new head.

- **Time:** O(n). **Space:** O(1).
- **Empty list:** the loop does not run and `null` is returned.


##### 55. [5–6 years] Find the middle node of a linked list

*(Asked in LD Interview Question)*

**ANS :**

```javascript
class Node {
  constructor(data) {
    this.data = data;
    this.next = null;
  }
}

function findMiddle(head) {
  let slow = head;
  let fast = head;
  while (fast && fast.next) {
    slow = slow.next;      // 1 step
    fast = fast.next.next; // 2 steps
  }
  return slow;             // null for an empty list
}

function buildList(values) {
  let head = null;
  for (let i = values.length - 1; i >= 0; i--) {
    const node = new Node(values[i]);
    node.next = head;
    head = node;
  }
  return head;
}

console.log(findMiddle(buildList([1, 2, 3, 4, 5])).data); // 3
console.log(findMiddle(buildList([1, 2, 3, 4])).data);    // 3 (second of the two middles)
console.log(findMiddle(buildList([])));                   // null
```

Move `slow` 1 step and `fast` 2 steps. When `fast` reaches the end, `slow` is at the middle.

- **Even length:** this returns the **second** of the two middle nodes.
- **Time:** O(n), one pass. **Space:** O(1).


##### 56. [5–6 years] Remove duplicate nodes from a linked list

*(Asked in LD Interview Question)*

**ANS :**

```javascript
class Node {
  constructor(data) {
    this.data = data;
    this.next = null;
  }
}

function removeDuplicates(head) {
  if (!head) return head;          // empty list
  const seen = new Set([head.data]);
  let current = head;
  while (current.next) {
    if (seen.has(current.next.data)) {
      current.next = current.next.next; // skip the duplicate node
    } else {
      seen.add(current.next.data);
      current = current.next;
    }
  }
  return head;
}

function buildList(values) {
  let head = null;
  for (let i = values.length - 1; i >= 0; i--) {
    const node = new Node(values[i]);
    node.next = head;
    head = node;
  }
  return head;
}

function print(node) {
  const values = [];
  while (node) {
    values.push(node.data);
    node = node.next;
  }
  console.log(values.join(' -> ') || 'empty');
}

print(removeDuplicates(buildList([3, 1, 3, 2, 1, 3]))); // 3 -> 1 -> 2
print(removeDuplicates(buildList([5, 5, 5])));          // 5
print(removeDuplicates(buildList([])));                 // empty
```

Keep a `Set` of values already seen. If the next node's value is in the set, skip that node
(`current.next = current.next.next`); otherwise add the value and move forward. The first
occurrence of each value stays, in the original order.

- Works for an **unsorted** list.
- **Time:** O(n). **Space:** O(n) for the `Set`.




---

## jQuery — 🟡 OFTEN ASKED (if on CV)

##### 57. [3–5 years] Select elements by ID, class and attribute

**ANS :**

Console: Amit 1 1.

```html
<!doctype html>
<html><head><meta charset="utf-8"><title>Practice</title></head><body>
<p id="user">Amit</p><p class="item">Item</p><input name="email">
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script>
console.log($('#user').text(), $('.item').length, $('input[name=email]').length);
</script>
</body></html>
```


##### 58. [3–5 years] Bind a click event to dynamically added buttons

**ANS :**

Click Add, then Remove.

```html
<!doctype html>
<html><head><meta charset="utf-8"><title>Practice</title></head><body>
<ul id="list"></ul><button id="add">Add</button>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script>
$('#list').on('click','.remove',function(){ $(this).closest('li').remove(); });
$('#add').on('click',()=>$('#list').append('<li>Item <button class="remove">Remove</button></li>'));
</script>
</body></html>
```


##### 59. [3–5 years] Send an AJAX GET request and handle failure

**ANS :**

Click Load. Requires internet and external demo API availability.

```html
<!doctype html>
<html><head><meta charset="utf-8"><title>Practice</title></head><body>
<button id="load">Load</button><pre id="result"></pre>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script>
$('#load').on('click',()=>$.ajax({url:'https://jsonplaceholder.typicode.com/users/1',dataType:'json'}).done(data=>$('#result').text(data.name)).fail(xhr=>$('#result').text('Error '+xhr.status)));
</script>
</body></html>
```


##### 60. [3–5 years] Prevent duplicate event handlers

**ANS :**

Click Save → one console message.

```html
<!doctype html>
<html><head><meta charset="utf-8"><title>Practice</title></head><body>
<button id="save">Save</button>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script>
function saveHandler(){console.log('Saved');}
function bind(){ $('#save').off('click.save').on('click.save',saveHandler); }
bind(); bind();
</script>
</body></html>
```


##### 61. [3–5 years] Render untrusted data as text safely

**ANS :**

Displays literal markup, not bold HTML.

```html
<!doctype html>
<html><head><meta charset="utf-8"><title>Practice</title></head><body>
<div id="result"></div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script>
const apiResponse={name:'<b>Amit</b>'};
$('#result').text(apiResponse.name);
</script>
</body></html>
```


##### 62. [3–5 years] Serialize a form without reloading

**ANS :**

Submit → email=a%40example.com.

```html
<!doctype html>
<html><head><meta charset="utf-8"><title>Practice</title></head><body>
<form id="form"><input name="email" value="a@example.com"><button>Submit</button></form>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script>
$('#form').on('submit',function(e){ e.preventDefault(); console.log($(this).serialize()); });
</script>
</body></html>
```


##### 63. [3–5 years] Filter a list as the user types

**ANS :**

Type neh → only Neha remains.

```html
<!doctype html>
<html><head><meta charset="utf-8"><title>Practice</title></head><body>
<input id="search"><ul><li>Amit</li><li>Neha</li></ul>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script>
$('#search').on('input',function(){const term=$(this).val().toLowerCase(); $('li').each(function(){ $(this).toggle($(this).text().toLowerCase().includes(term)); });});
</script>
</body></html>
```


##### 64. [3–5 years] Insert 1000 list items efficiently

**ANS :**

Console: 1000. Build one HTML string and append it once, instead of 1000 appends.

```html
<!doctype html>
<html><head><meta charset="utf-8"><title>Practice</title></head><body>
<ul id="list"></ul>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script>
const $list=$('#list');                 // cache the selector once
const items=[];
for(let i=1;i<=1000;i++) items.push('<li>Item '+i+'</li>');
$list.append(items.join(''));           // one DOM insert
console.log($list.children().length);
</script>
</body></html>
```


##### 65. [5–6 years] Update many elements while the list is detached from the page

**ANS :**

Console: ABC. Changes made to a detached element do not cause reflows; re-inserting it causes one.

```html
<!doctype html>
<html><head><meta charset="utf-8"><title>Practice</title></head><body>
<ul id="list"><li>a</li><li>b</li><li>c</li></ul>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script>
const $list=$('#list');
const $parent=$list.parent();
$list.detach();                                        // take it off the page
$list.children().each(function(){ $(this).text($(this).text().toUpperCase()).addClass('done'); });
$parent.append($list);                                 // put it back once
console.log($list.text());
</script>
</body></html>
```


##### 66. [3–5 years] Merge objects with $.extend() (shallow and deep)

**ANS :**

Console: {w: 200} then {w: 200, h: 50}. Shallow merge replaces the nested object; deep merge (`true`) merges inside it.

```html
<!doctype html>
<html><head><meta charset="utf-8"><title>Practice</title></head><body>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script>
const defaults={theme:'light',size:{w:100,h:50}};
const options={size:{w:200}};
const shallow=$.extend({},defaults,options);
const deep=$.extend(true,{},defaults,options);
console.log(shallow.size);
console.log(deep.size);
</script>
</body></html>
```


##### 67. [3–5 years] Validate a form before submitting

**ANS :**

Submit empty → "Enter a valid email". Submit a@example.com → console: Valid.

```html
<!doctype html>
<html><head><meta charset="utf-8"><title>Practice</title></head><body>
<form id="form"><input name="email"> <span id="error"></span><button>Submit</button></form>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script>
$('#form').on('submit',function(e){
  e.preventDefault();
  const email=$.trim($('input[name=email]').val());
  if(!/^\S+@\S+\.\S+$/.test(email)){ $('#error').text('Enter a valid email'); return; }
  $('#error').text('');
  console.log('Valid');
});
</script>
</body></html>
```


##### 68. [3–5 years] Read and write HTML5 data attributes

**ANS :**

Console: 42 99 then 120 "99". `.data()` reads `data-product-id` as `productId` and converts numbers; writing with `.data()` does not change the HTML attribute.

```html
<!doctype html>
<html><head><meta charset="utf-8"><title>Practice</title></head><body>
<button id="buy" data-product-id="42" data-price="99">Buy</button>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script>
const $buy=$('#buy');
console.log($buy.data('productId'), $buy.data('price'));
$buy.data('price',120);
console.log($buy.data('price'), $buy.attr('data-price'));
</script>
</body></html>
```


##### 69. [3–5 years] Add, remove and toggle CSS classes

**ANS :**

Console: true. Click Toggle → the text switches between green and black.

```html
<!doctype html>
<html><head><meta charset="utf-8"><title>Practice</title>
<style>.active{color:green}.hidden{display:none}</style></head><body>
<p id="msg" class="hidden">Saved</p><button id="toggle">Toggle</button>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script>
$('#msg').removeClass('hidden').addClass('active');
console.log($('#msg').hasClass('active'));
$('#toggle').on('click',()=>$('#msg').toggleClass('active'));
</script>
</body></html>
```


##### 70. [3–5 years] Animate an element without queuing animations on fast clicks

**ANS :**

Click Move many times fast → the box moves smoothly. `.stop(true)` clears the waiting animations first.

```html
<!doctype html>
<html><head><meta charset="utf-8"><title>Practice</title></head><body>
<div id="box" style="width:50px;height:50px;background:steelblue;position:relative"></div>
<button id="move">Move</button>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script>
$('#move').on('click',()=>$('#box').stop(true).animate({left:'+=100px',opacity:0.5},400));
</script>
</body></html>
```


##### 71. [3–5 years] Keep `this` inside an event handler with $.proxy()

**ANS :**

Click → 1, 2, 3... Without `$.proxy`, `this` would be the button. (`$.proxy` is deprecated since jQuery 3.3; newer code uses `.bind()`.)

```html
<!doctype html>
<html><head><meta charset="utf-8"><title>Practice</title></head><body>
<button id="btn">Click</button>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script>
const counter={count:0, inc:function(){ this.count++; console.log(this.count); }};
$('#btn').on('click',$.proxy(counter.inc,counter));
</script>
</body></html>
```


##### 72. [5–6 years] Make an element draggable with mouse events

**ANS :**

Drag the red box with the mouse.

```html
<!doctype html>
<html><head><meta charset="utf-8"><title>Practice</title></head><body>
<div id="box" style="width:80px;height:80px;background:tomato;position:absolute;left:20px;top:20px;cursor:move"></div>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script>
$('#box').on('mousedown',function(e){
  e.preventDefault();
  const pos=$(this).offset(), dx=e.pageX-pos.left, dy=e.pageY-pos.top;
  $(document)
    .on('mousemove.drag',ev=>$('#box').css({left:ev.pageX-dx, top:ev.pageY-dy}))
    .one('mouseup',()=>$(document).off('mousemove.drag'));
});
</script>
</body></html>
```


##### 73. [5–6 years] Create a basic jQuery plugin

**ANS :**

Both notes get a green background and padding. `return this` keeps chaining working.

```html
<!doctype html>
<html><head><meta charset="utf-8"><title>Practice</title></head><body>
<p class="note">One</p><p class="note">Two</p>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script>
$.fn.highlight=function(color){
  return this.css('background',color||'yellow');
};
$('.note').highlight('lightgreen').css('padding','4px');
</script>
</body></html>
```


##### 74. [5–6 years] Cache an AJAX response so repeat clicks don't send the request again

**ANS :**

Click Load twice → the network tab shows one request. Requires internet and external demo API availability.

```html
<!doctype html>
<html><head><meta charset="utf-8"><title>Practice</title></head><body>
<button id="load">Load</button><pre id="result"></pre>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script>
const cache={};
function getUser(id){
  if(!cache[id]) cache[id]=$.getJSON('https://jsonplaceholder.typicode.com/users/'+id); // store the promise
  return cache[id];
}
$('#load').on('click',()=>getUser(1).done(data=>$('#result').text(data.name)));
// To force fresh data instead: $.ajax({url, cache:false}) adds a timestamp to the URL
</script>
</body></html>
```


---

## ⚪ ADDITIONAL — Machine coding

##### 75. [5–6 years] Build a small in-memory task manager with add, complete and filter operations

**ANS :**

Integrated exercise; extend with edit/delete and tests as a follow-up.

```javascript
class Tasks {
  constructor(){this.items=[];this.next=1;}
  add(name){if(typeof name!=='string'||!name.trim()) throw new Error('Name required'); const task={id:this.next++,name:name.trim(),done:false};this.items.push(task);return {...task};}
  complete(id){const task=this.items.find(t=>t.id===id);if(!task)return false;task.done=true;return true;}
  list(done){return this.items.filter(t=>done===undefined||t.done===done).map(t=>({...t}));}
}
const tasks=new Tasks();tasks.add('Learn Node');tasks.add('Practise JS');tasks.complete(1);console.log(tasks.list(false)); // task 2 only
```

