import 'package:dio/dio.dart';
import 'package:sasacation/utils/money.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api/api_client.dart';

class SettingsLoadResult {
  final Map<String, dynamic>? data;
  final String? message;
  final bool isNetworkError;

  const SettingsLoadResult.success(this.data)
      : message = null,
        isNetworkError = false;
  const SettingsLoadResult.failure(this.message, {this.isNetworkError = false})
      : data = null;

  bool get ok => message == null;
}

bool _isNetwork(DioException e) =>
    e.type == DioExceptionType.connectionError ||
    e.type == DioExceptionType.connectionTimeout ||
    e.type == DioExceptionType.sendTimeout ||
    e.type == DioExceptionType.receiveTimeout;

/// F5: pengaturan user tersimpan di server (GET/PUT /api/settings, parsial).
/// Cache lokal dipakai agar layar lain (mis. kartu AI Pick di search) bisa
/// membaca preferensi tanpa request jaringan di setiap build.
class SettingsRepository {
  static const localAiKey = 'ai_personalization';

  Future<SettingsLoadResult> getSettings() async {
    try {
      final res = await ApiClient.get('/settings');
      final raw = res.data['data'];
      if (raw is! Map) {
        return const SettingsLoadResult.failure('Format data pengaturan tidak valid.');
      }
      final data = Map<String, dynamic>.from(raw);
      // Sinkronkan cache lokal untuk konsumen sinkron.
      final prefs = await SharedPreferences.getInstance();
      if (data['ai_personalization'] is bool) {
        await prefs.setBool(localAiKey, data['ai_personalization'] as bool);
      }
      if (data['language'] is String) {
        await prefs.setString('language', data['language'] as String);
      }
      // F14: kurs global dari kontrak settings (tolerant — absen = mode USD).
      final rateRaw = data['usd_to_idr_rate'];
      final rate = rateRaw is num
          ? rateRaw.toDouble()
          : double.tryParse('$rateRaw');
      if (rate != null && rate > 0) {
        ForexService.setRate(rate);
      }
      return SettingsLoadResult.success(data);
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg = (data is Map && data['message'] is String)
          ? data['message'] as String
          : (_isNetwork(e)
              ? 'Koneksi bermasalah. Periksa jaringan lalu coba lagi.'
              : 'Gagal memuat pengaturan. Coba lagi.');
      return SettingsLoadResult.failure(msg, isNetworkError: _isNetwork(e));
    } catch (_) {
      return const SettingsLoadResult.failure('Gagal memuat pengaturan. Coba lagi.');
    }
  }

  String _msg(DioException e, String fallback) {
    final data = e.response?.data;
    if (data is Map && data['message'] is String && (data['message'] as String).trim().isNotEmpty) {
      return data['message'] as String;
    }
    return _isNetwork(e)
        ? 'Koneksi bermasalah. Periksa jaringan lalu coba lagi.'
        : fallback;
  }

  /// Update parsial — hanya field non-null yang dikirim.
  Future<Map<String, dynamic>> updateSettings({
    bool? pushEnabled,
    bool? aiPersonalization,
    String? language,
  }) async {
    try {
      final res = await ApiClient.put('/settings', data: {
        if (pushEnabled != null) 'push_enabled': pushEnabled,
        if (aiPersonalization != null)
          'ai_personalization': aiPersonalization,
        if (language != null) 'language': language,
      });
      final raw = res.data['data'];
      final data = raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
      if (aiPersonalization != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(localAiKey, aiPersonalization);
      }
      if (language != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('language', language);
      }
      return {'success': true, 'settings': data};
    } on DioException catch (e) {
      return {
        'success': false,
        'message': _msg(e, 'Gagal menyimpan pengaturan. Coba lagi.'),
      };
    } catch (_) {
      return {'success': false, 'message': 'Gagal menyimpan pengaturan. Coba lagi.'};
    }
  }

  /// Ubah password via backend (F5: POST /api/auth/change-password, min 8).
  /// Menggantikan jalur Firebase langsung agar satu pintu dengan server.
  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await ApiClient.post('/auth/change-password', data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      });
      return {'success': true};
    } on DioException catch (e) {
      return {
        'success': false,
        'message': _msg(e, 'Gagal mengubah password. Coba lagi.'),
      };
    } catch (_) {
      return {'success': false, 'message': 'Gagal mengubah password. Coba lagi.'};
    }
  }
}
