<p align="center">
  <img src="https://img.shields.io/badge/Swift-5.9+-orange?style=for-the-badge&logo=swift" alt="Swift">
  <img src="https://img.shields.io/badge/iOS-15.0+-blue?style=for-the-badge&logo=apple" alt="iOS">
  <img src="https://img.shields.io/badge/Xcode-15+-blue?style=for-the-badge&logo=xcode" alt="Xcode">
</p>

<h1 align="center">🚀 GCD & Async/Await Demo</h1>
<p align="center">
  <strong>Интерактивная демонстрация конкурентности в iOS</strong>
</p>
<p align="center">
  GCD · OperationQueue · Async/Await · Actors · Continuations
</p>

---

## 📖 О проекте

**Concurrency Demo** — образовательное iOS-приложение, которое наглядно демонстрирует все основные инструменты конкурентности в Swift: от низкоуровневого GCD до современного async/await.

Каждый экран — интерактивная демонстрация с кнопками, прогресс-барами и логами. Идеально для изучения, проведения воркшопов и онбординга новых разработчиков.

---

## 🎯 Что внутри

| Раздел | Демо | Что показывает |
|--------|------|----------------|
| **GCD** | Serial vs Concurrent | Порядок выполнения: строго по очереди vs параллельно |
| | sync vs async | Блокировка UI при sync, отзывчивость при async |
| | DispatchGroup | Ожидание завершения нескольких асинхронных задач |
| | DispatchSemaphore | Ограничение количества параллельных задач |
| | WorkItem + Cancel | Кооперативная отмена через DispatchWorkItem |
| | Barrier Cache | Thread-safe запись через barrier в concurrent queue |
| **OperationQueue** | Dependencies Pipeline | Download → Decode → Persist → Update UI |
| | maxConcurrentOperationCount | Ограничение параллельных операций |
| | Operation Cancel | Массовая отмена операций |
| **Async/Await** | Task + await | Асинхронная загрузка без блокировки UI |
| | TaskGroup | Параллельная загрузка нескольких задач |
| | Actors | Изоляция состояния через actor |
| | Continuations | Мост из callback API в async |

---

## 🛠 Требования

- **Xcode** 15+
- **iOS** 15.0+
- **Swift** 5.9+

---

## ⚡️ Быстрый старт

```bash
git clone https://github.com/your-username/GCD-AsyncAwait_demo.git
cd GCD-AsyncAwait_demo
open GCD/GCD.xcodeproj
```

Запусти проект в симуляторе или на устройстве (⌘R).

---

## 📁 Структура проекта

```
GCD/
├── GCD/
│   ├── Screens/
│   │   ├── GCD/           # SerialConcurrent, SyncAsync, DispatchGroup, Semaphore, WorkItem, Barrier
│   │   ├── OperationQueue/ # Dependencies, MaxConcurrent, Cancel
│   │   └── AsyncAwait/    # TaskAwait, TaskGroup, Actors, Continuations
│   ├── Components/        # LogTextView, DemoProgressView
│   └── MainMenuViewController.swift
├── GCDTests/
└── GCDUITests/
```

---

## 🧠 Когда что использовать

| Сценарий | Инструмент |
|----------|------------|
| Просто отправить работу в фон | `DispatchQueue.global().async` |
| Дождаться нескольких загрузок | DispatchGroup или **TaskGroup** ✓ |
| Ограничить параллелизм | OperationQueue.maxConcurrentOperationCount или Semaphore |
| Pipeline с этапами | OperationQueue + dependencies |
| Новый код с сетью/БД | **Async/Await** ✓ |
| Legacy API в новом коде | **Continuations** ✓ |
| Shared mutable state | **Actor** ✓ |

---

## ⚠️ Типичные ошибки

**GCD:**
- UI обновляется не на main
- `sync` на main из main = **deadlock**
- Семафоры как костыль ожидания async

**Async/Await:**
- Забыли `await` → логические гонки
- Detached задачи → потеря контроля над жизненным циклом
- Не продумали отмену в слоях

---

## 📚 Дополнительно

Подробное руководство для проведения демонстрации — [`Объяснение_экранов.md`](Объяснение_экранов.md).

---

## 📄 Лицензия

MIT
