
import 'package:flutter_test/flutter_test.dart';
import 'package:sasacation/data/repo/booking_repository.dart';

void main() {
  group('BookingRepoResult', () {
    test('success carries data', () {
      const r = BookingRepoResult.success(<int>[1, 2]);
      expect(r.ok, isTrue);
      expect(r.data, [1, 2]);
      expect(r.message, isNull);
      expect(r.isNetworkError, isFalse);
    });

    test('failure carries message', () {
      const r = BookingRepoResult<List<int>>.failure('gagal', isNetworkError: true);
      expect(r.ok, isFalse);
      expect(r.data, isNull);
      expect(r.message, 'gagal');
      expect(r.isNetworkError, isTrue);
    });

    test('success null represents no active payment (404)', () {
      const r = BookingRepoResult<Map<String, dynamic>?>.success(null);
      expect(r.ok, isTrue);
      expect(r.data, isNull);
      expect(r.message, isNull);
    });
  });
}
