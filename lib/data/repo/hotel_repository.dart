import 'package:dio/dio.dart';
import '../api/api_client.dart';
import '../model/hotel_model.dart';

class HotelRepoResult<T> {
  final T? data;
  final String? message;
  final bool isNetworkError;

  const HotelRepoResult.success(this.data)
      : message = null,
        isNetworkError = false;
  const HotelRepoResult.failure(this.message, {this.isNetworkError = false})
      : data = null;

  bool get ok => message == null;
}

bool _isNetwork(DioException e) =>
    e.type == DioExceptionType.connectionError ||
    e.type == DioExceptionType.connectionTimeout ||
    e.type == DioExceptionType.sendTimeout ||
    e.type == DioExceptionType.receiveTimeout;

String _hotelErrorMessage(DioException e, String fallback) {
  final data = e.response?.data;
  if (data is Map && data['message'] is String && (data['message'] as String).trim().isNotEmpty) {
    return data['message'] as String;
  }
  return _isNetwork(e)
      ? 'Koneksi bermasalah. Periksa jaringan lalu coba lagi.'
      : fallback;
}

class HotelRepository {
  // Ambil semua hotel (dengan filter opsional)
  //
  // F3: `amenities` (AND, dipisah koma) dan `sort`
  // (rating|price_asc|price_desc|newest, salah → 400) difilter di server.
  Future<HotelRepoResult<List<HotelModel>>> getHotels({
    bool? featured,
    String? search,
    double? minPrice,
    double? maxPrice,
    List<String>? amenities,
    String? sort,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final res = await ApiClient.get('/hotels', params: {
        if (featured != null) 'featured': featured.toString(),
        'search': ?search,
        'minPrice': ?minPrice,
        'maxPrice': ?maxPrice,
        if (amenities != null && amenities.isNotEmpty)
          'amenities': amenities.join(','),
        'sort': ?sort,
        'page': page,
        'limit': limit,
      });
      final data = res.data['data'];
      if (data is! List) {
        return const HotelRepoResult<List<HotelModel>>.failure(
            'Format data hotel tidak valid.');
      }
      return HotelRepoResult<List<HotelModel>>.success(
          data.map((e) => HotelModel.fromJson(e)).toList());
    } on DioException catch (e) {
      return HotelRepoResult<List<HotelModel>>.failure(
        _hotelErrorMessage(e, 'Gagal memuat hotel. Coba lagi.'),
        isNetworkError: _isNetwork(e),
      );
    } catch (_) {
      return const HotelRepoResult<List<HotelModel>>.failure(
          'Gagal memuat hotel. Coba lagi.');
    }
  }

  // Ambil hotel featured untuk home page
  Future<HotelRepoResult<List<HotelModel>>> getFeaturedHotels() =>
      getHotels(featured: true, limit: 5);

  // Detail hotel
  Future<HotelRepoResult<HotelModel?>> getHotelById(String id) async {
    try {
      final res = await ApiClient.get('/hotels/$id');
      final data = res.data['data'];
      if (data == null) {
        return const HotelRepoResult<HotelModel?>.success(null);
      }
      if (data is! Map) {
        return const HotelRepoResult<HotelModel?>.failure(
            'Format data hotel tidak valid.');
      }
      return HotelRepoResult<HotelModel?>.success(
          HotelModel.fromJson(Map<String, dynamic>.from(data)));
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return const HotelRepoResult<HotelModel?>.success(null);
      }
      return HotelRepoResult<HotelModel?>.failure(
        _hotelErrorMessage(e, 'Gagal memuat hotel. Coba lagi.'),
        isNetworkError: _isNetwork(e),
      );
    } catch (_) {
      return const HotelRepoResult<HotelModel?>.failure(
          'Gagal memuat hotel. Coba lagi.');
    }
  }

  /// Hotel terdekat dari koordinat [lat]/[lng] (biasanya lokasi GPS user),
  /// diurutkan dari yang paling dekat. [radiusKm] default 25 km.
  Future<HotelRepoResult<List<HotelModel>>> getNearbyHotels({
    required double lat,
    required double lng,
    double radiusKm = 25,
    int limit = 20,
  }) async {
    try {
      final res = await ApiClient.get('/hotels/nearby', params: {
        'lat': lat,
        'lng': lng,
        'radius': radiusKm,
        'limit': limit,
      });
      final data = res.data['data'];
      if (data is! List) {
        return const HotelRepoResult<List<HotelModel>>.failure(
            'Format data hotel tidak valid.');
      }
      return HotelRepoResult<List<HotelModel>>.success(
          data.map((e) => HotelModel.fromJson(e)).toList());
    } on DioException catch (e) {
      return HotelRepoResult<List<HotelModel>>.failure(
        _hotelErrorMessage(e, 'Gagal memuat hotel terdekat. Coba lagi.'),
        isNetworkError: _isNetwork(e),
      );
    } catch (_) {
      return const HotelRepoResult<List<HotelModel>>.failure(
          'Gagal memuat hotel terdekat. Coba lagi.');
    }
  }
}
