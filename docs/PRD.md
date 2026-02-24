# Product Requirements Document (PRD): **LuminaBook**

## 1. Executive Summary

**LuminaBook** is a cross-platform desktop application (Windows, macOS, Linux) designed to manage and read local EPUB files. It focuses on a highly visual "Bookshelf" experience, providing automated organization by metadata (Author, Genre, Series) and a seamless built-in reading experience.

---

## 2. Target Audience

* **Avid Readers:** Users with large local collections of ebooks.
* **Collectors:** Users who value visual organization (cover art, series grouping).
* **Privacy-Conscious Users:** Users who prefer local file management over cloud-based proprietary silos.

---

## 3. Core Features & Requirements

### 3.1 Library Management (The "Bookshelf")

* **Folder Monitoring:** Users can designate one or more local folders for the app to scan.
* **Metadata Extraction:** Automatically extract Title, Author, Genre, Series, and Cover Art from EPUB files.
* **View Modes:**
* **Flat View:** A simple grid of all books sorted by date added or title.
* **Grouped View:** Hierarchical navigation: **Genre > Author > Series**.


* **Visual Shelf:** Render high-quality book covers in a responsive grid that mimics a physical library shelf.

### 3.2 EPUB Reader

* **Native Rendering:** A clean, customizable reading interface.
* **Customization:** Change font size, font family (serif/sans-serif), line spacing, and themes (Light, Dark, Sepia).
* **Navigation:** Table of Contents (ToC) support and a progress slider.
* **Local State:** Remember the last read page/position for every book.

### 3.3 Search & Filter

* **Global Search:** Instant search by title, author, or series name.
* **Filtering:** Filter library by genre or read/unread status.

---

## 4. Technical Stack (Flutter Desktop)

* **Framework:** Flutter (Desktop)
* **Database:** `sqflite` (via `sqflite_common_ffi`) or `Isar` for fast, local metadata caching.
* **EPUB Parsing:** `epub_view` or `m_epub` (Dart-native EPUB parsing).
* **State Management:** `Riverpod` or `Provider` for reactive library updates.
* **File I/O:** `path_provider` and standard Dart `dart:io` for local file system access.

---

## 5. User Interface (UI) Requirements

* **Responsive Grid:** The bookshelf must adapt smoothly to window resizing.
* **Sidebar Navigation:** Quick access to "All Books," "Genres," "Authors," and "Settings."
* **Series Stacks:** Visual representation of a "Series" (e.g., a stacked card effect) that expands when clicked.
* **Desktop Integration:** Native title bars, window controls, and right-click context menus for file operations.

---

## 6. Implementation Roadmap

### Phase 1: MVP (Minimum Viable Product)

* [ ] Implement local folder picking and recursive file scanning.
* [ ] Basic EPUB metadata extraction and SQLite caching.
* [ ] Simple GridView display of book covers.
* [ ] Basic Reader view (Text only).

### Phase 2: Advanced Organization

* [ ] Implement Genre/Author/Series grouping logic.
* [ ] Add "Series" visual stacks on the shelf.
* [ ] Search and basic filtering functionality.

### Phase 3: Polishing & Performance

* [ ] Image caching for book covers to ensure 60FPS scrolling.
* [ ] Advanced Reader features (Highlights, Bookmarks).
* [ ] Multi-platform packaging (.msi, .dmg, .deb).

---

## 7. Success Metrics

* **Performance:** Ability to render 500+ books with covers without UI lag.
* **Accuracy:** >95% success rate in correctly identifying EPUB metadata.
* **Usability:** User can go from "Open App" to "Reading a Book" in under 3 clicks.
