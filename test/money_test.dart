import 'package:flutter_test/flutter_test.dart';
import 'package:sasacation/utils/money.dart';

void main() {
  group('Money.format', () {
    test('renders USD when no rate (legacy behavior preserved)', () {
      expect(Money.format(12), '\$12');
      expect(Money.format(12.5, usdDecimals: 2), '\$12.50');
    });

    test('converts to IDR when rate is provided', () {
      final formatted = Money.format(10, rate: 16000);
      expect(formatted, contains('Rp'));
      // 10 * 16000 = 160.000; IDR formatting uses thousand separators.
      expect(formatted, contains('160'));
    });
  });
}
