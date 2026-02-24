// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$seriesGroupsHash() => r'4871481a747105c98c93910ffce3b1b3cf6873a1';

/// See also [seriesGroups].
@ProviderFor(seriesGroups)
final seriesGroupsProvider =
    AutoDisposeFutureProvider<Map<String, List<Book>>>.internal(
  seriesGroups,
  name: r'seriesGroupsProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$seriesGroupsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef SeriesGroupsRef = AutoDisposeFutureProviderRef<Map<String, List<Book>>>;
String _$authorGroupsHash() => r'bc6738243bce3cf81ada7ca719b8771f294aee13';

/// See also [authorGroups].
@ProviderFor(authorGroups)
final authorGroupsProvider =
    AutoDisposeFutureProvider<Map<String, List<Book>>>.internal(
  authorGroups,
  name: r'authorGroupsProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$authorGroupsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef AuthorGroupsRef = AutoDisposeFutureProviderRef<Map<String, List<Book>>>;
String _$genreGroupsHash() => r'165a32c8b2a618c62e079248520d40072c0473d8';

/// See also [genreGroups].
@ProviderFor(genreGroups)
final genreGroupsProvider =
    AutoDisposeFutureProvider<Map<String, List<Book>>>.internal(
  genreGroups,
  name: r'genreGroupsProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$genreGroupsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef GenreGroupsRef = AutoDisposeFutureProviderRef<Map<String, List<Book>>>;
String _$recentBooksHash() => r'950f922a667cf1b7c17e14bd6a469a55616f9f6a';

/// See also [recentBooks].
@ProviderFor(recentBooks)
final recentBooksProvider = AutoDisposeFutureProvider<List<Book>>.internal(
  recentBooks,
  name: r'recentBooksProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$recentBooksHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef RecentBooksRef = AutoDisposeFutureProviderRef<List<Book>>;
String _$filteredBooksHash() => r'861a33c2d03d7e1e041af62a86a2c7301ba2b160';

/// See also [filteredBooks].
@ProviderFor(filteredBooks)
final filteredBooksProvider = AutoDisposeFutureProvider<List<Book>>.internal(
  filteredBooks,
  name: r'filteredBooksProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$filteredBooksHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef FilteredBooksRef = AutoDisposeFutureProviderRef<List<Book>>;
String _$libraryPathsHash() => r'913c0ed6b222eea281bcee0c2b8cb3e95a161dad';

/// See also [libraryPaths].
@ProviderFor(libraryPaths)
final libraryPathsProvider =
    AutoDisposeFutureProvider<List<LibraryPath>>.internal(
  libraryPaths,
  name: r'libraryPathsProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$libraryPathsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef LibraryPathsRef = AutoDisposeFutureProviderRef<List<LibraryPath>>;
String _$libraryHash() => r'72b06b6b34b0c09f4454066738f38f4740239b44';

/// See also [Library].
@ProviderFor(Library)
final libraryProvider =
    AutoDisposeAsyncNotifierProvider<Library, List<Book>>.internal(
  Library.new,
  name: r'libraryProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$libraryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$Library = AutoDisposeAsyncNotifier<List<Book>>;
String _$searchQueryHash() => r'2ab221c441fd042c8cbf58b17e7e766363f36b6f';

/// See also [SearchQuery].
@ProviderFor(SearchQuery)
final searchQueryProvider =
    AutoDisposeNotifierProvider<SearchQuery, String>.internal(
  SearchQuery.new,
  name: r'searchQueryProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$searchQueryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$SearchQuery = AutoDisposeNotifier<String>;
String _$bookFilterStatusHash() => r'b549908528beffa2fc071084f67ff8b1e66e2607';

/// See also [BookFilterStatus].
@ProviderFor(BookFilterStatus)
final bookFilterStatusProvider =
    AutoDisposeNotifierProvider<BookFilterStatus, BookFilter>.internal(
  BookFilterStatus.new,
  name: r'bookFilterStatusProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$bookFilterStatusHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$BookFilterStatus = AutoDisposeNotifier<BookFilter>;
String _$bookSortStatusHash() => r'f43d5f62420c98668021a57f6413a749afeeca74';

/// See also [BookSortStatus].
@ProviderFor(BookSortStatus)
final bookSortStatusProvider =
    AutoDisposeNotifierProvider<BookSortStatus, BookSortOption>.internal(
  BookSortStatus.new,
  name: r'bookSortStatusProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$bookSortStatusHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$BookSortStatus = AutoDisposeNotifier<BookSortOption>;
String _$gridSizeHash() => r'23bb2cb022531e3742663a2cce44402fea049e38';

/// See also [GridSize].
@ProviderFor(GridSize)
final gridSizeProvider = AutoDisposeNotifierProvider<GridSize, double>.internal(
  GridSize.new,
  name: r'gridSizeProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$gridSizeHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$GridSize = AutoDisposeNotifier<double>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
