import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lumina_book/main.dart';
import 'package:lumina_book/features/home/widgets/sidebar_item.dart';
import 'package:lumina_book/features/library/models/book.dart';
import 'package:lumina_book/features/library/providers/library_provider.dart';
import 'package:lumina_book/features/reader/models/reader_settings.dart';
import 'package:lumina_book/features/settings/providers/settings_provider.dart';

// Mock Notifiers
class MockLibrary extends Library {
  final List<Book> mockBooks;
  MockLibrary(this.mockBooks);

  @override
  Future<List<Book>> build() async => mockBooks;
}

class MockSettings extends Settings {
  final SettingsState mockState;
  MockSettings(this.mockState);

  @override
  Future<SettingsState> build() async => mockState;
}

void main() {
  group('App Integration Test - Main Flow', () {
    // 테스팅을 위한 가상 화면 크기 설정
    void setDesktopSize(WidgetTester tester) {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
    }

    testWidgets('App should start and navigate between tabs', (tester) async {
      setDesktopSize(tester);
      
      final mockBooks = [
        Book()..id = 1..title = 'Test Book 1'..author = 'Author 1',
        Book()..id = 2..title = 'Test Book 2'..author = 'Author 2',
      ];
      final mockSettings = SettingsState(
        themeMode: ThemeMode.light,
        readerTheme: ReaderTheme.light,
        readerFontSize: 18.0,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            libraryProvider.overrideWith(() => MockLibrary(mockBooks)),
            settingsProvider.overrideWith(() => MockSettings(mockSettings)),
          ],
          child: const LuminaApp(),
        ),
      );

      // Shimmer 애니메이션 때문에 pumpAndSettle이 무한 대기할 수 있으므로 여러 번의 pump 사용
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('LuminaBook'), findsOneWidget);
      expect(find.text('Your Library'), findsOneWidget);
      expect(find.text('Test Book 1'), findsOneWidget);

      // Stats 이동
      await tester.tap(find.widgetWithText(SidebarItem, 'Stats'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Reading Statistics'), findsOneWidget);

      // Settings 이동
      await tester.tap(find.widgetWithText(SidebarItem, 'Settings'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Library Folders'), findsOneWidget);
    });

    testWidgets('Clicking a book should open detail overlay', (tester) async {
      setDesktopSize(tester);

      final testBook = Book()..id = 1..title = 'Special Book'..author = 'Special Author';
      final mockSettings = SettingsState(
        themeMode: ThemeMode.light,
        readerTheme: ReaderTheme.light,
        readerFontSize: 18.0,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            libraryProvider.overrideWith(() => MockLibrary([testBook])),
            settingsProvider.overrideWith(() => MockSettings(mockSettings)),
          ],
          child: const LuminaApp(),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('Special Book'));
      // Hero 애니메이션 및 오버레이 등장 대기
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Read Now'), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);
    });
  });
}
