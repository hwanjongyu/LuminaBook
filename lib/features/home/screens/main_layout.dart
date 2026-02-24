import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lumina_book/features/home/widgets/sidebar_item.dart';
import 'package:lumina_book/features/library/models/book.dart';
import 'package:lumina_book/features/library/screens/library_view.dart';
import 'package:lumina_book/features/library/services/scanner_service.dart';
import 'package:lumina_book/features/library/widgets/book_detail_overlay.dart';
import 'package:lumina_book/features/settings/screens/settings_page.dart';
import 'package:lumina_book/features/stats/screens/stats_view.dart';

// 전역 Provider 정의 (main.dart에서 이리로 이동)
final activeTabProvider = StateProvider<String>((ref) => 'All Books');
final selectedSeriesProvider = StateProvider<String?>((ref) => null);
final selectedAuthorProvider = StateProvider<String?>((ref) => null);
final selectedGenreProvider = StateProvider<String?>((ref) => null);
final selectedBookProvider = StateProvider<Book?>((ref) => null);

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
                    ),
                    SidebarItem(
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
                          : LibraryView(
                              activeTabProvider: activeTabProvider,
                              selectedSeriesProvider: selectedSeriesProvider,
                              selectedAuthorProvider: selectedAuthorProvider,
                              selectedGenreProvider: selectedGenreProvider,
                              selectedBookProvider: selectedBookProvider,
                            ),
                ),
              ),
            ],
          ),
        ),
        if (selectedBook != null)
          BookDetailOverlay(
            book: selectedBook,
            selectedBookProvider: selectedBookProvider,
            onClose: () => ref.read(selectedBookProvider.notifier).state = null,
          ),
      ],
    );
  }
}
