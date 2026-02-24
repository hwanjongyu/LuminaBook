import 'dart:io';
import 'package:flutter/foundation.dart';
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
        ..contentHash = md5.convert(bytes).toString()
        ..title = epubBook.Title?.trim() ?? p.basenameWithoutExtension(file.path)
        ..author = epubBook.Author?.trim()
        ..publisher = epubBook.Schema?.Package?.Metadata?.Publishers?.join(', ')
        ..language = epubBook.Schema?.Package?.Metadata?.Languages?.join(', ')
        ..dateAdded = DateTime.now()
        ..summary = cleanSummary(epubBook.Schema?.Package?.Metadata?.Description)
        ..tags = _safeGetTags(epubBook);

      // Extract Series Info (Calibre Style)
      _extractSeriesInfo(epubBook, book);

      // Extract primary genre from tags if not explicitly set
      if (book.tags != null && book.tags!.isNotEmpty) {
        book.genre = book.tags!.first;
      }

      // Extract and save cover
      final coverPath = await _saveCover(epubBook, file.path);
      book.coverPath = coverPath;

      return book;
    } catch (e) {
      debugPrint('Error extracting metadata from ${file.path}: $e');
      return null;
    }
  }

  @visibleForTesting
  static String? cleanSummary(String? summary) {
    if (summary == null) return null;
    // Remove HTML tags, then collapse multiple spaces and trim
    final cleaned = summary
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll(RegExp(r'&[^;]+;'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return cleaned.isEmpty ? null : cleaned;
  }

  static void _extractSeriesInfo(epub.EpubBook epubBook, Book book) {
    final metadata = epubBook.Schema?.Package?.Metadata;
    if (metadata == null) return;

    // Look for meta tags with series info
    final metaItems = metadata.MetaItems;
    if (metaItems != null) {
      for (final item in metaItems) {
        if (item.Name == 'calibre:series') {
          book.series = item.Content?.trim();
        } else if (item.Name == 'calibre:series_index') {
          final indexStr = item.Content;
          if (indexStr != null) {
            book.seriesIndex = double.tryParse(indexStr)?.toInt();
          }
        }
      }
    }
  }

  static List<String>? _safeGetTags(epub.EpubBook epubBook) {
    try {
      return epubBook.Schema?.Package?.Metadata?.Subjects
          ?.map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    } catch (e) {
      return null;
    }
  }

  static Future<String?> _saveCover(epub.EpubBook epubBook, String filePath) async {
    try {
      // 1. Try built-in CoverImage
      epub.Image? coverImage = epubBook.CoverImage;
      
      // 2. Fallback: Try to find from manifest/metadata if CoverImage is null
      if (coverImage == null) {
        // Some older EPUBs don't set the cover image property correctly in epubx
        // but it might be identifiable via other means if needed.
        // For now, if epubx says null, we return null.
      }

      if (coverImage == null) return null;

      final appSupportDir = await getApplicationSupportDirectory();
      final coverDir = Directory(p.join(appSupportDir.path, 'covers'));
      if (!await coverDir.exists()) {
        await coverDir.create(recursive: true);
      }

      // Generate a unique filename based on the file path to avoid duplicates
      final hash = md5.convert(utf8.encode(filePath)).toString();
      final targetPath = p.join(coverDir.path, '$hash.png');

      // Check if cover already exists to avoid re-encoding
      final targetFile = File(targetPath);
      if (await targetFile.exists()) {
        return targetPath;
      }

      // Save as PNG with optimization
      // Resize to a reasonable height (e.g., 600px) to save space and memory
      img.Image optimizedImage = coverImage;
      if (coverImage.height > 600) {
        optimizedImage = img.copyResize(coverImage, height: 600, interpolation: img.Interpolation.linear);
      }
      
      final pngBytes = img.encodePng(optimizedImage);
      await targetFile.writeAsBytes(pngBytes);

      return targetPath;
    } catch (e) {
      debugPrint('Error saving cover: $e');
      return null;
    }
  }
}
