import 'package:dio/dio.dart';
import 'package:sasacation/data/api/api_client.dart';

/// F13: cuaca destinasi (publik, cache server 10 menit).
/// `alert == null` → panggil {@code hasAlert} false dan UI WAJIB
/// menyembunyikan kartu (aturan: tidak ada data palsu).
class WeatherAlert {
  final String severity; // high|medium
  final String kind; // thunderstorm|heavy_rain
  final String title;
  final String window;

  const WeatherAlert({
    required this.severity,
    required this.kind,
    required this.title,
    required this.window,
  });

  factory WeatherAlert.fromJson(Map<String, dynamic> json) =>
      WeatherAlert(
        severity: (json['severity'] ?? 'medium').toString(),
        kind: (json['kind'] ?? '').toString(),
        title: (json['title'] ?? '').toString(),
        window: (json['window'] ?? '').toString(),
      );

  bool get isHigh => severity == 'high';
}

class WeatherInfo {
  final double? tempC;
  final String? description;
  final String? location;
  final WeatherAlert? alert;

  const WeatherInfo({
    this.tempC,
    this.description,
    this.location,
    this.alert,
  });

  bool get hasAlert => alert != null;

  factory WeatherInfo.fromJson(Map<String, dynamic> json) {
    final current = json['current'];
    final rawAlert = json['alert'];
    double? temp;
    final t = current is Map ? current['temp_c'] : null;
    if (t is num) {
      temp = t.toDouble();
    } else {
      temp = double.tryParse('$t');
    }
    return WeatherInfo(
      tempC: temp,
      description: current is Map
          ? current['description']?.toString()
          : null,
      location:
          current is Map ? current['location']?.toString() : null,
      alert: rawAlert is Map
          ? WeatherAlert.fromJson(
              Map<String, dynamic>.from(rawAlert))
          : null,
    );
  }
}

class WeatherRepoResult {
  final WeatherInfo? data;
  final String? message;
  final bool isNetworkError;

  const WeatherRepoResult.success(this.data)
      : message = null,
        isNetworkError = false;
  const WeatherRepoResult.failure(this.message, {this.isNetworkError = false})
      : data = null;

  bool get ok => message == null;
}

bool _isNetwork(DioException e) =>
    e.type == DioExceptionType.connectionError ||
    e.type == DioExceptionType.connectionTimeout ||
    e.type == DioExceptionType.sendTimeout ||
    e.type == DioExceptionType.receiveTimeout;

class WeatherRepository {
  Future<WeatherRepoResult> getWeather({
    required double lat,
    required double lng,
  }) async {
    try {
      final res = await ApiClient.get('/weather', params: {
        'lat': lat,
        'lng': lng,
      });
      final raw = res.data['data'];
      if (raw is! Map) {
        return const WeatherRepoResult.failure('Format data cuaca tidak valid.');
      }
      return WeatherRepoResult.success(
          WeatherInfo.fromJson(Map<String, dynamic>.from(raw)));
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg = (data is Map && data['message'] is String)
          ? data['message'] as String
          : (_isNetwork(e)
              ? 'Koneksi bermasalah. Periksa jaringan lalu coba lagi.'
              : 'Gagal memuat cuaca. Coba lagi.');
      return WeatherRepoResult.failure(msg, isNetworkError: _isNetwork(e));
    } catch (_) {
      return const WeatherRepoResult.failure('Gagal memuat cuaca. Coba lagi.');
    }
  }
}
