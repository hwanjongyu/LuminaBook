import 'dart:io';
import 'package:epubx/epubx.dart' as epub;
import 'package:image/image.dart' as img;
import 'package:lumina_book/features/library/models/book.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class MetadataService {
  static Future<Book?> extractMetadata(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final epubBook = await epub.EpubReader.readBook(bytes);

      final book = Book()
        ..filePath = file.path
        ..title = epubBook.Title ?? p.basenameWithoutExtension(file.path)
        ..author = epubBook.Author
        ..genre = epubBook.Schema?.Package?.Metadata?.Subjects?.join(', ')
        ..dateAdded = DateTime.now()
        ..summary = epubBook.Schema?.Package?.Metadata?.Description;

      // Extract and save cover
      final coverPath = await _saveCover(epubBook, file.path);
      book.coverPath = coverPath;

      return book;
    } catch (e) {
      print('Error extracting metadata from ${file.path}: $e');
      return null;
    }
  }

  static Future<String?> _saveCover(epub.EpubBook epubBook, String filePath) async {
    try {
      final epub.Image? coverImage = epubBook.CoverImage;
      if (coverImage == null) return null;

      // Convert epubx image to image package format
      // epubx Image is basically an alias for the image package's Image
      // Ensure we can decode it if needed, but often it's already in a usable format or raw bytes
      
      final appSupportDir = await getApplicationSupportDirectory();
      final coverDir = Directory(p.join(appSupportDir.path, 'covers'));
      if (!await coverDir.exists()) {
        await coverDir.create(recursive: true);
      }

      // Generate a unique filename based on the file path to avoid duplicates
      final hash = md5.convert(utf8.encode(filePath)).toString();
      final targetPath = p.join(coverDir.path, '$hash.png');

      // Save as PNG
      final pngBytes = img.encodePng(coverImage);
      await File(targetPath).writeAsBytes(pngBytes);

      return targetPath;
    } catch (e) {
      print('Error saving cover: $e');
      return null;
    }
  }
}
