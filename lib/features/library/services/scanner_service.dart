import 'dart:io';
import 'package:isar/isar.dart';
import 'package:lumina_book/core/database/database_service.dart';
import 'package:lumina_book/features/library/models/book.dart';
import 'package:lumina_book/features/library/models/library_path.dart';
import 'package:lumina_book/features/library/models/scan_progress.dart';
import 'package:lumina_book/features/library/services/metadata_service.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'scanner_service.g.dart';

@riverpod
class ScannerService extends _$ScannerService {
  @override
  ScanProgress build() {
    return const ScanProgress();
  }

  Future<void> registerPath(String folderPath) async {
    final databaseService = await ref.read(databaseServiceProvider.future);
    
    // Check if path already exists
    final existing = await databaseService.libraryPaths.where().pathEqualTo(folderPath).findFirst();
    if (existing != null) return;

    final newPath = LibraryPath()..path = folderPath;
    await databaseService.writeTxn(() async {
      await databaseService.libraryPaths.put(newPath);
    });

    // Automatically scan after registering
    await scanFolder(folderPath);
  }

  Future<void> removePath(int id) async {
    final databaseService = await ref.read(databaseServiceProvider.future);
    
    final libraryPath = await databaseService.libraryPaths.get(id);
    if (libraryPath == null) return;
    
    final booksToDelete = await databaseService.books
        .filter()
        .filePathStartsWith(libraryPath.path)
        .findAll();

    await databaseService.writeTxn(() async {
      for (var book in booksToDelete) {
        await databaseService.books.delete(book.id);
      }
      await databaseService.libraryPaths.delete(id);
    });

    // 물리적 파일 삭제 (트랜잭션 밖에서 수행)
    for (var book in booksToDelete) {
      if (book.coverPath != null) {
        try {
          final file = File(book.coverPath!);
          if (await file.exists()) {
            await file.delete();
          }
        } catch (e) {
          // ignore
        }
      }
    }
  }

  Future<void> scanFolder(String folderPath) async {
    final dir = Directory(folderPath);
    if (!await dir.exists()) return;

    state = state.copyWith(
      isScanning: true,
      totalFiles: 0,
      processedFiles: 0,
      currentFileName: 'Starting scan...',
    );

    final databaseService = await ref.read(databaseServiceProvider.future);
    
    // Update lastScanned date if it's a registered path
    final registeredPath = await databaseService.libraryPaths.where().pathEqualTo(folderPath).findFirst();
    if (registeredPath != null) {
      registeredPath.lastScanned = DateTime.now();
      await databaseService.writeTxn(() async {
        await databaseService.libraryPaths.put(registeredPath);
      });
    }

    // Get all EPUB files
    final entities = dir.listSync(recursive: true, followLinks: false);
    final epubFiles = entities
        .whereType<File>()
        .where((f) => p.extension(f.path).toLowerCase() == '.epub')
        .toList();
    
    state = state.copyWith(totalFiles: epubFiles.length, processedFiles: 0);

    for (var i = 0; i < epubFiles.length; i++) {
      final file = epubFiles[i];
      final fileName = p.basename(file.path);
      
      state = state.copyWith(
        processedFiles: i,
        currentFileName: fileName,
      );

      // Check if already in DB
      final existing = await databaseService.books.where().filePathEqualTo(file.path).findFirst();
      
      if (existing == null) {
        final book = await MetadataService.extractMetadata(file);
        if (book != null) {
          await databaseService.writeTxn(() async {
            await databaseService.books.put(book);
          });
        }
      }
    }
    
    state = state.copyWith(
      isScanning: false,
      processedFiles: epubFiles.length,
      currentFileName: 'Scan complete',
    );
  }

  Future<void> scanAll() async {
    final databaseService = await ref.read(databaseServiceProvider.future);
    final paths = await databaseService.libraryPaths.where().findAll();
    
    for (var lp in paths) {
      await scanFolder(lp.path);
    }
  }
}
