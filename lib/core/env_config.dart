import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;

/// Konfigurasi environment terpusat.
///
/// Base URL API TIDAK lagi di-hardcode ke IP LAN di dalam kode fitur. Nilai
/// diambil dari `--dart-define` sehingga aman untuk dev, staging, dan
/// produksi tanpa mengubah source:
///
/// ```
/// flutter run \
///   --dart-define=API_BASE_URL=https://api.sasacation.com/api
/// ```
///
/// Untuk device fisik tanpa override penuh, cukup isi host:
///
/// ```
/// flutter run --dart-define=API_HOST=192.168.1.44
/// ```
///
/// Tanpa `--dart-define`, default mengikuti target platform yang umum:
/// Android emulator -> `10.0.2.2`, selain itu -> `localhost` (iOS simulator,
/// desktop, web).
class EnvConfig {
  EnvConfig._();

  /// Override penuh (mis. `https://api.sasacation.com/api`).
  static const String _baseUrlOverride = String.fromEnvironment('API_BASE_URL');

  /// Override host saja (dipakai bila [_baseUrlOverride] kosong).
  static const String _hostOverride = String.fromEnvironment('API_HOST');

  static const int _port = int.fromEnvironment('API_PORT', defaultValue: 5001);

  /// Base URL efektif untuk semua request API.
  static String get baseUrl {
    if (_baseUrlOverride.isNotEmpty) return _baseUrlOverride;

    final host = _hostOverride.isNotEmpty
        ? _hostOverride
        : (kIsWeb
            ? 'localhost'
            : defaultTargetPlatform == TargetPlatform.android
                ? '10.0.2.2' // Android emulator memetakan host ke 10.0.2.2.
                : 'localhost');

    return 'http://$host:$_port/api';
  }

  /// `true` bila base URL di-override lewat `--dart-define`. Berguna untuk
  /// peringatan dev tanpa membocorkan nilai ke UI.
  static bool get hasExplicitBaseUrl =>
      _baseUrlOverride.isNotEmpty || _hostOverride.isNotEmpty;
}
