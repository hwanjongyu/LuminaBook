import 'package:isar/isar.dart';
import 'package:lumina_book/core/database/database_service.dart';
import 'package:lumina_book/features/library/models/book.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'library_provider.g.dart';

@riverpod
class Library extends _$Library {
  @override
  Future<List<Book>> build() async {
    final databaseService = await ref.watch(databaseServiceProvider.future);
    final isar = databaseService; // Wait, databaseServiceProvider.future returns the Isar instance from build()
    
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
