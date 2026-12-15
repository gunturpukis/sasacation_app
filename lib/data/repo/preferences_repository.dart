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

  Future<bool> savePreferences(Map<String, dynamic> body) async {
    try {
      final res = await ApiClient.put('/preferences', data: body);
      final data = res.data;
      if (data is Map) return data['success'] == true;
      return false;
    } on DioException {
      return false;
    } catch (_) {
      return false;
    }
  }
}
