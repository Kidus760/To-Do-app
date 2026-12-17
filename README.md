# My Tasks — Flutter To-Do App

A minimal two-screen To-Do application built with Flutter, Dart, `flutter_riverpod`, and `go_router`, following the folder structure and conventions of `bits-ride-demo`.

## Features

- **Todo List (`/`)**
  - Displays all todos with title, optional note preview, optional due date, completion checkbox, and delete button.
  - Shows an empty state with an **"Add your first todo"** action when no todos exist, plus a `+` floating action button.
  - Marking a todo done crosses out its title and updates the `"X of Y done"` counter.
  - Deleting a todo shows a `SnackBar` with an **Undo** action to restore it.
- **Todo Detail (`/todo/new` & `/todo/:id`)**
  - Create or edit a todo with a required `Title`, optional `Note`, and optional `Due date` (`showDatePicker`).
  - **Save** stays disabled while the title is empty.
  - Existing todos include a **Delete** button (with Undo support).
  - Navigating to an unknown ID (e.g. `/todo/999`) displays **"Todo not found"**.

## Project Structure

```text
lib/
├── main.dart
├── app/
│   ├── router.dart
│   └── theme.dart
├── domain/
│   └── models.dart
└── features/
    └── todos/
        └── presentation/
            ├── todos_providers.dart
            ├── todo_list_screen.dart
            ├── todo_detail_screen.dart
            └── widgets/
                └── todo_card.dart
```

## Setup & Run

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Note on Local Persistence (`shared_preferences`)

This version intentionally keeps tasks **in memory only** using Riverpod (`TodosNotifier`) so restarting the app clears all tasks.

To persist tasks across restarts in a future version:
- **`shared_preferences`** is a lightweight Flutter plugin for storing simple key-value pairs (such as strings, booleans, and integers) on the device.
- **Saving tasks:** Whenever `TodosNotifier` adds, edits, toggles, or deletes a task, the `List<Todo>` can be converted to JSON (`jsonEncode`) and saved under a key like `'todos'`.
- **Loading on startup:** When the app starts (for example in `TodosNotifier.build()` or an async initializer), the saved JSON string can be read via `SharedPreferences.getInstance()` and decoded (`jsonDecode`) back into `List<Todo>`.

## AI Usage & Justification

- **How AI was used:** An AI coding assistant (Antigravity) was used as a guided pair-programmer to align the folder layout with `bits-ride-demo`, draft the Riverpod `Notifier` and `GoRouter` route setup (`/`, `/todo/new`, `/todo/:id`), generate UI widget boilerplate (`TodoCard`, `TodoDetailScreen`), and write widget tests.
- **Why it is justified:** Rather than generating the whole project as a black box, development was split into small phases (`models` → `providers` → `theme & router` → `screens` → `tests`). Each file was reviewed and refined step-by-step to keep the code beginner-readable, avoid overengineering, and focus study time on understanding Riverpod immutable state, GoRouter navigation, and subtle Material animations.
- **Verification:** All behavior was checked with `flutter analyze`, end-to-end widget tests (`flutter test`), and manual testing of add, mark done, delete with Undo, edit, and wrong-ID handling.
