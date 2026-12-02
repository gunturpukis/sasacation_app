import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Penyimpanan sesi terpusat.
///
/// Token JWT disimpan di secure storage (Keychain/Keystore), bukan lagi
/// plaintext di SharedPreferences. Data non-sensitif (flag login, user id)
/// tetap di SharedPreferences agar redirect router tetap sinkron/cepat.
///
/// Migrasi otomatis: token lama yang masih ada di SharedPreferences dipindah
/// ke secure storage sekali saat pertama dibaca, lalu dihapus dari prefs.
class SessionStore {
  SessionStore._();

  static const _tokenKey = 'auth_token';
  static const _userIdKey = 'user_id';
  static const _loggedInKey = 'is_logged_in';

  static const _secure = FlutterSecureStorage();

  static Future<String?> getToken() async {
    final secureToken = await _secure.read(key: _tokenKey);
    if (secureToken != null && secureToken.isNotEmpty) return secureToken;

    // Migrasi sekali dari penyimpanan plaintext lama.
    try {
      final prefs = await SharedPreferences.getInstance();
      final legacy = prefs.getString(_tokenKey);
      if (legacy != null && legacy.isNotEmpty) {
        await _secure.write(key: _tokenKey, value: legacy);
        await prefs.remove(_tokenKey);
        return legacy;
      }
    } catch (_) {
      // Abaikan kegagalan migrasi; anggap belum login.
    }
    return null;
  }

  static Future<void> saveSession({
    required String token,
    required String userId,
  }) async {
    await _secure.write(key: _tokenKey, value: token);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userIdKey, userId);
    await prefs.setBool(_loggedInKey, true);
  }

  static Future<void> clear() async {
    try {
      await _secure.delete(key: _tokenKey);
    } catch (_) {
      // Secure storage bisa gagal (mis. platform channel tidak tersedia).
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userIdKey);
    await prefs.setBool(_loggedInKey, false);
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_loggedInKey) ?? false;
  }
}
