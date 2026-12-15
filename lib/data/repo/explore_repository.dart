import 'package:dio/dio.dart';
import '../api/api_client.dart';
import '../model/explore_model.dart';

class ExploreRepoResult<T> {
  final T? data;
  final String? message;
  final bool isNetworkError;

  const ExploreRepoResult.success(this.data)
      : message = null,
        isNetworkError = false;
  const ExploreRepoResult.failure(this.message, {this.isNetworkError = false})
      : data = null;

  bool get ok => message == null;
}

bool _isNetwork(DioException e) =>
    e.type == DioExceptionType.connectionError ||
    e.type == DioExceptionType.connectionTimeout ||
    e.type == DioExceptionType.sendTimeout ||
    e.type == DioExceptionType.receiveTimeout;

String _message(DioException e, String fallback) {
  final data = e.response?.data;
  if (data is Map &&
      data['message'] is String &&
      (data['message'] as String).trim().isNotEmpty) {
    return data['message'] as String;
  }
  return _isNetwork(e)
      ? 'Koneksi bermasalah. Periksa jaringan lalu coba lagi.'
      : fallback;
}

class ExploreRepository {
  // Ambil semua item wisata, bisa difilter per kategori
  // category: hotels | beaches | islands | adventure | culture | culinary
  Future<ExploreRepoResult<List<ExploreItemModel>>> getExplore(
      {String? category, String? search}) async {
    try {
      final res = await ApiClient.get('/explore', params: {
        'category': ?category,
        'search': ?search,
      });
      final data = res.data['data'];
      if (data is! List) {
        return const ExploreRepoResult.failure('Format data destinasi tidak valid.');
      }
      return ExploreRepoResult.success(
          data.map((e) => ExploreItemModel.fromJson(e)).toList());
    } on DioException catch (e) {
      return ExploreRepoResult.failure(
        _message(e, 'Gagal memuat destinasi. Coba lagi.'),
        isNetworkError: _isNetwork(e),
      );
    } catch (_) {
      return const ExploreRepoResult.failure(
          'Gagal memuat destinasi. Coba lagi.');
    }
  }

  // Ambil semua kategori
  Future<List<Map<String, dynamic>>> getCategories() async {
    try {
      final res = await ApiClient.get('/explore/categories');
      final data = res.data['data'];
      if (data is! List) return const [];
      return data.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (_) {
      // Fallback sengaja: caller (filter/chip) memakai daftar lokal bila kosong.
      return const [];
    }
  }

  /// F16: kategori yang boleh ditampilkan — hanya `available: true`
  /// (dari isi DB). Kembalikan himpunan label persis seperti dikirim
  /// backend. Kosong = backend tak terjangkau → panggil pakai fallback
  /// lokal (perilaku lama) agar layar tidak kosong saat offline.
  Future<Set<String>> getAvailableCategoryLabels() async {
    try {
      final cats = await getCategories();
      return {
        for (final c in cats)
          if (c['available'] == true && c['label'] is String)
            (c['label'] as String),
      };
    } catch (_) {
      return {};
    }
  }
}
