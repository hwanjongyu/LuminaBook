import 'dart:ui';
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
    final theme = Theme.of(context);

    return Stack(
      children: [
        Scaffold(
          body: Row(
            children: [
              // Sidebar with Glassmorphism
              ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    width: 260,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface.withAlpha(180),
                      border: Border(
                        right: BorderSide(
                          color: theme.colorScheme.outlineVariant.withAlpha(100),
                          width: 1,
                        ),
                      ),
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 64),
                        Text(
                          'LuminaBook',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 48),
                        SidebarItem(
                          icon: Icons.library_books_rounded,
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
                          icon: Icons.collections_bookmark_rounded,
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
                          icon: Icons.person_rounded,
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
                          icon: Icons.category_rounded,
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
                          icon: Icons.bar_chart_rounded,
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
                              padding: const EdgeInsets.all(16),
                              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceContainerLow.withAlpha(150),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: theme.colorScheme.outlineVariant.withAlpha(80)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: theme.colorScheme.primary,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      const Text('Scanning...', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    progress.currentFileName,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 10),
                                  LinearProgressIndicator(
                                    value: progress.totalFiles > 0 
                                        ? progress.processedFiles / progress.totalFiles 
                                        : null,
                                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${progress.processedFiles} / ${progress.totalFiles} books',
                                    style: theme.textTheme.labelSmall?.copyWith(fontSize: 10, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        SidebarItem(
                          icon: Icons.settings_rounded,
                          label: 'Settings',
                          isActive: activeIndex == 5,
                          onTap: () => _onTap(5),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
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
