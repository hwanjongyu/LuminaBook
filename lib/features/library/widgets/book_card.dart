import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lumina_book/features/library/models/book.dart';
import 'package:lumina_book/features/library/providers/library_provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';

class BookCard extends ConsumerStatefulWidget {
  final Book book;
  final VoidCallback onTap;

  const BookCard({
    super.key,
    required this.book,
    required this.onTap,
  });

  @override
  ConsumerState<BookCard> createState() => _BookCardState();
}

class _BookCardState extends ConsumerState<BookCard> {
  bool _isHovered = false;

  Future<void> _handleMenuAction(String action, ThemeData theme) async {
    if (!mounted) return;

    switch (action) {
      case 'open_folder':
        final file = File(widget.book.filePath);
        final directory = file.parent.path;
        final uri = Uri.directory(directory);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
        }
        break;
      case 'toggle_read':
        ref.read(libraryProvider.notifier).toggleReadStatus(widget.book);
        break;
      case 'delete':
        final colorScheme = theme.colorScheme;
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Remove Book?'),
            content: const Text('Are you sure you want to remove this book from your library? The file will not be deleted.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(foregroundColor: colorScheme.error),
                child: const Text('Remove'),
              ),
            ],
          ),
        );
        
        if (confirm == true && mounted) {
          ref.read(libraryProvider.notifier).removeBook(widget.book.id);
        }
        break;
    }
  }

  void _showContextMenu(BuildContext context, Offset globalPosition) async {
    final theme = Theme.of(context);
    final RenderBox overlay = Overlay.of(context).context.findRenderObject() as RenderBox;

    final result = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        globalPosition & const Size(40, 40),
        Offset.zero & overlay.size,
      ),
      items: [
        const PopupMenuItem(
          value: 'open_folder',
          child: ListTile(
            leading: Icon(Icons.folder_open, size: 20),
            title: Text('Open in Folder'),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
        ),
        PopupMenuItem(
          value: 'toggle_read',
          child: ListTile(
            leading: Icon(
              widget.book.isRead ? Icons.bookmark_remove : Icons.bookmark_added,
              size: 20,
            ),
            title: Text(widget.book.isRead ? 'Mark as Unread' : 'Mark as Read'),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'delete',
          child: ListTile(
            leading: Icon(Icons.delete_outline, color: theme.colorScheme.error, size: 20),
            title: Text('Remove from Library', style: TextStyle(color: theme.colorScheme.error)),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
        ),
      ],
    );

    if (result != null) {
      await _handleMenuAction(result, theme);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        onSecondaryTapDown: (details) => _showContextMenu(context, details.globalPosition),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AnimatedScale(
                scale: _isHovered ? 1.05 : 1.0,
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                child: Hero(
                  tag: 'book_cover_${widget.book.id}',
                  child: Stack(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _isHovered 
                              ? theme.colorScheme.primary.withAlpha(128) 
                              : Colors.transparent,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _isHovered 
                                ? theme.colorScheme.primary.withAlpha(51) 
                                : Colors.black.withAlpha(51),
                              blurRadius: _isHovered ? 24 : 12,
                              offset: _isHovered ? const Offset(0, 8) : const Offset(0, 4),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: widget.book.coverPath != null
                            ? Image.file(
                                File(widget.book.coverPath!),
                                fit: BoxFit.cover,
                                // Optimization: Decode image to a smaller size matching the grid
                                cacheHeight: 400, 
                                errorBuilder: (context, error, stackTrace) =>
                                    _placeholder(theme),
                              )
                            : _placeholder(theme),
                      ),
                      // Progress overlay
                      if (widget.book.progress != null && widget.book.progress! > 0)
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.black26,
                              borderRadius: const BorderRadius.only(
                                bottomLeft: Radius.circular(12),
                                bottomRight: Radius.circular(12),
                              ),
                            ),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: widget.book.progress!.clamp(0.0, 1.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                          ),
                        ),
                      // Read badge
                      if (widget.book.isRead)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              shape: BoxShape.circle,
                              boxShadow: const [
                                BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
                              ],
                            ),
                            child: const Icon(Icons.check, color: Colors.white, size: 14),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: theme.textTheme.titleMedium!.copyWith(
                fontWeight: FontWeight.bold,
                color: _isHovered ? theme.colorScheme.primary : theme.colorScheme.onSurface,
              ),
              child: Text(
                widget.book.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (widget.book.author != null)
              Text(
                widget.book.author!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder(ThemeData theme) {
    // Generate a consistent color based on the title
    final hash = widget.book.title.hashCode;
    final hue = (hash % 360).toDouble();
    final color = HSVColor.fromAHSV(1.0, hue, 0.4, 0.6).toColor();
    final secondaryColor = HSVColor.fromAHSV(1.0, (hue + 40) % 360, 0.5, 0.4).toColor();

    return Shimmer.fromColors(
      baseColor: color,
      highlightColor: color.withAlpha(200),
      period: const Duration(milliseconds: 2000),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, secondaryColor],
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            // Subtle pattern
            Positioned(
              right: -20,
              bottom: -20,
              child: Opacity(
                opacity: 0.1,
                child: const Icon(
                  Icons.menu_book,
                  size: 150,
                  color: Colors.white,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                Text(
                  widget.book.title.toUpperCase(),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'Georgia',
                    letterSpacing: 1.2,
                    height: 1.2,
                    shadows: [
                      Shadow(
                        color: Colors.black26,
                        offset: Offset(0, 2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                if (widget.book.author != null) ...[
                  Container(
                    width: 30,
                    height: 2,
                    color: Colors.white54,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.book.author!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
