import 'dart:async';
import 'dart:io';
import 'package:epub_view/epub_view.dart' hide Image;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lumina_book/features/library/models/book.dart';
import 'package:lumina_book/features/library/providers/library_provider.dart';

enum ReaderTheme { light, sepia, dark }

final readerThemeProvider = StateProvider<ReaderTheme>((ref) => ReaderTheme.light);
final readerFontSizeProvider = StateProvider<double>((ref) => 18.0);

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
    // 이 부분은 나중에 selectedBookProvider를 관리하는 곳에서 처리해야 하므로 일단 유지
    // Future.delayed(const Duration(milliseconds: 300), ...)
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
              onPressed: () {
                _handleClose();
                // selectedBookProvider를 null로 만드는 로직은 호출부에서 처리하도록 콜백을 넘기거나
                // 이곳에서 직접 처리하기 위해 selectedBookProvider를 임포트해야 함.
                // 일단은 main.dart의 구조를 따라가기 위해 임포트가 필요함.
              },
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
                ReaderThemeOption(
                  theme: ReaderTheme.light,
                  color: Colors.white,
                  isSelected: ref.watch(readerThemeProvider) == ReaderTheme.light,
                  onTap: () => ref.read(readerThemeProvider.notifier).state = ReaderTheme.light,
                ),
                ReaderThemeOption(
                  theme: ReaderTheme.sepia,
                  color: const Color(0xFFF4ECD8),
                  isSelected: ref.watch(readerThemeProvider) == ReaderTheme.sepia,
                  onTap: () => ref.read(readerThemeProvider.notifier).state = ReaderTheme.sepia,
                ),
                ReaderThemeOption(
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

class ReaderThemeOption extends StatelessWidget {
  final ReaderTheme theme;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const ReaderThemeOption({
    super.key,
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
