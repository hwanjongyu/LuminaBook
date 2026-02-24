import 'package:flutter_test/flutter_test.dart';
import 'package:lumina_book/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('App starts and shows library', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: LuminaApp()));
    expect(find.text('LuminaBook'), findsOneWidget);
    expect(find.text('Your Library'), findsOneWidget);
  });
}
