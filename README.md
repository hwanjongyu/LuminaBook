# LuminaBook 📚

**LuminaBook** is a premium, desktop-first EPUB library manager and reader built with Flutter. It provides a visually rich, "physical bookshelf" experience for local book collections with modern architecture and high-performance local storage.

---

## 🖼️ Screenshots

| Library View | Settings & Scanning |
| :---: | :---: |
| ![Library View](docs/screenshots/screenshot-1.png) | ![Settings & Scanning](docs/screenshots/screenshot-2.png) |

---

## ✨ Features

- **Recursive Scanning:** Fast extraction of Title, Author, Series, and Cover art from local folders.
- **Premium Bookshelf:** Responsive grid with smooth hover animations, Hero transitions, and visual read progress.
- **Advanced Organization:** Automatically group and browse your collection by **Series**, **Author**, or **Genre**.
- **Modern Reader:** Native EPUB rendering with themes (Light, Sepia, Dark), adjustable font sizes, bookmarks, and auto-save.
- **Reading Analytics:** Track total reading time and progress across your entire library.
- **Desktop First:** Native window controls, right-click context menus, and folder monitoring.

---

## 🛠️ Tech Stack

- **Framework:** Flutter (Desktop)
- **Architecture:** Feature-First Modular Structure
- **Navigation:** `go_router` (Declarative Routing)
- **State Management:** `Riverpod` (with Generator)
- **Database:** `Isar` (NoSQL)
- **Persistence:** `SharedPreferences`
- **Testing:** `flutter_test` & `Mockito`

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.11.0+)
- Platform-specific build tools (C++, CMake, Xcode, or Visual Studio).

### Installation
```bash
git clone https://github.com/hwanjongyu/LuminaBook.git
cd LuminaBook
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

---

## 📂 Codebase Structure

- `lib/core/`: Shared database, theme, and `go_router` navigation.
- `lib/features/home/`: Main layout, sidebar, and shell routing logic.
- `lib/features/library/`: Bookshelf UI, scanning engine, and metadata models.
- `lib/features/reader/`: EPUB rendering, reading session management, and bookmarks.
- `lib/features/settings/`: Persistent app preferences and folder management.
- `lib/features/stats/`: Reading statistics and analytics.

---

## 📄 License
Licensed under the [MIT License](LICENSE).
