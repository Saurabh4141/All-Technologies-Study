# Node.js Interview Questions

## 1. Technical Theory Questions

1. Explain the architecture of Node.js and how it works internally.
2. What is libuv in Node.js? What is its role and how does it work?
3. Is Node.js single-threaded or multithreaded? How does it handle multiple requests concurrently?
4. How many threads does Node.js use? What is the default libuv thread pool size, and can it be changed?
5. How does the Node.js event loop work? Explain its phases and execution sequence, including synchronous code, nextTick, Promise microtasks, timers and I/O callbacks.
6. What are worker threads in Node.js? When should you use them?
7. What are child processes in Node.js? How do they work?
8. What is the difference between worker threads and child processes?
9. What is the difference between `exec()` and `spawn()` in Node.js? When should you use each?
10. What is `process.nextTick()` in Node.js? When does its callback execute?
11. What is EventEmitter in Node.js? How do `on()`, `once()`, `emit()` and `off()` work?
12. What are the `fs`, `path`, and `process` modules in Node.js? Explain their commonly used methods with practical examples.
13. How do you handle performance issues and improve the performance of a Node.js application?
14. What is Redis? How is it used in Node.js applications to improve performance?

## 2. Coding Questions

### Q1. Predict the output of the following program and explain its execution sequence.

```js
console.log('1. Start');

process.nextTick(() => {
    console.log('2. Next Tick');
});

console.log('3. End');
```

### Q2. Write a JavaScript program to swap two variables using different methods.

- Using a temporary variable.
- Without using a temporary variable.
- Using array destructuring.

### Q3. Write a Node.js program using EventEmitter.

Create an EventEmitter object, register a listener for a custom `greet` event, and emit the event to print `Hello! Welcome to Node.js`.

### Q4. Write a Node.js program that reads a single-line JSON string from standard input and prints the value of its `name` property.

Use the `readline` module and handle invalid JSON.

**Sample input:**

```json
{"name":"Saurabh"}
```

**Expected output:**

```text
Saurabh
```

### Q5. Implement a singly linked list in JavaScript without using a built-in linked list library.

Implement the following operations:

- `add(data)` — Insert a node at the end.
- `update(oldValue, newValue)` — Update the first matching node.
- `delete(value)` — Delete the first matching node.
- `remove(value)` — Provide an alias for delete.
- `search(value)` — Check whether a value exists.
- `display()` — Display all nodes in sequence.

Handle an empty list, deletion of the head node, and values that do not exist.
