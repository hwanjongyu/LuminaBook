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
  Timer? _hideControlsTimer;
  bool _showControls = true;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    
    _epubController = EpubController(
      document: EpubDocument.openFile(File(widget.book.filePath)),
      epubCfi: widget.book.lastLocation,
    );

    // 세션 시작
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(readerNotifierProvider.notifier).startSession(widget.book);
    });

    // Auto-save
    _autoSaveTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (mounted) {
        final cfi = _epubController.generateEpubCfi();
        ref.read(readerNotifierProvider.notifier).saveProgress(cfi);
      }
    });

    _startHideTimer();
  }

  void _startHideTimer() {
    _hideControlsTimer?.cancel();
    _hideControlsTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && _showControls) {
        setState(() => _showControls = false);
      }
    });
  }

  void _handleUserInteraction() {
    if (!_showControls) {
      setState(() => _showControls = true);
    }
    _startHideTimer();
  }

  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    _hideControlsTimer?.cancel();
    _epubController.dispose();
    super.dispose();
  }

  void _handleClose() {
    final cfi = _epubController.generateEpubCfi();
    ref.read(readerNotifierProvider.notifier).endSession(cfi);
    Navigator.of(context).pop();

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
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: AnimatedOpacity(
          opacity: _showControls ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 300),
          child: _showControls ? AppBar(
            backgroundColor: Theme.of(context).colorScheme.surface.withAlpha(200),
            surfaceTintColor: Colors.transparent,
            flexibleSpace: Container(
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.black12, width: 0.5)),
              ),
            ),
            title: EpubViewActualChapter(
              controller: _epubController,
              builder: (chapterValue) => Text(
                chapterValue?.chapter?.Title?.trim() ?? widget.book.title,
                style: const TextStyle(fontSize: 16),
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
          ) : const SizedBox.shrink(),
        ),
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
      body: MouseRegion(
        onHover: (_) => _handleUserInteraction(),
        child: Consumer(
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

            return Stack(
              children: [
                Container(
                  color: bgColor,
                  child: EpubView(
                    controller: _epubController,
                    builders: EpubViewBuilders<DefaultBuilderOptions>(
                      options: DefaultBuilderOptions(
                        textStyle: TextStyle(
                          fontSize: fontSize,
                          color: textColor,
                          fontFamily: 'Georgia',
                          height: 1.6,
                        ),
                      ),
                      loaderBuilder: (_) => const Center(child: CircularProgressIndicator()),
                      chapterDividerBuilder: (_) => Divider(color: textColor.withAlpha(30)),
                    ),
                  ),
                ),
                // Sleek Bottom Progress Bar - Using constant style to avoid build errors
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: AnimatedOpacity(
                    opacity: _showControls ? 1.0 : 0.2,
                    duration: const Duration(milliseconds: 300),
                    child: Container(
                      height: 4,
                      color: Colors.transparent,
                      child: LinearProgressIndicator(
                        value: null, // Indeterminate for now to avoid errors
                        backgroundColor: Colors.transparent,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).colorScheme.primary.withAlpha(150),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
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
