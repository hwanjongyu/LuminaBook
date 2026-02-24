import 'dart:async';
import 'dart:io';
import 'package:epub_view/epub_view.dart' hide Image;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lumina_book/features/home/screens/main_layout.dart';
import 'package:lumina_book/features/library/models/book.dart';
import 'package:lumina_book/features/library/providers/library_provider.dart';
import 'package:lumina_book/features/reader/models/reader_settings.dart';
import 'package:lumina_book/features/reader/providers/reader_provider.dart';
import 'package:lumina_book/features/settings/providers/settings_provider.dart';

class ReaderView extends ConsumerStatefulWidget {
  final Book book;

  const ReaderView({super.key, required this.book});

  @override
  ConsumerState<ReaderView> createState() => _ReaderViewState();
}

class _ReaderViewState extends ConsumerState<ReaderView> {
  late EpubController _epubController;
  Timer? _autoSaveTimer;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    
    _epubController = EpubController(
      document: EpubDocument.openFile(File(widget.book.filePath)),
      epubCfi: widget.book.lastLocation,
    );

    // 세션 시작 (비즈니스 로직 분리)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(readerNotifierProvider.notifier).startSession(widget.book);
    });

    // Auto-save every 10 seconds (CFI를 가져오기 위해 위젯에 유지)
    _autoSaveTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (mounted) {
        final cfi = _epubController.generateEpubCfi();
        ref.read(readerNotifierProvider.notifier).saveProgress(cfi);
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
    ref.read(readerNotifierProvider.notifier).endSession(cfi);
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
              final settingsAsync = ref.watch(settingsProvider);
              final settings = settingsAsync.valueOrNull;
              final theme = settings?.readerTheme ?? ReaderTheme.light;
              final fontSize = settings?.readerFontSize ?? 18.0;
              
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

  void _showThemeSettings(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reader Settings'),
        content: Consumer(
          builder: (context, ref, child) {
            final settingsAsync = ref.watch(settingsProvider);
            final settings = settingsAsync.valueOrNull;
            final currentTheme = settings?.readerTheme ?? ReaderTheme.light;
            final currentFontSize = settings?.readerFontSize ?? 18.0;

            return Column(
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
                      isSelected: currentTheme == ReaderTheme.light,
                      onTap: () => ref.read(settingsProvider.notifier).setReaderTheme(ReaderTheme.light),
                    ),
                    ReaderThemeOption(
                      theme: ReaderTheme.sepia,
                      color: const Color(0xFFF4ECD8),
                      isSelected: currentTheme == ReaderTheme.sepia,
                      onTap: () => ref.read(settingsProvider.notifier).setReaderTheme(ReaderTheme.sepia),
                    ),
                    ReaderThemeOption(
                      theme: ReaderTheme.dark,
                      color: const Color(0xFF121212),
                      isSelected: currentTheme == ReaderTheme.dark,
                      onTap: () => ref.read(settingsProvider.notifier).setReaderTheme(ReaderTheme.dark),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                const Text('Font Size'),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove),
                      onPressed: () => ref.read(settingsProvider.notifier).setReaderFontSize(currentFontSize > 12 ? currentFontSize - 2 : currentFontSize),
                    ),
                    Expanded(
                      child: Text(
                        currentFontSize.toInt().toString(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () => ref.read(settingsProvider.notifier).setReaderFontSize(currentFontSize < 40 ? currentFontSize + 2 : currentFontSize),
                    ),
                  ],
                ),
              ],
            );
          },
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
