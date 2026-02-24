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
String _$libraryHash() => r'faeec432a238079bc40c32cdf31e6aaed30090db';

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
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
