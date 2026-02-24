import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';
import 'package:lumina_book/core/database/database_service.dart';
import 'package:lumina_book/features/library/models/book.dart';
import 'package:lumina_book/features/library/models/library_path.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'library_provider.g.dart';

@riverpod
class Library extends _$Library {
  @override
  Future<List<Book>> build() async {
    final databaseService = await ref.watch(databaseServiceProvider.future);
    
    // In our database_service.dart, build returns Future<Isar>
    // So watching databaseServiceProvider.future gives us the Isar instance.
    
    final books = await databaseService.books.where().findAll();
    return books;
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final databaseService = await ref.read(databaseServiceProvider.future);
      return await databaseService.books.where().findAll();
    });
  }

  Future<void> _deleteCoverFile(String? coverPath) async {
    if (coverPath == null) return;
    try {
      final file = File(coverPath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint('Error deleting cover file: $e');
    }
  }

  Future<void> updateBookProgress(Book book, {double? progress, String? lastLocation, int? timeDelta}) async {
    final databaseService = await ref.read(databaseServiceProvider.future);
    await databaseService.writeTxn(() async {
      final existingBook = await databaseService.books.get(book.id);
      if (existingBook != null) {
        if (progress != null) existingBook.progress = progress;
        if (lastLocation != null) existingBook.lastLocation = lastLocation;
        if (timeDelta != null) {
          existingBook.readingTime += timeDelta;
        }
        existingBook.lastRead = DateTime.now();
        await databaseService.books.put(existingBook);
      }
    });
    // Optional: refresh local state if needed
  }

  Future<void> toggleReadStatus(Book book) async {
    final databaseService = await ref.read(databaseServiceProvider.future);
    await databaseService.writeTxn(() async {
      final existingBook = await databaseService.books.get(book.id);
      if (existingBook != null) {
        existingBook.isRead = !existingBook.isRead;
        await databaseService.books.put(existingBook);
      }
    });
    refresh();
  }

  Future<void> toggleBookmark(Book book, String cfi) async {
    final databaseService = await ref.read(databaseServiceProvider.future);
    await databaseService.writeTxn(() async {
      final existingBook = await databaseService.books.get(book.id);
      if (existingBook != null) {
        final bookmarks = List<String>.from(existingBook.bookmarks);
        if (bookmarks.contains(cfi)) {
          bookmarks.remove(cfi);
        } else {
          bookmarks.add(cfi);
        }
        existingBook.bookmarks = bookmarks;
        await databaseService.books.put(existingBook);
      }
    });
    refresh();
  }

  Future<void> updateBook(Book updatedBook) async {
    final databaseService = await ref.read(databaseServiceProvider.future);
    await databaseService.writeTxn(() async {
      await databaseService.books.put(updatedBook);
    });
    refresh();
  }

  Future<void> removeBook(int id) async {
    final databaseService = await ref.read(databaseServiceProvider.future);
    
    // Get book before deleting to find cover path
    final book = await databaseService.books.get(id);
    final coverPath = book?.coverPath;

    await databaseService.writeTxn(() async {
      await databaseService.books.delete(id);
    });

    // Clean up physical file
    if (coverPath != null) {
      await _deleteCoverFile(coverPath);
    }

    refresh();
  }
}

@riverpod
Future<Map<String, List<Book>>> seriesGroups(SeriesGroupsRef ref) async {
  final booksAsync = ref.watch(libraryProvider);
  return booksAsync.maybeWhen(
    data: (books) {
      final groups = <String, List<Book>>{};
      for (final book in books) {
        if (book.series != null && book.series!.isNotEmpty) {
          groups.putIfAbsent(book.series!, () => []).add(book);
        }
      }
      // Sort books within series by seriesIndex
      for (final series in groups.keys) {
        groups[series]!.sort((a, b) => (a.seriesIndex ?? 0).compareTo(b.seriesIndex ?? 0));
      }
      return groups;
    },
    orElse: () => {},
  );
}

@riverpod
Future<Map<String, List<Book>>> authorGroups(AuthorGroupsRef ref) async {
  final booksAsync = ref.watch(libraryProvider);
  return booksAsync.maybeWhen(
    data: (books) {
      final groups = <String, List<Book>>{};
      for (final book in books) {
        final author = book.author ?? 'Unknown Author';
        groups.putIfAbsent(author, () => []).add(book);
      }
      return groups;
    },
    orElse: () => {},
  );
}

@riverpod
Future<Map<String, List<Book>>> genreGroups(GenreGroupsRef ref) async {
  final booksAsync = ref.watch(libraryProvider);
  return booksAsync.maybeWhen(
    data: (books) {
      final groups = <String, List<Book>>{};
      for (final book in books) {
        final genre = book.genre ?? 'Uncategorized';
        groups.putIfAbsent(genre, () => []).add(book);
      }
      return groups;
    },
    orElse: () => {},
  );
}

@riverpod
Future<List<Book>> recentBooks(RecentBooksRef ref) async {
  final booksAsync = ref.watch(libraryProvider);
  return booksAsync.maybeWhen(
    data: (books) {
      final filtered = books.where((b) => b.lastRead != null).toList();
      filtered.sort((a, b) => b.lastRead!.compareTo(a.lastRead!));
      return filtered.take(10).toList();
    },
    orElse: () => [],
  );
}

@riverpod
class SearchQuery extends _$SearchQuery {
  @override
  String build() => '';
  void set(String query) => state = query;
}

enum BookFilter { all, unread, read }

@riverpod
class BookFilterStatus extends _$BookFilterStatus {
  @override
  BookFilter build() => BookFilter.all;
  void set(BookFilter filter) => state = filter;
}

enum BookSortOption { title, dateAdded, progress, author }

@riverpod
class BookSortStatus extends _$BookSortStatus {
  @override
  BookSortOption build() => BookSortOption.dateAdded;
  void set(BookSortOption option) => state = option;
}

@riverpod
class GridSize extends _$GridSize {
  @override
  double build() => 200.0; // Default maxCrossAxisExtent
  void set(double size) => state = size;
}

@riverpod
Future<List<Book>> filteredBooks(FilteredBooksRef ref) async {
  final query = ref.watch(searchQueryProvider).toLowerCase();
  final filter = ref.watch(bookFilterStatusProvider);
  final sort = ref.watch(bookSortStatusProvider);
  final booksAsync = ref.watch(libraryProvider);
  
  return booksAsync.maybeWhen(
    data: (books) {
      var filtered = List<Book>.from(books);
      
      // 1. Filter by status
      if (filter == BookFilter.unread) {
        filtered = filtered.where((b) => !b.isRead).toList();
      } else if (filter == BookFilter.read) {
        filtered = filtered.where((b) => b.isRead).toList();
      }

      // 2. Filter by query
      if (query.isNotEmpty) {
        filtered = filtered.where((book) {
          final title = book.title.toLowerCase();
          final author = book.author?.toLowerCase() ?? '';
          final series = book.series?.toLowerCase() ?? '';
          return title.contains(query) || 
                 author.contains(query) || 
                 series.contains(query);
        }).toList();
      }

      // 3. Sort
      switch (sort) {
        case BookSortOption.title:
          filtered.sort((a, b) => a.title.compareTo(b.title));
          break;
        case BookSortOption.author:
          filtered.sort((a, b) => (a.author ?? '').compareTo(b.author ?? ''));
          break;
        case BookSortOption.dateAdded:
          filtered.sort((a, b) => (b.dateAdded ?? DateTime(0)).compareTo(a.dateAdded ?? DateTime(0)));
          break;
        case BookSortOption.progress:
          filtered.sort((a, b) => (b.progress ?? 0).compareTo(a.progress ?? 0));
          break;
      }
      
      return filtered;
    },
    orElse: () => [],
  );
}
@riverpod
Future<List<LibraryPath>> libraryPaths(LibraryPathsRef ref) async {
  final databaseService = await ref.watch(databaseServiceProvider.future);
  return await databaseService.libraryPaths.where().findAll();
}
