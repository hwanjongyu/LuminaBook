import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lumina_book/core/theme/app_theme.dart';
import 'package:lumina_book/features/library/providers/library_provider.dart';
import 'package:lumina_book/features/library/services/scanner_service.dart';
import 'package:lumina_book/features/library/widgets/book_card.dart';
import 'package:lumina_book/features/library/models/book.dart';
import 'package:lumina_book/features/library/widgets/series_stack.dart';
import 'package:epub_view/epub_view.dart';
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

class LuminaApp extends ConsumerWidget {
  const LuminaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'LuminaBook',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const MainLayout(),
    );
  }
}

final activeTabProvider = StateProvider<String>((ref) => 'All Books');
final selectedSeriesProvider = StateProvider<String?>((ref) => null);
final selectedBookProvider = StateProvider<Book?>((ref) => null);

class MainLayout extends ConsumerWidget {
  const MainLayout({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTab = ref.watch(activeTabProvider);
    final selectedBook = ref.watch(selectedBookProvider);

    if (selectedBook != null) {
      return ReaderView(book: selectedBook);
    }
    
    return Scaffold(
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
                    ref.read(activeTabProvider.notifier).state = 'All Books';
                  },
                ),
                SidebarItem(
                  icon: Icons.collections_bookmark,
                  label: 'Series',
                  isActive: activeTab == 'Series',
                  onTap: () {
                    ref.read(selectedSeriesProvider.notifier).state = null;
                    ref.read(activeTabProvider.notifier).state = 'Series';
                  },
                ),
                SidebarItem(
                  icon: Icons.person,
                  label: 'Authors',
                  isActive: activeTab == 'Authors',
                  onTap: () => ref.read(activeTabProvider.notifier).state = 'Authors',
                ),
                SidebarItem(
                  icon: Icons.category,
                  label: 'Genres',
                  isActive: activeTab == 'Genres',
                  onTap: () => ref.read(activeTabProvider.notifier).state = 'Genres',
                ),
                const Spacer(),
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
              child: activeTab == 'Settings' ? const SettingsPage() : const LibraryView(),
            ),
          ),
        ],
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
    final theme = Theme.of(context);

    if (selectedSeries != null) {
      return _buildSeriesDetailView(context, ref, selectedSeries);
    }

    if (activeTab == 'Series') {
      return _buildSeriesView(context, ref);
    }

    final libraryAsync = ref.watch(libraryProvider);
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
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () => ref.read(libraryProvider.notifier).refresh(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: libraryAsync.when(
              data: (books) {
                if (books.isEmpty) {
                  return const EmptyLibraryMessage();
                }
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

class ReaderView extends StatefulWidget {
  final Book book;

  const ReaderView({super.key, required this.book});

  @override
  State<ReaderView> createState() => _ReaderViewState();
}

class _ReaderViewState extends State<ReaderView> {
  late EpubController _epubController;

  @override
  void initState() {
    super.initState();
    _epubController = EpubController(
      document: EpubDocument.openFile(File(widget.book.filePath)),
    );
  }

  @override
  void dispose() {
    _epubController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        return Scaffold(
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
              onPressed: () => ref.read(selectedBookProvider.notifier).state = null,
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () {
                  Scaffold.of(context).openEndDrawer();
                },
              ),
            ],
          ),
          endDrawer: Drawer(
            child: EpubViewTableOfContents(
              controller: _epubController,
            ),
          ),
          body: EpubView(
            controller: _epubController,
            builders: EpubViewBuilders<DefaultBuilderOptions>(
              options: const DefaultBuilderOptions(),
              chapterDividerBuilder: (_) => const Divider(),
            ),
          ),
        );
      },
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
                  // Trigger scan
                  await ref.read(scannerServiceProvider.notifier).scanFolder(selectedDirectory);
                  // Refresh library
                  if (context.mounted) {
                    ref.read(libraryProvider.notifier).refresh();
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
