import 'package:flutter_test/flutter_test.dart';
import 'package:sasacation/data/repo/hotel_repository.dart';

void main() {
  group('HotelRepoResult', () {
    test('success carries hotel list', () {
      const result = HotelRepoResult<List<int>>.success(<int>[1]);
      expect(result.ok, isTrue);
      expect(result.data, [1]);
      expect(result.message, isNull);
      expect(result.isNetworkError, isFalse);
    });

    test('failure carries hotel error message', () {
      const result = HotelRepoResult<List<int>>.failure(
        'Gagal memuat hotel. Coba lagi.',
      );
      expect(result.ok, isFalse);
      expect(result.data, isNull);
      expect(result.message, 'Gagal memuat hotel. Coba lagi.');
      expect(result.isNetworkError, isFalse);
    });

    test('success null represents not found for hotel detail', () {
      const result = HotelRepoResult<dynamic?>.success(null);
      expect(result.ok, isTrue);
      expect(result.data, isNull);
    });
  });
}
