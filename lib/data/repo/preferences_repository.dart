import 'package:dio/dio.dart';
import 'package:sasacation/data/api/api_client.dart';

/// F.4: repository profil travel.
/// - GET /preferences (auth) → row snake_case + budgetTier turunan
/// - GET /preferences/profile (auth) → agregat + alias camelCase + stats
/// - PUT /preferences (auth) → body camelCase (budgetTier, tripTypes, ...)
class PreferencesRepository {
  /// `null` = profil belum ada (tampilkan quiz). Error jaringan/server dilempar
  /// agar UI bisa bedakan "belum isi" vs "gagal memuat".
  Future<Map<String, dynamic>?> getProfile() async {
    try {
      final res = await ApiClient.get('/preferences/profile');
      final data = res.data['data'];
      if (data is Map<String, dynamic>) return data;
      if (data is Map) return Map<String, dynamic>.from(data);
      return null;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<Map<String, dynamic>> savePreferences(Map<String, dynamic> body) async {
    try {
      final res = await ApiClient.put('/preferences', data: body);
      final data = res.data;
      final ok = data is Map && data['success'] == true;
      if (ok) return {'success': true};
      return {'success': false, 'message': 'Gagal menyimpan preferensi. Coba lagi.'};
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg = (data is Map && data['message'] is String)
          ? data['message'] as String
          : (e.type == DioExceptionType.connectionError ||
                  e.type == DioExceptionType.connectionTimeout ||
                  e.type == DioExceptionType.sendTimeout ||
                  e.type == DioExceptionType.receiveTimeout)
              ? 'Koneksi bermasalah. Periksa jaringan lalu coba lagi.'
              : 'Gagal menyimpan preferensi. Coba lagi.';
      return {'success': false, 'message': msg};
    } catch (_) {
      return {'success': false, 'message': 'Gagal menyimpan preferensi. Coba lagi.'};
    }
  }
}
