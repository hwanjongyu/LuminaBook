import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lumina_book/features/library/models/book.dart';
import 'package:lumina_book/features/library/widgets/metadata_edit_form.dart';

class BookDetailOverlay extends StatefulWidget {
  final Book book;
  final VoidCallback onClose;
  final StateProvider<Book?> selectedBookProvider;

  const BookDetailOverlay({
    super.key, 
    required this.book, 
    required this.onClose,
    required this.selectedBookProvider,
  });

  @override
  State<BookDetailOverlay> createState() => _BookDetailOverlayState();
}

class _BookDetailOverlayState extends State<BookDetailOverlay> {
  bool _isEditing = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenSize = MediaQuery.of(context).size;
    final isNarrow = screenSize.width < 900;
    
    return Material(
      color: Colors.black.withAlpha(150),
      child: InkWell(
        onTap: widget.onClose,
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        child: Center(
          child: InkWell(
            onTap: () {}, // Catch taps to prevent closing
            overlayColor: WidgetStateProperty.all(Colors.transparent),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: isNarrow ? screenSize.width * 0.9 : 950,
                  height: isNarrow ? screenSize.height * 0.85 : 650,
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface.withAlpha(200),
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(
                      color: theme.colorScheme.outlineVariant.withAlpha(120),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(120),
                        blurRadius: 50,
                        offset: const Offset(0, 20),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Header Toolbar
                      Row(
                        children: [
                          Text(
                            _isEditing ? 'Edit Metadata' : 'Book Details',
                            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const Spacer(),
                          if (!_isEditing)
                            IconButton.filledTonal(
                              onPressed: () => setState(() => _isEditing = true),
                              icon: const Icon(Icons.edit_rounded, size: 20),
                              tooltip: 'Edit Metadata',
                            ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: widget.onClose,
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: _isEditing
                              ? MetadataEditForm(
                                  key: const ValueKey('edit_form'),
                                  book: widget.book,
                                  onCancel: () => setState(() => _isEditing = false),
                                  onSaved: () {
                                    setState(() => _isEditing = false);
                                    // The LibraryProvider.refresh() handles the UI update
                                  },
                                )
                              : isNarrow 
                                  ? _buildNarrowLayout(context, theme)
                                  : _buildWideLayout(context, theme),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWideLayout(BuildContext context, ThemeData theme) {
    return Row(
      children: [
        _buildCover(theme, width: 300),
        const SizedBox(width: 48),
        Expanded(
          child: _buildDetails(context, theme),
        ),
      ],
    );
  }

  Widget _buildNarrowLayout(BuildContext context, ThemeData theme) {
    return Column(
      children: [
        Expanded(
          flex: 4,
          child: _buildCover(theme),
        ),
        const SizedBox(height: 24),
        Expanded(
          flex: 6,
          child: _buildDetails(context, theme),
        ),
      ],
    );
  }

  Widget _buildCover(ThemeData theme, {double? width}) {
    return Hero(
      tag: 'book_cover_${widget.book.id}',
      child: Container(
        width: width,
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
        child: widget.book.coverPath != null
            ? Image.file(
                File(widget.book.coverPath!),
                fit: BoxFit.cover,
                cacheHeight: 600,
              )
            : Container(
                color: theme.colorScheme.primaryContainer,
                child: const Icon(Icons.book, size: 64),
              ),
      ),
    );
  }

  Widget _buildDetails(BuildContext context, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.book.title,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        Text(
          widget.book.author ?? 'Unknown Author',
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 24),
        if (widget.book.summary != null) ...[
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
                widget.book.summary!,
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
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            ElevatedButton.icon(
              onPressed: () {
                context.push('/reader', extra: widget.book);
              },
              icon: const Icon(Icons.menu_book),
              label: const Text('Read Now'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            OutlinedButton(
              onPressed: widget.onClose,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Close'),
            ),
          ],
        ),
      ],
    );
  }
}
