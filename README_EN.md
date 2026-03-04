# 🚀 GCD & Async/Await Demo

<p align="center">
  <strong>Interactive demonstration of concurrency in iOS</strong>
</p>

<p align="center">
  GCD · OperationQueue · Async/Await · Actors · Continuations
</p>

---

# 📖 About the Project

**Concurrency Demo** is an educational iOS application that visually demonstrates the main concurrency tools in Swift — from low-level **Grand Central Dispatch (GCD)** to modern **async/await**.

Each screen is an **interactive demo** with buttons, progress bars, and logs.

This project is ideal for:

- learning iOS concurrency
- workshops and technical talks
- onboarding new iOS developers

---

# 🎯 What’s Inside

| Section | Demo | What it Demonstrates |
|-------|------|----------------------|
| **GCD** | Serial vs Concurrent | Execution order: sequential vs parallel |
| | sync vs async | UI blocking with `sync`, responsiveness with `async` |
| | DispatchGroup | Waiting for completion of multiple async tasks |
| | DispatchSemaphore | Limiting the number of concurrent tasks |
| | WorkItem + Cancel | Cooperative cancellation with `DispatchWorkItem` |
| | Barrier Cache | Thread-safe writes using `.barrier` |
| **OperationQueue** | Dependencies Pipeline | Download → Decode → Persist → Update UI |
| | maxConcurrentOperationCount | Limiting parallel operations |
| | Operation Cancel | Cancelling multiple operations |
| **Async/Await** | Task + await | Async work without blocking UI |
| | TaskGroup | Parallel execution of multiple async tasks |
| | Actors | State isolation using actors |
| | Continuations | Bridging callback APIs to async |

---

# 🛠 Requirements

- **Xcode** 15+
- **iOS** 15+
- **Swift** 5.9+

---

# ⚡ Quick Start

```bash
git clone https://github.com/your-username/GCD-AsyncAwait_demo.git
cd GCD-AsyncAwait_demo
open GCD/GCD.xcodeproj
```

Run the project in the simulator or on a device:

```
⌘R
```

---

# 📁 Project Structure

```
GCD/
├── GCD/
│   ├── Screens/
│   │   ├── GCD/              # SerialConcurrent, SyncAsync, DispatchGroup, Semaphore, WorkItem, Barrier
│   │   ├── OperationQueue/   # Dependencies, MaxConcurrent, Cancel
│   │   └── AsyncAwait/       # TaskAwait, TaskGroup, Actors, Continuations
│   ├── Components/           # LogTextView, DemoProgressView
│   └── MainMenuViewController.swift
├── GCDTests/
└── GCDUITests/
```

---

# 🧠 When to Use What

| Scenario | Tool |
|--------|------|
| Run work in background | `DispatchQueue.global().async` |
| Wait for several tasks | `DispatchGroup` or **TaskGroup** |
| Limit concurrency | `OperationQueue.maxConcurrentOperationCount` or `Semaphore` |
| Pipeline with stages | `OperationQueue` + dependencies |
| New networking / DB code | **Async/Await** |
| Wrap legacy APIs | **Continuations** |
| Shared mutable state | **Actor** |

---

# ⚠️ Common Mistakes

### GCD

- Updating UI outside the **main thread**
- Calling `sync` on main queue from main thread → **deadlock**
- Using semaphores to wait for async work

### Async/Await

- Forgetting `await` → logical race conditions
- Using detached tasks → losing lifecycle control
- Not handling cancellation properly

---

# 📚 Additional Documentation

Detailed guide for the demo screens:

```
Объяснение_экранов.md
```

This file explains the theory and demo scenarios for every screen.

---

# 📄 License

MIT
