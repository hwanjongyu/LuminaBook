import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';
import 'package:lumina_book/core/providers/preferences_provider.dart';
import 'package:lumina_book/features/library/models/book.dart';
import 'package:lumina_book/features/library/models/library_path.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'database_service.g.dart';

@riverpod
class DatabaseService extends _$DatabaseService {
  static const int _currentDbVersion = 1;
  static const String _dbVersionKey = 'db_version';

  late Isar _isar;

  @override
  Future<Isar> build() async {
    final dir = await getApplicationDocumentsDirectory();
    final instance = Isar.getInstance();
    
    if (instance != null && instance.isOpen) {
      _isar = instance;
    } else {
      _isar = await Isar.open(
        [BookSchema, LibraryPathSchema],
        directory: dir.path,
        inspector: true,
      );
    }

    // 마이그레이션 실행
    await _runMigrations();

    return _isar;
  }

  Future<void> _runMigrations() async {
    final prefs = await ref.watch(sharedPreferencesProvider.future);
    final storedVersion = prefs.getInt(_dbVersionKey) ?? 0;

    if (storedVersion < _currentDbVersion) {
      debugPrint('Running database migration from v$storedVersion to v$_currentDbVersion');
      
      // 버전에 따른 마이그레이션 로직 수행
      // if (storedVersion < 2) {
      //   await _migrateToV2();
      // }
      // if (storedVersion < 3) {
      //   await _migrateToV3();
      // }

      // 마이그레이션 완료 후 버전 업데이트
      await prefs.setInt(_dbVersionKey, _currentDbVersion);
      debugPrint('Database migration completed.');
    }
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
