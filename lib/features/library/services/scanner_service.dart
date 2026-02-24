import 'dart:io';
import 'package:isar/isar.dart';
import 'package:lumina_book/core/database/database_service.dart';
import 'package:lumina_book/features/library/models/book.dart';
import 'package:lumina_book/features/library/services/metadata_service.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'scanner_service.g.dart';

@riverpod
class ScannerService extends _$ScannerService {
  @override
  void build() {}

  Future<void> scanFolder(String folderPath) async {
    final dir = Directory(folderPath);
    if (!await dir.exists()) return;

    final databaseService = await ref.read(databaseServiceProvider.future);
    
    // Sync scan
    final files = dir.listSync(recursive: true, followLinks: false);
    
    for (var entity in files) {
      if (entity is File && p.extension(entity.path).toLowerCase() == '.epub') {
        // Check if already in DB
        final existing = await databaseService.books.where().filePathEqualTo(entity.path).findFirst();
        
        if (existing == null) {
          final book = await MetadataService.extractMetadata(entity);
          if (book != null) {
            await databaseService.writeTxn(() async {
              await databaseService.books.put(book);
            });
          }
        }
      }
    }
  }
}
