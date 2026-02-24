# LuminaBook Implementation Plan

## 1. Project Overview
LuminaBook is a desktop-first EPUB library manager and reader built using Flutter. It aims to provide a premium, visually rich "Physical Bookshelf" experience for local book collections.

## 2. Technical Stack
- **Framework:** Flutter (Desktop - Windows, macOS, Linux)
- **State Management:** `flutter_riverpod` (v2+) with Riverpod Generator
- **Navigation:** `go_router` (Declarative routing)
- **Local Database:** `Isar` (High-performance NoSQL)
- **EPUB Parsing:** `epubx` (Metadata extraction) & `epub_view` (Rendering)
- **Local Storage:** `path_provider` & `shared_preferences` (Persistence)
- **Native Integration:** `window_manager` (Title bar/Window controls)

## 3. Architecture: Clean Feature-First (Modernized)
We follow a feature-based structure to ensure scalability and separation of concerns:
```text
lib/
├── core/               # Shared utilities, theme, database, navigation (router)
├── features/
│   ├── home/           # Main layout, sidebar, shell routing
│   ├── library/        # Bookshelf, Folder Sync, Metadata models
│   ├── reader/         # Reader screen, session logic, bookmarks
│   ├── stats/          # Reading analytics and statistics
│   └── settings/       # Path management, persistent preferences
├── main.dart           # Slim entry point
```

## 4. Phase 1: MVP & Infrastructure
- [x] Initialize Flutter project.
- [x] Setup `pubspec.yaml` with core dependencies.
- [x] Configure `window_manager` for native desktop feel.
- [x] Define Isar schemas: `Book`, `LibraryPath`.
- [x] Implement recursive file scanner for `.epub` files.
- [x] Metadata extraction logic using `epubx`.

## 5. Phase 2: Advanced Organization & UI
- [x] Responsive grid layout for book covers with hover effects.
- [x] Sidebar navigation (All Books, Series, Authors, Genres).
- [x] Grouping logic for Authors and Genres.
- [x] "Series" visual stacks and detail views.

## 6. Phase 3: Reading Experience & Polish
- [x] Integration of `epub_view` with theme support.
- [x] Persistent "Last Read Position" logic (Session-based).
- [x] Reader bookmarks system.
- [x] Hero animations for opening books.
- [x] Right-click desktop context menus for file management.

## 7. Phase 4: Refactoring & Technical Debt (Completed)
- [x] **Modularization:** Split `main.dart` into feature-specific files.
- [x] **Logic Separation:** Decoupled business logic (ReaderNotifier) from UI.
- [x] **Testing:** Established unit testing framework for core services.
- [x] **Declarative Routing:** Implemented `go_router` with `StatefulShellRoute`.
- [x] **Persistence:** Implemented `SharedPreferences` for app settings.

---

## Next Steps:
1. **Resource Cleanup:** Implement logic to delete cover images when a book is removed.
2. **Localization:** Add `intl` support for multi-language UI.
3. **Advanced Reader:** Support for highlights and annotations.
4. **Packaging:** Create production installers (.deb, .msi, .dmg).
