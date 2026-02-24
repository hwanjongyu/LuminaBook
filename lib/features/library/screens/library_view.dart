import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lumina_book/core/widgets/staggered_fade_in_item.dart';
import 'package:lumina_book/features/home/screens/main_layout.dart';
import 'package:lumina_book/features/library/models/book.dart';
import 'package:lumina_book/features/library/providers/library_provider.dart';
import 'package:lumina_book/features/library/widgets/book_card.dart';
import 'package:lumina_book/features/library/widgets/series_stack.dart';

class LibraryView extends ConsumerWidget {
  final String tab;

  const LibraryView({
    super.key,
    required this.tab,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedSeries = ref.watch(selectedSeriesProvider);
    final selectedAuthor = ref.watch(selectedAuthorProvider);
    final selectedGenre = ref.watch(selectedGenreProvider);
    final theme = Theme.of(context);

    if (selectedSeries != null) {
      return _buildSeriesDetailView(context, ref, selectedSeries);
    }
    
    if (selectedAuthor != null) {
      return _buildGroupDetailView(context, ref, 'Author', selectedAuthor, authorGroupsProvider, selectedAuthorProvider);
    }

    if (selectedGenre != null) {
      return _buildGroupDetailView(context, ref, 'Genre', selectedGenre, genreGroupsProvider, selectedGenreProvider);
    }

    if (tab == 'Series') {
      return _buildSeriesView(context, ref);
    }
    
    if (tab == 'Authors') {
      return _buildAuthorsView(context, ref);
    }

    if (tab == 'Genres') {
      return _buildGenresView(context, ref);
    }

    return Container(
      color: theme.colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 48),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Row(
              children: [
                Text(
                  'Your Library',
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Container(
                  width: 300,
                  height: 45,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    onChanged: (value) => ref.read(searchQueryProvider.notifier).set(value),
                    decoration: const InputDecoration(
                      hintText: 'Search title, author, series...',
                      prefixIcon: Icon(Icons.search),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () => ref.read(libraryProvider.notifier).refresh(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Row(
              children: [
                const FilterChipWidget(label: 'All', filter: BookFilter.all),
                const SizedBox(width: 12),
                const FilterChipWidget(label: 'Unread', filter: BookFilter.unread),
                const SizedBox(width: 12),
                const FilterChipWidget(label: 'Read', filter: BookFilter.read),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Consumer(
              builder: (context, ref, child) {
                final query = ref.watch(searchQueryProvider);
                final filteredBooksAsync = ref.watch(filteredBooksProvider);

                return filteredBooksAsync.when(
                  data: (books) {
                    if (books.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off, size: 64, color: theme.colorScheme.outline),
                            const SizedBox(height: 16),
                            Text(
                              query.isEmpty ? 'Your library is empty' : 'No books found for "$query"',
                              style: theme.textTheme.titleMedium,
                            ),
                          ],
                        ),
                      );
                    }

                    if (query.isNotEmpty) {
                      return GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 200,
                          childAspectRatio: 0.65,
                          crossAxisSpacing: 24,
                          mainAxisSpacing: 32,
                        ),
                        itemCount: books.length,
                        itemBuilder: (context, index) {
                          final book = books[index];
                          return StaggeredFadeInItem(
                            index: index,
                            child: BookCard(
                              book: book,
                              onTap: () => ref.read(selectedBookProvider.notifier).state = book,
                            ),
                          );
                        },
                      );
                    }

                    final recentBooksList = ref.watch(recentBooksProvider).valueOrNull ?? [];

                    return ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
                      children: [
                        if (recentBooksList.isNotEmpty) ...[
                          Text(
                            'Continue Reading',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 240,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: recentBooksList.length,
                              separatorBuilder: (context, index) => const SizedBox(width: 24),
                              itemBuilder: (context, index) {
                                final book = recentBooksList[index];
                                return SizedBox(
                                  width: 140,
                                  child: BookCard(
                                    book: book,
                                    onTap: () => ref.read(selectedBookProvider.notifier).state = book,
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 48),
                        ],
                        Text(
                          'All Books',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 200,
                            childAspectRatio: 0.65,
                            crossAxisSpacing: 24,
                            mainAxisSpacing: 32,
                          ),
                          itemCount: books.length,
                          itemBuilder: (context, index) {
                            final book = books[index];
                            return StaggeredFadeInItem(
                              index: index,
                              child: BookCard(
                                book: book,
                                onTap: () {
                                  ref.read(selectedBookProvider.notifier).state = book;
                                },
                              ),
                            );
                          },
                        ),
                      ],
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Center(child: Text('Error: $err')),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuthorsView(BuildContext context, WidgetRef ref) {
    return _buildGroupedGridView(
      context, 
      ref, 
      'Authors', 
      authorGroupsProvider, 
      selectedAuthorProvider,
      Icons.person,
    );
  }

  Widget _buildGenresView(BuildContext context, WidgetRef ref) {
    return _buildGroupedGridView(
      context, 
      ref, 
      'Genres', 
      genreGroupsProvider, 
      selectedGenreProvider,
      Icons.category,
    );
  }

  Widget _buildGroupedGridView(
    BuildContext context, 
    WidgetRef ref, 
    String title, 
    ProviderListenable<AsyncValue<Map<String, List<Book>>>> provider,
    StateProvider<String?> selectedProvider,
    IconData icon,
  ) {
    final groupsAsync = ref.watch(provider);
    final theme = Theme.of(context);

    return Container(
      color: theme.colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 48),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Text(
              title,
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: groupsAsync.when(
              data: (groups) {
                if (groups.isEmpty) {
                  return EmptyGroupMessage(title: title, icon: icon);
                }
                final names = groups.keys.toList()..sort();
                return GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 250,
                    childAspectRatio: 1.5,
                    crossAxisSpacing: 24,
                    mainAxisSpacing: 24,
                  ),
                  itemCount: names.length,
                  itemBuilder: (context, index) {
                    final name = names[index];
                    final count = groups[name]!.length;
                    return Card(
                      elevation: 0,
                      color: theme.colorScheme.surfaceContainerLow,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: theme.colorScheme.outlineVariant),
                      ),
                      child: InkWell(
                        onTap: () => ref.read(selectedProvider.notifier).state = name,
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                name,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$count ${count == 1 ? 'book' : 'books'}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupDetailView(
    BuildContext context, 
    WidgetRef ref, 
    String type,
    String name, 
    ProviderListenable<AsyncValue<Map<String, List<Book>>>> provider,
    StateProvider<String?> selectedProvider,
  ) {
    final groupsAsync = ref.watch(provider);
    final theme = Theme.of(context);

    return Container(
      color: theme.colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 48),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => ref.read(selectedProvider.notifier).state = null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '$type Collection',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: groupsAsync.when(
              data: (groups) {
                final books = groups[name] ?? [];
                if (books.isEmpty) return const Center(child: Text('No books found.'));

                return GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 200,
                    childAspectRatio: 0.65,
                    crossAxisSpacing: 24,
                    mainAxisSpacing: 32,
                  ),
                  itemCount: books.length,
                  itemBuilder: (context, index) {
                    final book = books[index];
                    return BookCard(
                      book: book,
                      onTap: () {
                        ref.read(selectedBookProvider.notifier).state = book;
                      },
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeriesView(BuildContext context, WidgetRef ref) {
    final seriesAsync = ref.watch(seriesGroupsProvider);
    final theme = Theme.of(context);

    return Container(
      color: theme.colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 48),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Text(
              'Book Series',
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: seriesAsync.when(
              data: (groups) {
                if (groups.isEmpty) {
                  return const EmptySeriesMessage();
                }
                final seriesList = groups.keys.toList();
                return GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 32,
                    mainAxisSpacing: 32,
                  ),
                  itemCount: seriesList.length,
                  itemBuilder: (context, index) {
                    final seriesName = seriesList[index];
                    final books = groups[seriesName]!;
                    return SeriesStack(
                      seriesName: seriesName,
                      books: books,
                      onTap: () {
                        ref.read(selectedSeriesProvider.notifier).state = seriesName;
                      },
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeriesDetailView(BuildContext context, WidgetRef ref, String seriesName) {
    final seriesAsync = ref.watch(seriesGroupsProvider);
    final theme = Theme.of(context);

    return Container(
      color: theme.colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 48),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => ref.read(selectedSeriesProvider.notifier).state = null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        seriesName,
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Series Collection',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: seriesAsync.when(
              data: (groups) {
                final books = groups[seriesName] ?? [];
                if (books.isEmpty) return const Center(child: Text('No books found in this series.'));

                return GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 200,
                    childAspectRatio: 0.65,
                    crossAxisSpacing: 24,
                    mainAxisSpacing: 32,
                  ),
                  itemCount: books.length,
                  itemBuilder: (context, index) {
                    final book = books[index];
                    return BookCard(
                      book: book,
                      onTap: () {
                        ref.read(selectedBookProvider.notifier).state = book;
                      },
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }
}

// 보조 위젯들
class FilterChipWidget extends StatefulWidget {
  final String label;
  final BookFilter filter;

  const FilterChipWidget({super.key, required this.label, required this.filter});

  @override
  State<FilterChipWidget> createState() => _FilterChipWidgetState();
}

class _FilterChipWidgetState extends State<FilterChipWidget> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: _isHovered ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Consumer(
          builder: (context, ref, child) {
            final currentFilter = ref.watch(bookFilterStatusProvider);
            final isSelected = currentFilter == widget.filter;
            final theme = Theme.of(context);

            return ChoiceChip(
              label: Text(widget.label),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  ref.read(bookFilterStatusProvider.notifier).set(widget.filter);
                }
              },
              selectedColor: theme.colorScheme.primaryContainer,
              labelStyle: TextStyle(
                color: isSelected ? theme.colorScheme.onPrimaryContainer : theme.colorScheme.onSurfaceVariant,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            );
          },
        ),
      ),
    );
  }
}

class EmptySeriesMessage extends StatelessWidget {
  const EmptySeriesMessage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.collections_bookmark, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'No series detected',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          SizedBox(height: 8),
          Text(
            'Add EPUBs with series metadata to see them grouped here.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class EmptyGroupMessage extends StatelessWidget {
  final String title;
  final IconData icon;

  const EmptyGroupMessage({super.key, required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'No $title found',
            style: const TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          const Text(
            'Try scanning more folders in settings.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
