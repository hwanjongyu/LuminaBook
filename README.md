# LuminaBook 📚

**LuminaBook** is a desktop-first EPUB library manager and reader built with Flutter. It provides a visually focused bookshelf UI, fast local library scanning, and a native EPUB reading experience.

---

## 🖼️ Screenshots

| Library View | Settings & Scanning |
| :---: | :---: |
| ![Library View](docs/screenshots/screenshot-1.png) | ![Settings & Scanning](docs/screenshots/screenshot-2.png) |

- **Library View:** A responsive bookshelf grid with cover cards, read/unread filters, and a search bar.
- **Settings View:** Showing `Add Library Folder`, theme mode controls, and a background library scanning progress indicator.

---

## ✨ Key Features

- **Recursive Scanning:** Automatically find and extract metadata (Title, Author, Series, Cover) from `.epub` files.
- **Premium Grid UI:** Responsive book cover grid with smooth hover animations and adaptive scaling.
- **Hero Transitions:** Seamless animations when opening books, from the shelf to a detailed book overlay.
- **Advanced Organization:** Grouping by Series, Authors, and Genres; global search and filtering.
- **Native EPUB Reader:** Clean reading interface with saved positions, bookmarks, and table of contents.
- **High Performance:** Local fast database using `Isar` for performant queries.

---

## 🛠️ Tech Stack

- **Framework:** Flutter (Desktop)
- **State Management:** Riverpod (with Generator)
- **Database:** Isar (High-performance NoSQL)
- **EPUB Handling:** `epubx` & `epub_view` (EPUB parsing & rendering)
- **Styling:** FlexColorScheme, Google Fonts
- **Window Management:** `window_manager`

---

## 🚀 Quick Start (Development)

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.11.0 or higher)
- Platform-specific build tools (Linux: `build-essential`, `cmake`; macOS: Xcode; Windows: Visual Studio tools).

### Setup
1. Clone the repository:
   ```bash
   git clone https://github.com/hwanjongyu/LuminaBook.git
   cd LuminaBook
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run the application:
   ```bash
   flutter run
   ```

### Code Generation
To regenerate the Isar schemas and Riverpod providers:
```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## 📁 Codebase Structure

- **Main entry:** `lib/main.dart`
- **Database:** `lib/core/database/database_service.dart` (Isar schemas)
- **Theme:** `lib/core/theme/app_theme.dart`
- **Library Feature:** `lib/features/library/` (UI, providers, widgets)

---

## 📂 Adding Your Library

1. Open the app **Settings** and click **Add Library Folder**.
2. Choose a local folder containing `.epub` files.
3. The app scans recursively and imports metadata. Scanning progress is shown in the sidebar.
4. Imported books appear immediately in your shelf.

---

## 🤝 Contributing

Contributions are welcome! Typical workflow:

```bash
git checkout -b feat/your-feature
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
```

---

## 📄 License
This project is licensed under the MIT License. See the `LICENSE` file for details.
