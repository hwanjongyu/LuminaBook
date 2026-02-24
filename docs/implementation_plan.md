# LuminaBook Implementation Plan

## 1. Project Overview
LuminaBook is a desktop-first EPUB library manager and reader built using Flutter. It aims to provide a premium, visually rich "Physical Bookshelf" experience for local book collections.

## 2. Technical Stack
- **Framework:** Flutter (Desktop - Windows, macOS, Linux)
- **State Management:** `flutter_riverpod` (v2+)
- **Local Database:** `Isar` (High-performance NoSQL)
- **EPUB Parsing:** `epubx` (Metadata extraction) & `epub_view` (Rendering)
- **Local Storage:** `path_provider`
- **Native Integration:** `window_manager` (Title bar/Window controls)

## 3. Architecture: Clean Feature-First
We will follow a feature-based structure to ensure scalability:
```text
lib/
├── core/               # Shared utilities, theme, constants
├── features/
│   ├── library/        # Bookshelf, Folder Sync, Metadata
│   ├── reader/         # Text rendering, themes, progress
│   ├── search/         # Filtering and global search
│   └── settings/       # Path management, UI preferences
├── main.dart
```

## 4. Phase 1: MVP & Infrastructure
### 4.1. Project Initialization
- [ ] Initialize Flutter project.
- [ ] Setup `pubspec.yaml` with core dependencies.
- [ ] Configure `window_manager` for native desktop feel.

### 4.2. Data Layer & Models
- [ ] Define Isar schemas: `Book`, `Series`, `Author`, `Genre`.
- [ ] Implement `LibraryDatabase` service for CRUD operations.

### 4.3. Library Sync Engine (Core Logic)
- [ ] Implement recursive file scanner for `.epub` files.
- [ ] Metadata extraction logic using `epubx` (Title, Author, Cover).
- [ ] Image storage management (storing extracted covers in app data).

## 5. Phase 2: Bookshelf UI
### 5.1. The Bookshelf Grid
- [ ] Responsive grid layout for book covers.
- [ ] Hover effects and "Premium" card design.
- [ ] Sidebar navigation (All Books, Favorites, Recent).

### 5.2. Series Grouping
- [ ] Logic to identify series from metadata.
- [ ] "Stack" visual component for series.

## 6. Phase 3: Reading Experience
### 6.1. Reader View
- [ ] Integration of `epub_view`.
- [ ] Persistent "Last Read Position" logic.
- [ ] Theme switching (Sepia, Dark, Light) within the reader.

## 7. Phase 4: Search & Polish
- [ ] Global search across all fields.
- [ ] Hero animations for opening books.
- [ ] Right-click context menus for library management.

---

## Next Steps for AI Assistant:
1. Initialize the Flutter project: `flutter create --platforms=windows,macos,linux .`
2. Configure dependencies in `pubspec.yaml`.
3. Create the folder structure and core theme.
