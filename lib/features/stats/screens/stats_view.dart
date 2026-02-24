import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lumina_book/features/library/models/book.dart';
import 'package:lumina_book/features/library/providers/library_provider.dart';

class StatsView extends ConsumerWidget {
  const StatsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return ref.watch(libraryProvider).when(
      data: (books) {
        final totalSeconds = books.fold<int>(0, (sum, book) => sum + book.readingTime);
        final totalBooks = books.length;
        final finishedBooks = books.where((b) => b.isRead).length;
        
        final hours = totalSeconds ~/ 3600;
        final minutes = (totalSeconds % 3600) ~/ 60;

        // Top books by reading time
        final topBooks = List<Book>.from(books)
          ..sort((a, b) => b.readingTime.compareTo(a.readingTime));
        final displayedTopBooks = topBooks.where((b) => b.readingTime > 0).take(5).toList();

        return Container(
          color: theme.colorScheme.surface,
          child: ListView(
            padding: const EdgeInsets.all(48),
            children: [
              Text(
                'Reading Statistics',
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 48),
              Row(
                children: [
                  StatCard(
                    title: 'Total Time',
                    value: hours > 0 ? '${hours}h ${minutes}m' : '${minutes}m',
                    icon: Icons.timer,
                    color: Colors.blue,
                  ),
                  const SizedBox(width: 24),
                  StatCard(
                    title: 'Books Finished',
                    value: '$finishedBooks / $totalBooks',
                    icon: Icons.check_circle,
                    color: Colors.green,
                  ),
                ],
              ),
              const SizedBox(height: 64),
              if (displayedTopBooks.isNotEmpty) ...[
                Text(
                  'Most Read Books',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                ...displayedTopBooks.map((book) {
                  final bHours = book.readingTime ~/ 3600;
                  final bMins = (book.readingTime % 3600) ~/ 60;
                  final timeStr = bHours > 0 ? '${bHours}h ${bMins}m' : '${bMins}m';
                  
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 40,
                      height: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        image: book.coverPath != null 
                            ? DecorationImage(
                                image: FileImage(File(book.coverPath!)),
                                fit: BoxFit.cover,
                              )
                            : null,
                        color: theme.colorScheme.surfaceContainerHighest,
                      ),
                      child: book.coverPath == null ? const Icon(Icons.book, size: 20) : null,
                    ),
                    title: Text(book.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(book.author ?? 'Unknown Author'),
                    trailing: Text(
                      timeStr,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }),
              ],
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }
}

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withAlpha(30),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 24),
            Text(
              value,
              style: theme.textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
