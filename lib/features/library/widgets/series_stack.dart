import 'dart:io';
import 'package:flutter/material.dart';
import 'package:lumina_book/features/library/models/book.dart';

class SeriesStack extends StatelessWidget {
  final String seriesName;
  final List<Book> books;
  final VoidCallback onTap;

  const SeriesStack({
    super.key,
    required this.seriesName,
    required this.books,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Display up to 3 covers in the stack
    final stackBooks = books.take(3).toList();
    
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  // Third book (bottom)
                  if (stackBooks.length > 2)
                    _PositionedCover(
                      book: stackBooks[2],
                      offset: const Offset(12, -8),
                      rotation: 0.1,
                      opacity: 0.4,
                    ),
                  // Second book
                  if (stackBooks.length > 1)
                    _PositionedCover(
                      book: stackBooks[1],
                      offset: const Offset(6, -4),
                      rotation: 0.05,
                      opacity: 0.7,
                    ),
                  // Primary book (top)
                  if (stackBooks.isNotEmpty)
                    _PositionedCover(
                      book: stackBooks[0],
                      offset: Offset.zero,
                      rotation: 0,
                      opacity: 1.0,
                    ),
                  
                  // Badge for count
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(51),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        '${books.length} Books',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              seriesName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Series',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PositionedCover extends StatelessWidget {
  final Book book;
  final Offset offset;
  final double rotation;
  final double opacity;

  const _PositionedCover({
    required this.book,
    required this.offset,
    required this.rotation,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Transform.translate(
      offset: offset,
      child: Transform.rotate(
        angle: rotation,
        child: Opacity(
          opacity: opacity,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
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
                    errorBuilder: (context, error, stackTrace) =>
                        _placeholder(theme),
                  )
                : _placeholder(theme),
          ),
        ),
      ),
    );
  }

  Widget _placeholder(ThemeData theme) {
    // Generate a consistent color based on the title
    final hash = book.title.hashCode;
    final hue = (hash % 360).toDouble();
    final color = HSVColor.fromAHSV(1.0, hue, 0.4, 0.6).toColor();
    final secondaryColor = HSVColor.fromAHSV(1.0, (hue + 40) % 360, 0.5, 0.4).toColor();

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, secondaryColor],
        ),
      ),
      padding: const EdgeInsets.all(12),
      child: Stack(
        children: [
          Positioned(
            right: -15,
            bottom: -15,
            child: Opacity(
              opacity: 0.1,
              child: Icon(
                Icons.menu_book,
                size: 100,
                color: Colors.white,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Text(
                book.title.toUpperCase(),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Georgia',
                  letterSpacing: 1.1,
                  height: 1.1,
                  shadows: [
                    Shadow(
                      color: Colors.black26,
                      offset: Offset(0, 1),
                      blurRadius: 2,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
