import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lumina_book/features/home/widgets/sidebar_item.dart';
import 'package:lumina_book/features/library/models/book.dart';
import 'package:lumina_book/features/library/services/scanner_service.dart';
import 'package:lumina_book/features/library/widgets/book_detail_overlay.dart';

// 전역 Provider 정의 (선택 상태 관리는 유지)
final selectedSeriesProvider = StateProvider<String?>((ref) => null);
final selectedAuthorProvider = StateProvider<String?>((ref) => null);
final selectedGenreProvider = StateProvider<String?>((ref) => null);
final selectedBookProvider = StateProvider<Book?>((ref) => null);

class MainLayout extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const MainLayout({
    super.key,
    required this.navigationShell,
  });

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedBook = ref.watch(selectedBookProvider);
    final activeIndex = navigationShell.currentIndex;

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
                      isActive: activeIndex == 0,
                      onTap: () {
                        ref.read(selectedSeriesProvider.notifier).state = null;
                        ref.read(selectedAuthorProvider.notifier).state = null;
                        ref.read(selectedGenreProvider.notifier).state = null;
                        _onTap(0);
                      },
                    ),
                    SidebarItem(
                      icon: Icons.collections_bookmark,
                      label: 'Series',
                      isActive: activeIndex == 1,
                      onTap: () {
                        ref.read(selectedSeriesProvider.notifier).state = null;
                        ref.read(selectedAuthorProvider.notifier).state = null;
                        ref.read(selectedGenreProvider.notifier).state = null;
                        _onTap(1);
                      },
                    ),
                    SidebarItem(
                      icon: Icons.person,
                      label: 'Authors',
                      isActive: activeIndex == 2,
                      onTap: () {
                        ref.read(selectedSeriesProvider.notifier).state = null;
                        ref.read(selectedAuthorProvider.notifier).state = null;
                        ref.read(selectedGenreProvider.notifier).state = null;
                        _onTap(2);
                      },
                    ),
                    SidebarItem(
                      icon: Icons.category,
                      label: 'Genres',
                      isActive: activeIndex == 3,
                      onTap: () {
                        ref.read(selectedSeriesProvider.notifier).state = null;
                        ref.read(selectedAuthorProvider.notifier).state = null;
                        ref.read(selectedGenreProvider.notifier).state = null;
                        _onTap(3);
                      },
                    ),
                    SidebarItem(
                      icon: Icons.bar_chart,
                      label: 'Stats',
                      isActive: activeIndex == 4,
                      onTap: () => _onTap(4),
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
                      isActive: activeIndex == 5,
                      onTap: () => _onTap(5),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
              // Main Content Area
              Expanded(
                child: navigationShell,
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
