import 'package:flutter_test/flutter_test.dart';
import 'package:lumina_book/features/library/services/metadata_service.dart';

void main() {
  group('MetadataService - cleanSummary', () {
    test('should remove basic HTML tags', () {
      const input = '<p>This is <b>bold</b> and <i>italic</i>.</p>';
      const expected = 'This is bold and italic.';
      expect(MetadataService.cleanSummary(input), expected);
    });

    test('should handle nested and complex tags', () {
      const input = '<div class="main"><p>Line 1<br/>Line 2</p><span>End</span></div>';
      // Our simple regex replaces tags with space, so "Line 1 Line 2 End"
      final result = MetadataService.cleanSummary(input);
      expect(result, contains('Line 1'));
      expect(result, contains('Line 2'));
      expect(result, contains('End'));
    });

    test('should decode common HTML entities (if handled)', () {
      const input = 'Books &amp; Reading &lt; Life';
      const expected = 'Books Reading Life'; // Current regex replaces &...; with space
      expect(MetadataService.cleanSummary(input), expected);
    });

    test('should collapse multiple spaces', () {
      const input = 'Word1    Word2   Word3';
      const expected = 'Word1 Word2 Word3';
      expect(MetadataService.cleanSummary(input), expected);
    });

    test('should return null for null input', () {
      expect(MetadataService.cleanSummary(null), isNull);
    });

    test('should return null for empty or whitespace only input', () {
      expect(MetadataService.cleanSummary(''), isNull);
      expect(MetadataService.cleanSummary('   '), isNull);
      expect(MetadataService.cleanSummary('<p> </p>'), isNull);
    });
  });
}
