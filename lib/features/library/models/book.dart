import 'package:isar/isar.dart';

part 'book.g.dart';

@collection
class Book {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String filePath;

  @Index(type: IndexType.value)
  late String title;

  @Index(type: IndexType.value)
  String? author;

  @Index(type: IndexType.value)
  String? series;

  int? seriesIndex;

  String? genre;

  String? coverPath;

  DateTime? dateAdded;

  DateTime? lastRead;

  String? publisher;

  String? language;

  double? progress; // 0.0 to 1.0
  String? lastLocation; // EPUB CFI string
  int readingTime = 0; // total reading time in seconds

  String? summary;

  // Metadata tags
  List<String>? tags;

  List<String> bookmarks = [];

  @Index(type: IndexType.value)
  String? contentHash;

  bool isRead = false;
}
