import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lumina_book/core/database/database_service.dart';
import 'package:lumina_book/core/theme/app_theme.dart';
import 'package:lumina_book/features/library/providers/library_provider.dart';
import 'package:lumina_book/features/library/services/scanner_service.dart';
import 'package:lumina_book/features/library/widgets/book_card.dart';
import 'package:lumina_book/features/library/models/book.dart';
import 'package:lumina_book/features/library/widgets/series_stack.dart';
import 'dart:async';
import 'package:epub_view/epub_view.dart' hide Image;
import 'package:window_manager/window_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    await windowManager.ensureInitialized();

    WindowOptions windowOptions = const WindowOptions(
      size: Size(1280, 800),
      center: true,
      backgroundColor: Colors.transparent,
      skipTaskbar: false,
      titleBarStyle: TitleBarStyle.normal,
      title: 'LuminaBook',
    );
    
    await windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }

  runApp(
    const ProviderScope(
      child: LuminaApp(),
    ),
  );
}

final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);

class LuminaApp extends ConsumerWidget {
  const LuminaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    
    return MaterialApp(
      title: 'LuminaBook',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: const MainLayout(),
    );
  }
}

final activeTabProvider = StateProvider<String>((ref) => 'All Books');
final selectedSeriesProvider = StateProvider<String?>((ref) => null);
final selectedAuthorProvider = StateProvider<String?>((ref) => null);
final selectedGenreProvider = StateProvider<String?>((ref) => null);
final selectedBookProvider = StateProvider<Book?>((ref) => null);

enum ReaderTheme { light, sepia, dark }

final readerThemeProvider = StateProvider<ReaderTheme>((ref) => ReaderTheme.light);

final readerFontSizeProvider = StateProvider<double>((ref) => 18.0);


class MainLayout extends ConsumerWidget {
  const MainLayout({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTab = ref.watch(activeTabProvider);
    final selectedBook = ref.watch(selectedBookProvider);

    return Stack(
      children: [
        Scaffold(
          body: Row(
            children: [
              // Sidebar
              Container(
                width: 250,
                color: Theme.of(context).colorScheme.surfaceContainerHighest.withAlpha(128),
                child: Column(
                  children: [
                    const SizedBox(height: 48),
                    Text(
                      'LuminaBook',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 32),
                                    SidebarItem(
                                      icon: Icons.library_books,
                                      label: 'All Books',
                                      isActive: activeTab == 'All Books',
                                      onTap: () {
                                        ref.read(selectedSeriesProvider.notifier).state = null;
                                        ref.read(selectedAuthorProvider.notifier).state = null;
                                        ref.read(selectedGenreProvider.notifier).state = null;
                                        ref.read(activeTabProvider.notifier).state = 'All Books';
                                      },
                                    ),
                                    SidebarItem(
                                      icon: Icons.collections_bookmark,
                                      label: 'Series',
                                      isActive: activeTab == 'Series',
                                      onTap: () {
                                        ref.read(selectedSeriesProvider.notifier).state = null;
                                        ref.read(selectedAuthorProvider.notifier).state = null;
                                        ref.read(selectedGenreProvider.notifier).state = null;
                                        ref.read(activeTabProvider.notifier).state = 'Series';
                                      },
                                    ),
                                    SidebarItem(
                                      icon: Icons.person,
                                      label: 'Authors',
                                      isActive: activeTab == 'Authors',
                                      onTap: () {
                                        ref.read(selectedSeriesProvider.notifier).state = null;
                                        ref.read(selectedAuthorProvider.notifier).state = null;
                                        ref.read(selectedGenreProvider.notifier).state = null;
                                        ref.read(activeTabProvider.notifier).state = 'Authors';
                                      },
                                    ),
                                    SidebarItem(
                                      icon: Icons.category,
                                      label: 'Genres',
                                      isActive: activeTab == 'Genres',
                                      onTap: () {
                                        ref.read(selectedSeriesProvider.notifier).state = null;
                                        ref.read(selectedAuthorProvider.notifier).state = null;
                                        ref.read(selectedGenreProvider.notifier).state = null;
                                        ref.read(activeTabProvider.notifier).state = 'Genres';
                                      },
                                    ),                    SidebarItem(
                      icon: Icons.bar_chart,
                      label: 'Stats',
                      isActive: activeTab == 'Stats',
                      onTap: () => ref.read(activeTabProvider.notifier).state = 'Stats',
                    ),
                    const Spacer(),
                    Consumer(
                      builder: (context, ref, child) {
                        final progress = ref.watch(scannerServiceProvider);
                        if (!progress.isScanning && progress.processedFiles == 0) return const SizedBox.shrink();
                        
                        if (!progress.isScanning) return const SizedBox.shrink();
                        
                        final theme = Theme.of(context);
                        return Container(
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: theme.colorScheme.outlineVariant),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  SizedBox(
                                    width: 12,
                                    height: 12,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Text('Scanning...', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                progress.currentFileName,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              LinearProgressIndicator(
                                value: progress.totalFiles > 0 
                                    ? progress.processedFiles / progress.totalFiles 
                                    : null,
                                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${progress.processedFiles} / ${progress.totalFiles} books',
                                style: theme.textTheme.labelSmall?.copyWith(fontSize: 10),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    SidebarItem(
                      icon: Icons.settings,
                      label: 'Settings',
                      isActive: activeTab == 'Settings',
                      onTap: () => ref.read(activeTabProvider.notifier).state = 'Settings',
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
              // Main Content Area
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: activeTab == 'Settings' 
                      ? const SettingsPage() 
                      : activeTab == 'Stats' 
                          ? const StatsView() 
                          : const LibraryView(),
                ),
              ),
            ],
          ),
        ),
        if (selectedBook != null)
          BookDetailOverlay(book: selectedBook),
      ],
    );
  }
}

class BookDetailOverlay extends ConsumerWidget {
  final Book book;
  const BookDetailOverlay({super.key, required this.book});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    
    return Material(
      color: Colors.black54,
      child: InkWell(
        onTap: () => ref.read(selectedBookProvider.notifier).state = null,
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        child: Center(
          child: InkWell(
            onTap: () {}, // Catch taps to prevent closing
            overlayColor: WidgetStateProperty.all(Colors.transparent),
            child: Container(
              width: 800,
              height: 500,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(100),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Hero(
                    tag: 'book_cover_${book.id}',
                    child: Container(
                      width: 280,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(51),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: book.coverPath != null
                          ? Image.file(
                              File(book.coverPath!),
                              fit: BoxFit.cover,
                            )
                          : Container(color: theme.colorScheme.primaryContainer),
                    ),
                  ),
                  const SizedBox(width: 48),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          book.title,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          book.author ?? 'Unknown Author',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 24),
                        if (book.summary != null) ...[
                          Text(
                            'Description',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: SingleChildScrollView(
                              child: Text(
                                book.summary!,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ] else
                          const Spacer(),
                        const SizedBox(height: 32),
                        Row(
                          children: [
                            ElevatedButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  PageRouteBuilder(
                                    pageBuilder: (context, animation, secondaryAnimation) => 
                                      ReaderView(book: book),
                                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                      return FadeTransition(opacity: animation, child: child);
                                    },
                                  ),
                                );
                                // Don't clear selectedBook yet, or the hero might glitch 
                                // if we pop back. But ReaderView is full screen.
                              },
                              icon: const Icon(Icons.menu_book),
                              label: const Text('Read Now'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                            const SizedBox(width: 16),
                            OutlinedButton(
                              onPressed: () => ref.read(selectedBookProvider.notifier).state = null,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: const Text('Close'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LibraryView extends ConsumerWidget {
  const LibraryView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTab = ref.watch(activeTabProvider);
    final selectedSeries = ref.watch(selectedSeriesProvider);
    final selectedAuthor = ref.watch(selectedAuthorProvider);
    final selectedGenre = ref.watch(selectedGenreProvider);
    final theme = Theme.of(context);

    if (selectedSeries != null) {
      return _buildSeriesDetailView(context, ref, selectedSeries);
    }
    
    if (selectedAuthor != null) {
      return _buildGroupDetailView(context, ref, 'Author', selectedAuthor, authorGroupsProvider, selectedAuthorProvider);
    }

    if (selectedGenre != null) {
      return _buildGroupDetailView(context, ref, 'Genre', selectedGenre, genreGroupsProvider, selectedGenreProvider);
    }

    if (activeTab == 'Series') {
      return _buildSeriesView(context, ref);
    }
    
    if (activeTab == 'Authors') {
      return _buildAuthorsView(context, ref);
    }

    if (activeTab == 'Genres') {
      return _buildGenresView(context, ref);
    }

    return Container(
      color: theme.colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 48),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Row(
              children: [
                Text(
                  'Your Library',
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Container(
                  width: 300,
                  height: 45,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    onChanged: (value) => ref.read(searchQueryProvider.notifier).set(value),
                    decoration: InputDecoration(
                      hintText: 'Search title, author, series...',
                      prefixIcon: const Icon(Icons.search),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () => ref.read(libraryProvider.notifier).refresh(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Row(
              children: [
                _FilterChip(label: 'All', filter: BookFilter.all),
                const SizedBox(width: 12),
                _FilterChip(label: 'Unread', filter: BookFilter.unread),
                const SizedBox(width: 12),
                _FilterChip(label: 'Read', filter: BookFilter.read),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Consumer(
              builder: (context, ref, child) {
                final query = ref.watch(searchQueryProvider);
                final filteredBooksAsync = ref.watch(filteredBooksProvider);

                return filteredBooksAsync.when(
                  data: (books) {
                    if (books.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off, size: 64, color: theme.colorScheme.outline),
                            const SizedBox(height: 16),
                            Text(
                              query.isEmpty ? 'Your library is empty' : 'No books found for "$query"',
                              style: theme.textTheme.titleMedium,
                            ),
                          ],
                        ),
                      );
                    }

                    if (query.isNotEmpty) {
                      return GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 200,
                          childAspectRatio: 0.65,
                          crossAxisSpacing: 24,
                          mainAxisSpacing: 32,
                        ),
                        itemCount: books.length,
                        itemBuilder: (context, index) {
                          final book = books[index];
                          return BookCard(
                            book: book,
                            onTap: () => ref.read(selectedBookProvider.notifier).state = book,
                          );
                        },
                      );
                    }

                    final recentBooksList = ref.watch(recentBooksProvider).valueOrNull ?? [];

                    return ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
                      children: [
                        if (recentBooksList.isNotEmpty) ...[
                          Text(
                            'Continue Reading',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 240,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: recentBooksList.length,
                              separatorBuilder: (context, index) => const SizedBox(width: 24),
                              itemBuilder: (context, index) {
                                final book = recentBooksList[index];
                                return SizedBox(
                                  width: 140,
                                  child: BookCard(
                                    book: book,
                                    onTap: () => ref.read(selectedBookProvider.notifier).state = book,
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 48),
                        ],
                        Text(
                          'All Books',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 200,
                            childAspectRatio: 0.65,
                            crossAxisSpacing: 24,
                            mainAxisSpacing: 32,
                          ),
                          itemCount: books.length,
                          itemBuilder: (context, index) {
                            final book = books[index];
                            return BookCard(
                              book: book,
                              onTap: () {
                                ref.read(selectedBookProvider.notifier).state = book;
                              },
                            );
                          },
                        ),
                      ],
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Center(child: Text('Error: $err')),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuthorsView(BuildContext context, WidgetRef ref) {
    return _buildGroupedGridView(
      context, 
      ref, 
      'Authors', 
      authorGroupsProvider, 
      selectedAuthorProvider,
      Icons.person,
    );
  }

  Widget _buildGenresView(BuildContext context, WidgetRef ref) {
    return _buildGroupedGridView(
      context, 
      ref, 
      'Genres', 
      genreGroupsProvider, 
      selectedGenreProvider,
      Icons.category,
    );
  }

  Widget _buildGroupedGridView(
    BuildContext context, 
    WidgetRef ref, 
    String title, 
    ProviderListenable<AsyncValue<Map<String, List<Book>>>> provider,
    StateProvider<String?> selectedProvider,
    IconData icon,
  ) {
    final groupsAsync = ref.watch(provider);
    final theme = Theme.of(context);

    return Container(
      color: theme.colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 48),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Text(
              title,
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: groupsAsync.when(
              data: (groups) {
                if (groups.isEmpty) {
                  return EmptyGroupMessage(title: title, icon: icon);
                }
                final names = groups.keys.toList()..sort();
                return GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 250,
                    childAspectRatio: 1.5,
                    crossAxisSpacing: 24,
                    mainAxisSpacing: 24,
                  ),
                  itemCount: names.length,
                  itemBuilder: (context, index) {
                    final name = names[index];
                    final count = groups[name]!.length;
                    return Card(
                      elevation: 0,
                      color: theme.colorScheme.surfaceContainerLow,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: theme.colorScheme.outlineVariant),
                      ),
                      child: InkWell(
                        onTap: () => ref.read(selectedProvider.notifier).state = name,
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                name,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$count ${count == 1 ? 'book' : 'books'}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupDetailView(
    BuildContext context, 
    WidgetRef ref, 
    String type,
    String name, 
    ProviderListenable<AsyncValue<Map<String, List<Book>>>> provider,
    StateProvider<String?> selectedProvider,
  ) {
    final groupsAsync = ref.watch(provider);
    final theme = Theme.of(context);

    return Container(
      color: theme.colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 48),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => ref.read(selectedProvider.notifier).state = null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '$type Collection',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: groupsAsync.when(
              data: (groups) {
                final books = groups[name] ?? [];
                if (books.isEmpty) return const Center(child: Text('No books found.'));

                return GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 200,
                    childAspectRatio: 0.65,
                    crossAxisSpacing: 24,
                    mainAxisSpacing: 32,
                  ),
                  itemCount: books.length,
                  itemBuilder: (context, index) {
                    final book = books[index];
                    return BookCard(
                      book: book,
                      onTap: () {
                        ref.read(selectedBookProvider.notifier).state = book;
                      },
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeriesView(BuildContext context, WidgetRef ref) {
    final seriesAsync = ref.watch(seriesGroupsProvider);
    final theme = Theme.of(context);

    return Container(
      color: theme.colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 48),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Text(
              'Book Series',
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: seriesAsync.when(
              data: (groups) {
                if (groups.isEmpty) {
                  return const EmptySeriesMessage();
                }
                final seriesList = groups.keys.toList();
                return GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 32,
                    mainAxisSpacing: 32,
                  ),
                  itemCount: seriesList.length,
                  itemBuilder: (context, index) {
                    final seriesName = seriesList[index];
                    final books = groups[seriesName]!;
                    return SeriesStack(
                      seriesName: seriesName,
                      books: books,
                      onTap: () {
                        ref.read(selectedSeriesProvider.notifier).state = seriesName;
                      },
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeriesDetailView(BuildContext context, WidgetRef ref, String seriesName) {
    final seriesAsync = ref.watch(seriesGroupsProvider);
    final theme = Theme.of(context);

    return Container(
      color: theme.colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 48),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => ref.read(selectedSeriesProvider.notifier).state = null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        seriesName,
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Series Collection',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: seriesAsync.when(
              data: (groups) {
                final books = groups[seriesName] ?? [];
                if (books.isEmpty) return const Center(child: Text('No books found in this series.'));

                return GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 200,
                    childAspectRatio: 0.65,
                    crossAxisSpacing: 24,
                    mainAxisSpacing: 32,
                  ),
                  itemCount: books.length,
                  itemBuilder: (context, index) {
                    final book = books[index];
                    return BookCard(
                      book: book,
                      onTap: () {
                        ref.read(selectedBookProvider.notifier).state = book;
                      },
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }
}

class StatsView extends ConsumerWidget {
  const StatsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return ref.watch(libraryProvider).when(
      data: (books) {
        final totalSeconds = books.fold<int>(0, (sum, book) => sum + book.readingTime);
        final totalBooks = books.length;
        final finishedBooks = books.where((b) => b.isRead).length;
        
        final hours = totalSeconds ~/ 3600;
        final minutes = (totalSeconds % 3600) ~/ 60;

        // Top books by reading time
        final topBooks = List<Book>.from(books)
          ..sort((a, b) => b.readingTime.compareTo(a.readingTime));
        final displayedTopBooks = topBooks.where((b) => b.readingTime > 0).take(5).toList();

        return Container(
          color: theme.colorScheme.surface,
          child: ListView(
            padding: const EdgeInsets.all(48),
            children: [
              Text(
                'Reading Statistics',
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 48),
              Row(
                children: [
                  _StatCard(
                    title: 'Total Time',
                    value: hours > 0 ? '${hours}h ${minutes}m' : '${minutes}m',
                    icon: Icons.timer,
                    color: Colors.blue,
                  ),
                  const SizedBox(width: 24),
                  _StatCard(
                    title: 'Books Finished',
                    value: '$finishedBooks / $totalBooks',
                    icon: Icons.check_circle,
                    color: Colors.green,
                  ),
                ],
              ),
              const SizedBox(height: 64),
              if (displayedTopBooks.isNotEmpty) ...[
                Text(
                  'Most Read Books',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                ...displayedTopBooks.map((book) {
                  final bHours = book.readingTime ~/ 3600;
                  final bMins = (book.readingTime % 3600) ~/ 60;
                  final timeStr = bHours > 0 ? '${bHours}h ${bMins}m' : '${bMins}m';
                  
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 40,
                      height: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        image: book.coverPath != null 
                            ? DecorationImage(
                                image: FileImage(File(book.coverPath!)),
                                fit: BoxFit.cover,
                              )
                            : null,
                        color: theme.colorScheme.surfaceContainerHighest,
                      ),
                      child: book.coverPath == null ? const Icon(Icons.book, size: 20) : null,
                    ),
                    title: Text(book.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(book.author ?? 'Unknown Author'),
                    trailing: Text(
                      timeStr,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }),
              ],
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withAlpha(30),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 24),
            Text(
              value,
              style: theme.textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReaderView extends ConsumerStatefulWidget {
  final Book book;

  const ReaderView({super.key, required this.book});

  @override
  ConsumerState<ReaderView> createState() => _ReaderViewState();
}

class _ReaderViewState extends ConsumerState<ReaderView> {
  late EpubController _epubController;
  Timer? _autoSaveTimer;
  DateTime? _lastSaveTime;
  DateTime? _sessionStartTime;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _sessionStartTime = DateTime.now();
    _epubController = EpubController(
      document: EpubDocument.openFile(File(widget.book.filePath)),
      epubCfi: widget.book.lastLocation,
    );

    // Auto-save every 10 seconds
    _autoSaveTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (mounted) {
        _saveProgress(_epubController.generateEpubCfi());
      }
    });
  }

  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    _epubController.dispose();
    super.dispose();
  }

  void _handleClose() {
    final cfi = _epubController.generateEpubCfi();
    _saveProgress(cfi);
    Navigator.of(context).pop();
    
    // Delay clearing selected book to allow transition to finish
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        ref.read(selectedBookProvider.notifier).state = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
            title: EpubViewActualChapter(
              controller: _epubController,
              builder: (chapterValue) => Text(
                chapterValue?.chapter?.Title?.trim() ?? widget.book.title,
                textAlign: TextAlign.start,
              ),
            ),
            leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: _handleClose,
            ),
            actions: [
              Consumer(
                builder: (context, ref, child) {
                  final libraryAsync = ref.watch(libraryProvider);
                  final book = libraryAsync.valueOrNull?.firstWhere((b) => b.id == widget.book.id);
                  final currentCfi = _epubController.generateEpubCfi();
                  final isBookmarked = currentCfi != null && (book?.bookmarks.contains(currentCfi) ?? false);

                  return IconButton(
                    icon: Icon(isBookmarked ? Icons.bookmark : Icons.bookmark_border),
                    onPressed: () {
                      final cfi = _epubController.generateEpubCfi();
                      if (cfi != null) {
                        ref.read(libraryProvider.notifier).toggleBookmark(widget.book, cfi);
                      }
                    },
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.text_format),
                onPressed: () {
                  _showThemeSettings(context, ref);
                },
              ),
              IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () {
                  _scaffoldKey.currentState?.openEndDrawer();
                },
              ),
            ],
          ),
          endDrawer: Drawer(
            child: DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  const TabBar(
                    tabs: [
                      Tab(text: 'Contents'),
                      Tab(text: 'Bookmarks'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        EpubViewTableOfContents(
                          controller: _epubController,
                        ),
                        _buildBookmarksTab(context, ref),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          body: Consumer(
            builder: (context, ref, child) {
              final theme = ref.watch(readerThemeProvider);
              final fontSize = ref.watch(readerFontSizeProvider);
              
              Color bgColor;
              Color textColor;
              
              switch (theme) {
                case ReaderTheme.light:
                  bgColor = Colors.white;
                  textColor = Colors.black87;
                  break;
                case ReaderTheme.sepia:
                  bgColor = const Color(0xFFF4ECD8);
                  textColor = const Color(0xFF5B4636);
                  break;
                case ReaderTheme.dark:
                  bgColor = const Color(0xFF121212);
                  textColor = Colors.white70;
                  break;
              }

              return Container(
                color: bgColor,
                child: EpubView(
                  controller: _epubController,
                  builders: EpubViewBuilders<DefaultBuilderOptions>(
                    options: DefaultBuilderOptions(
                      textStyle: TextStyle(
                        fontSize: fontSize,
                        color: textColor,
                        fontFamily: 'Georgia',
                        height: 1.5,
                      ),
                    ),
                    loaderBuilder: (_) => const Center(child: CircularProgressIndicator()),
                    chapterDividerBuilder: (_) => Divider(color: textColor.withAlpha(50)),
                  ),
                ),
              );
            },
          ),
        );
  }

  Widget _buildBookmarksTab(BuildContext context, WidgetRef ref) {
    final libraryAsync = ref.watch(libraryProvider);
    final book = libraryAsync.valueOrNull?.firstWhere((b) => b.id == widget.book.id);
    final theme = Theme.of(context);

    if (book == null || book.bookmarks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bookmark_border, size: 48, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            const Text('No bookmarks added yet.'),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: book.bookmarks.length,
      itemBuilder: (context, index) {
        final cfi = book.bookmarks[index];
        return ListTile(
          title: Text('Bookmark ${index + 1}'),
          subtitle: Text(cfi, maxLines: 1, overflow: TextOverflow.ellipsis),
          onTap: () {
            _epubController.gotoEpubCfi(cfi);
            Navigator.of(context).pop(); // Close drawer
          },
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline, size: 20),
            onPressed: () {
              ref.read(libraryProvider.notifier).toggleBookmark(widget.book, cfi);
            },
          ),
        );
      },
    );
  }

  void _saveProgress(String? cfi) {
    if (cfi == null && _sessionStartTime == null) return;
    
    final now = DateTime.now();
    
    int timeDelta = 0;
    if (_sessionStartTime != null) {
      timeDelta = now.difference(_sessionStartTime!).inSeconds;
      _sessionStartTime = now;
    }

    _lastSaveTime = now;
    ref.read(libraryProvider.notifier).updateBookProgress(
      widget.book,
      lastLocation: cfi,
      timeDelta: timeDelta,
    );
  }

  void _showThemeSettings(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reader Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Background Theme'),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ThemeOption(
                  theme: ReaderTheme.light,
                  color: Colors.white,
                  isSelected: ref.watch(readerThemeProvider) == ReaderTheme.light,
                  onTap: () => ref.read(readerThemeProvider.notifier).state = ReaderTheme.light,
                ),
                _ThemeOption(
                  theme: ReaderTheme.sepia,
                  color: const Color(0xFFF4ECD8),
                  isSelected: ref.watch(readerThemeProvider) == ReaderTheme.sepia,
                  onTap: () => ref.read(readerThemeProvider.notifier).state = ReaderTheme.sepia,
                ),
                _ThemeOption(
                  theme: ReaderTheme.dark,
                  color: const Color(0xFF121212),
                  isSelected: ref.watch(readerThemeProvider) == ReaderTheme.dark,
                  onTap: () => ref.read(readerThemeProvider.notifier).state = ReaderTheme.dark,
                ),
              ],
            ),
            const SizedBox(height: 32),
            const Text('Font Size'),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed: () => ref.read(readerFontSizeProvider.notifier).update((s) => s > 12 ? s - 2 : s),
                ),
                Expanded(
                  child: Text(
                    ref.watch(readerFontSizeProvider).toInt().toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => ref.read(readerFontSizeProvider.notifier).update((s) => s < 40 ? s + 2 : s),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final ReaderTheme theme;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.theme,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? Theme.of(context).colorScheme.primary : Colors.grey,
            width: isSelected ? 3 : 1,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: Theme.of(context).colorScheme.primary.withAlpha(100),
                blurRadius: 8,
              ),
          ],
        ),
        child: isSelected
            ? Icon(
                Icons.check,
                color: theme == ReaderTheme.dark ? Colors.white : Colors.black,
              )
            : null,
      ),
    );
  }
}

class EmptySeriesMessage extends StatelessWidget {
  const EmptySeriesMessage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.collections_bookmark, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'No series detected',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          SizedBox(height: 8),
          Text(
            'Add EPUBs with series metadata to see them grouped here.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class EmptyGroupMessage extends StatelessWidget {
  final String title;
  final IconData icon;

  const EmptyGroupMessage({super.key, required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'No $title found',
            style: const TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          const Text(
            'Try scanning more folders in settings.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(32),
        children: [
          Text(
            'Library Folders',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.add_to_photos),
              title: const Text('Add Library Folder'),
              subtitle: const Text('Scan a local folder for EPUB files'),
              onTap: () async {
                String? selectedDirectory = await FilePicker.platform.getDirectoryPath();
                if (selectedDirectory != null && context.mounted) {
                  await ref.read(scannerServiceProvider.notifier).registerPath(selectedDirectory);
                  if (context.mounted) {
                    ref.read(libraryProvider.notifier).refresh();
                  }
                }
              },
            ),
          ),
          const SizedBox(height: 8),
          Consumer(
            builder: (context, ref, child) {
              final pathsAsync = ref.watch(libraryPathsProvider);
              return pathsAsync.when(
                data: (paths) {
                  if (paths.isEmpty) return const SizedBox.shrink();
                  return Column(
                    children: paths.map<Widget>((lp) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.folder),
                        title: Text(lp.path),
                        subtitle: lp.lastScanned != null 
                          ? Text('Last scanned: ${lp.lastScanned.toString().split('.')[0]}')
                          : const Text('Never scanned'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () async {
                            await ref.read(scannerServiceProvider.notifier).removePath(lp.id);
                            ref.invalidate(libraryPathsProvider);
                            ref.invalidate(libraryProvider);
                          },
                        ),
                      ),
                    )).toList(),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => Text('Error loading paths: $err'),
              );
            },
          ),
          const SizedBox(height: 32),
          Text(
            'Appearance',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Application Theme Mode'),
                  const SizedBox(height: 16),
                  Center(
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.system,
                          label: Text('System'),
                          icon: Icon(Icons.brightness_auto),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.light,
                          label: Text('Light'),
                          icon: Icon(Icons.light_mode),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.dark,
                          label: Text('Dark'),
                          icon: Icon(Icons.dark_mode),
                        ),
                      ],
                      selected: {ref.watch(themeModeProvider)},
                      onSelectionChanged: (Set<ThemeMode> newSelection) {
                        ref.read(themeModeProvider.notifier).state = newSelection.first;
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'Data Management',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.red),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: const Text('Reset Database', style: TextStyle(color: Colors.red)),
              subtitle: const Text('Remove all books and library folders'),
              onTap: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Reset Database?'),
                    content: const Text('This will remove all added books and library folders. This action cannot be undone.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: TextButton.styleFrom(foregroundColor: Colors.red),
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                );

                if (confirm == true && context.mounted) {
                  await ref.read(databaseServiceProvider.notifier).clearAllData();
                  
                  ref.invalidate(libraryProvider);
                  ref.invalidate(libraryPathsProvider);
                  
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Database has been reset')),
                    );
                  }
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyLibraryMessage extends StatelessWidget {
  const EmptyLibraryMessage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.library_add, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Your bookshelf is empty',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          SizedBox(height: 8),
          Text(
            'Add a folder in settings to start scanning for books.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const SidebarItem({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? colorScheme.primaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isActive ? colorScheme.onPrimaryContainer : colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 16),
              Text(
                label,
                style: TextStyle(
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  color: isActive ? colorScheme.onPrimaryContainer : colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends ConsumerWidget {
  final String label;
  final BookFilter filter;

  const _FilterChip({required this.label, required this.filter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentFilter = ref.watch(bookFilterStatusProvider);
    final isSelected = currentFilter == filter;
    final theme = Theme.of(context);

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          ref.read(bookFilterStatusProvider.notifier).set(filter);
        }
      },
      selectedColor: theme.colorScheme.primaryContainer,
      labelStyle: TextStyle(
        color: isSelected ? theme.colorScheme.onPrimaryContainer : theme.colorScheme.onSurfaceVariant,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }
}
