import 'package:flutter_test/flutter_test.dart';
import 'package:sasacation/utils/json_helper.dart';

void main() {
  group('parseDouble', () {
    test('accepts num', () {
      expect(parseDouble(179.5), 179.5);
      expect(parseDouble(12), 12.0);
    });

    test('accepts numeric string from PostgreSQL', () {
      expect(parseDouble('179.00'), 179.0);
    });

    test('falls back on null/invalid', () {
      expect(parseDouble(null), 0.0);
      expect(parseDouble('abc', 7.5), 7.5);
    });
  });

  group('parseInt', () {
    test('accepts int, num and decimal string', () {
      expect(parseInt(4), 4);
      expect(parseInt(4.9), 4);
      expect(parseInt('4.0'), 4);
      expect(parseInt('12'), 12);
    });

    test('falls back on null/invalid', () {
      expect(parseInt(null), 0);
      expect(parseInt('abc', 3), 3);
    });
  });
}
