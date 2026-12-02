import 'package:dio/dio.dart';
import '../api/api_client.dart';
import '../model/explore_model.dart';

class ExploreRepository {
  // Ambil semua item wisata, bisa difilter per kategori
  // category: hotels | beaches | islands | adventure | culture | culinary
  Future<List<ExploreItemModel>> getExplore({String? category, String? search}) async {
    try {
      final res = await ApiClient.get('/explore', params: {
        'category': ?category,
        'search': ?search,
      });
      final List data = res.data['data'];
      return data.map((e) => ExploreItemModel.fromJson(e)).toList();
    } on DioException {
      return [];
    }
  }

  // Ambil semua kategori
  Future<List<Map<String, dynamic>>> getCategories() async {
    try {
      final res = await ApiClient.get('/explore/categories');
      return List<Map<String, dynamic>>.from(res.data['data']);
    } catch (_) {
      return [];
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
