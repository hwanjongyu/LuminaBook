import 'dart:io';
import 'package:isar/isar.dart';
import 'package:lumina_book/features/library/models/book.dart';
import 'package:lumina_book/features/library/models/library_path.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'database_service.g.dart';

@riverpod
class DatabaseService extends _$DatabaseService {
  late Isar _isar;

  @override
  Future<Isar> build() async {
    final dir = await getApplicationDocumentsDirectory();
    final instance = Isar.getInstance();
    if (instance != null && instance.isOpen) {
      _isar = instance;
      return _isar;
    }
    _isar = await Isar.open(
      [BookSchema, LibraryPathSchema],
      directory: dir.path,
      inspector: true,
    );
    return _isar;
  }

  Isar get isar => _isar;

  // Convenience methods
  Future<void> saveBook(Book book) async {
    await _isar.writeTxn(() async {
      await _isar.books.put(book);
    });
  }

  Future<List<Book>> getAllBooks() async {
    return await _isar.books.where().findAll();
  }

  Future<void> clearAllData() async {
    await _isar.writeTxn(() async {
      await _isar.books.clear();
      await _isar.libraryPaths.clear();
    });

    // Clean up cover images directory
    try {
      final appSupportDir = await getApplicationSupportDirectory();
      final coverDir = Directory(p.join(appSupportDir.path, 'covers'));
      if (await coverDir.exists()) {
        await coverDir.delete(recursive: true);
      }
    } catch (e) {
      // ignore
    }
  }
}
