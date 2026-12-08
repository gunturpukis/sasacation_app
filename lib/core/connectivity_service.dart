import 'dart:async';
import 'dart:io' show InternetAddress, SocketException;

import 'package:flutter/foundation.dart' show ValueNotifier, kIsWeb;

/// Deteksi konektivitas ringan tanpa menambah dependency baru.
///
/// Melakukan DNS lookup berkala ke host publik. Jika gagal (`SocketException`
/// atau timeout), perangkat dianggap sedang offline. Tidak berjalan di web
/// karena `dart:io` tidak tersedia di sana.
///
/// Gunakan [start] sekali di bootstrap aplikasi lalu pantau [isOffline] lewat
/// `ValueListenableBuilder` untuk menampilkan `SasaOfflineBanner`.
class ConnectivityService {
  ConnectivityService._();

  static final ConnectivityService instance = ConnectivityService._();

  /// `true` saat perangkat diperkirakan tidak punya koneksi internet.
  final ValueNotifier<bool> isOffline = ValueNotifier<bool>(false);

  static const Duration _interval = Duration(seconds: 15);
  static const Duration _timeout = Duration(seconds: 5);

  /// Host netral (Cloudflare) hanya untuk uji resolusi DNS, bukan endpoint API.
  static const String _probeHost = 'one.one.one.one';

  Timer? _timer;
  bool _checking = false;

  void start() {
    if (kIsWeb) return;
    stop();
    // Cek awal tanpa menunggu interval pertama.
    check();
    _timer = Timer.periodic(_interval, (_) => check());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> check() async {
    if (kIsWeb || _checking) return;
    _checking = true;
    try {
      final result = await InternetAddress.lookup(_probeHost).timeout(_timeout);
      isOffline.value = result.isEmpty;
    } on SocketException {
      isOffline.value = true;
    } on TimeoutException {
      isOffline.value = true;
    } catch (_) {
      isOffline.value = true;
    } finally {
      _checking = false;
    }
  }
}
