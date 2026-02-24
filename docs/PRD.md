# Product Requirements Document (PRD): **LuminaBook**

## 1. Executive Summary

**LuminaBook** is a cross-platform desktop application designed to manage and read local EPUB files. It focuses on a highly visual "Bookshelf" experience, providing automated organization and a seamless built-in reading experience with a premium desktop feel.

---

## 2. Target Audience

* **Avid Readers:** Users with large local EPUB collections.
* **Collectors:** Users who value visual organization (cover art, series grouping).
* **Privacy-Conscious Users:** Users who prefer local file management over cloud silos.

---

## 3. Core Features

### 3.1 Library Management
* **Folder Monitoring:** Designated local folders are scanned recursively for EPUBs.
* **Automated Metadata:** Extraction of Title, Author, Genre, Series, and Cover Art.
* **Dynamic Views:** Flat grid of all books or grouped navigation (Series, Author, Genre).
* **Visual Polish:** High-quality covers with hover scaling, shadow effects, and read progress indicators.

### 3.2 EPUB Reader
* **Native Rendering:** Clean interface via `epub_view`.
* **Session Persistence:** Remembers last read position and total reading time.
* **Personalization:** Support for Light, Sepia, and Dark themes with adjustable font sizes.
* **Navigation:** Table of Contents and a robust Bookmarking system.

### 3.3 Desktop Integration
* **Native Feel:** Custom window controls and native title bars.
* **Context Menus:** Right-click support for file operations (Open in Folder, Remove).
* **Responsive Design:** Adaptive grid that handles window resizing smoothly.

---

## 4. Technical Stack

* **Framework:** Flutter (Desktop)
* **Database:** Isar (Local metadata caching)
* **Navigation:** go_router (Declarative routing)
* **State Management:** Riverpod (Functional and reactive state)
* **Persistence:** SharedPreferences (App settings)
* **Testing:** flutter_test & Mockito

---

## 5. Implementation Status

### ✅ Completed
* Modern modular architecture (feature-first).
* Core scanning engine and metadata parser.
* Full Bookshelf UI with animations and grouping.
* Reader with themes, bookmarks, and auto-save.
* Persistent app settings and navigation.

### 🔜 Planned
* Resource cleanup (automatic cover deletion).
* Localization (i18n).
* Multi-platform installers.

---

## 6. Success Metrics

* **Performance:** Smooth 60FPS scrolling with 500+ books.
* **UX:** Transition from "App Launch" to "Reading" in under 3 clicks.
* **Robustness:** 100% persistence of reading progress and user settings.
