import 'package:isar/isar.dart';

part 'library_path.g.dart';

@collection
class LibraryPath {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String path;

  DateTime? lastScanned;
}
