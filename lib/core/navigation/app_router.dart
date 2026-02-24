import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lumina_book/features/home/screens/main_layout.dart';
import 'package:lumina_book/features/library/models/book.dart';
import 'package:lumina_book/features/library/screens/library_view.dart';
import 'package:lumina_book/features/reader/screens/reader_view.dart';
import 'package:lumina_book/features/settings/screens/settings_page.dart';
import 'package:lumina_book/features/stats/screens/stats_view.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

@riverpod
GoRouter appRouter(AppRouterRef ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>();

  return GoRouter(
    initialLocation: '/',
    navigatorKey: rootNavigatorKey,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainLayout(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const LibraryView(tab: 'All Books'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/series',
                builder: (context, state) => const LibraryView(tab: 'Series'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/authors',
                builder: (context, state) => const LibraryView(tab: 'Authors'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/genres',
                builder: (context, state) => const LibraryView(tab: 'Genres'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/stats',
                builder: (context, state) => const StatsView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/reader',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final book = state.extra as Book;
          return ReaderView(book: book);
        },
      ),
    ],
  );
}
