
# GCD Demo Screens Explanation

Guide for demonstrating concurrency in iOS.

---

## Overview

**Problem:** The UI must remain responsive (main thread), while heavy tasks may block it.

**Goals of concurrency**
- avoid blocking the main thread
- speed up execution (parallelism)
- manage dependencies between tasks
- update UI only from the main thread

**Theory — key terms**

**Concurrency** — tasks are interleaved in time and may switch execution. They are not necessarily executed simultaneously.

**Parallelism** — tasks truly execute at the same time on different CPU cores.

**Thread** — an OS execution thread. In iOS we rarely create threads manually; instead we use queues.

**Queue** — an abstraction representing where work is scheduled. The system decides which thread executes it.

**Main thread** — the only thread that can update UIKit/SwiftUI. Any UI work must run on the main thread.

---

# GCD

## 1. Serial vs Concurrent

**Theory**

GCD is a low‑level concurrency mechanism.  
You submit blocks of work to a queue, and the system distributes them across threads.

The key idea is to think in **queues**, not threads.

The **main queue** is a **serial queue** used for UI work. Everything that touches UIKit must execute on it.

**What this demonstrates**

The difference between **serial** and **concurrent** queues.

**Serial queue**
Tasks execute strictly one at a time in submission order.

Task 1 → Task 2 → Task 3 → Task 4 → Task 5

**Concurrent queue**
Tasks may execute simultaneously on different threads. Completion order is unpredictable.

**Demo steps**
1. Press “Serial Queue” — 5 indicators fill sequentially.
2. Press “Concurrent Queue” — all 5 tasks start immediately and complete in random order.

**Key code**

DispatchQueue(label: "queue")
DispatchQueue(label: "queue", attributes: .concurrent)

**Real‑world use cases**

Serial
- logging queue where order matters
- serializing access to a shared resource
- processing a single request pipeline

Concurrent
- loading avatar images
- running multiple API requests in parallel
- rendering previews in a gallery

---

## 2. sync vs async

**Theory**

**async** — does not block the current thread and returns immediately.

**sync** — blocks the current thread until the task finishes.

Calling `DispatchQueue.main.sync` from the main thread almost always causes a **deadlock**.

**What this demonstrates**

UI blocking when using sync versus responsiveness when using async.

Example

DispatchQueue.global().sync {
    sleep(2.5)
}

If called from the main thread, the UI freezes.

**Demo**
1. Press async — scrolling still works.
2. Press sync — UI freezes for about 2.5 seconds.
3. Press Deadlock — demonstration of DispatchQueue.main.sync from main thread.

**Important**
Never call sync on the main queue from the main thread.

---

## 3. DispatchGroup

**Theory**

Sometimes we need to wait until several asynchronous tasks finish.

DispatchGroup allows tracking completion of multiple tasks.

Pattern

group.enter()
group.leave()
group.notify(queue: .main)

`notify` executes when all tasks are complete.

**Demo**
1. Tap “Load 4 images”.
2. Images load in parallel.
3. Progress updates as each completes.
4. When all images finish loading — “All Loaded” appears.

**Real‑world use cases**
- loading images for a collage or gallery
- multiple API requests (profile + settings + content)
- exporting several files
- downloading offline resources

---

## 4. DispatchSemaphore

**Theory**

A semaphore limits the number of tasks executing simultaneously.

wait() decreases the counter and blocks if it reaches zero.  
signal() increases the counter.

Example: value = 2 → only two tasks run at the same time.

Semaphores can easily cause deadlocks, so modern Swift often prefers structured concurrency.

**Demo**
1. Set slider “Max concurrent: 2”
2. Run 8 tasks
3. Active tasks never exceed 2

**Use cases**
- limiting simultaneous network requests
- image processing worker limits
- API rate limiting
- database connection pools

---

## 5. DispatchWorkItem + Cancel

**Theory**

A DispatchWorkItem wraps a cancellable task.

Important: `cancel()` does not stop a thread. It only sets a flag.

The code must periodically check `isCancelled`.

**Demo**
1. Tap Start
2. Progress begins
3. Tap Cancel
4. Task stops

**Use cases**
- cancelling search when user types again
- debounce tasks
- canceling background work when leaving a screen
- canceling image preloading

---

## 6. Barrier Cache

**Theory**

Barrier tasks ensure exclusive writes in concurrent queues.

queue.async(flags: .barrier)

Reads run concurrently while writes execute exclusively.

**Use cases**
- in‑memory image caches
- API response caches
- configuration caches
- decoded model caches

---

# OperationQueue

## 7. Dependencies Pipeline

OperationQueue builds a graph of operations.

States:
ready → executing → finished

Example dependency

op2.addDependency(op1)

Pipeline example

Download → Decode → Persist → Update UI

---

## 8. maxConcurrentOperationCount

Controls how many operations run simultaneously.

queue.maxConcurrentOperationCount = 2

Use cases
- loading avatars
- batch image processing
- analytics batching
- export queues

---

## 9. Operation Cancel

Operations support cooperative cancellation.

operation.cancel()

The operation must check `isCancelled`.

---

# Swift Async / Await

## 10. Task + await

Structured concurrency allows asynchronous code to look sequential.

Task { }
await

`await` is a suspension point — the thread is not blocked.

UI updates must happen on `@MainActor`.

---

## 11. TaskGroup

Structured concurrency for parallel tasks.

async let  
withTaskGroup

Safer alternative to DispatchGroup.

---

## 12. Actors

Actors protect shared mutable state.

Only one execution context can access actor state at a time.

actor Counter {}

`@MainActor` ensures execution on the main actor for UI.

---

## 13. Continuations

Bridge callback‑based APIs into async/await.

withCheckedContinuation
withCheckedThrowingContinuation

Used to wrap legacy completion‑handler APIs.

Important: continuation must resume exactly once.

