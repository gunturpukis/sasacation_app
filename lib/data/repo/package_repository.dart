import 'package:dio/dio.dart';
import '../api/api_client.dart';
import '../model/package_model.dart';

/// Hasil operasi repository paket yang membedakan sukses/kosong vs kegagalan.
///
/// Audit P0: error jaringan/server tidak boleh disamarkan sebagai data kosong.
class PackageRepoResult<T> {
  final T? data;
  final String? message;
  final bool isNetworkError;

  const PackageRepoResult.success(this.data)
      : message = null,
        isNetworkError = false;

  const PackageRepoResult.failure(this.message, {this.isNetworkError = false})
      : data = null;

  bool get ok => message == null;
}

bool _isNetworkDioError(DioException e) {
  return e.type == DioExceptionType.connectionError ||
      e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.sendTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.unknown;
}

String _dioMessage(DioException e, String fallback) {
  final data = e.response?.data;
  if (data is Map && data['message'] is String && (data['message'] as String).trim().isNotEmpty) {
    return data['message'] as String;
  }
  if (_isNetworkDioError(e)) {
    return 'Koneksi bermasalah. Periksa jaringan Anda lalu coba lagi.';
  }
  return fallback;
}

/// Repository traveler-facing untuk paket travel (`/api/traveler/*`).
///
/// Pemisahan dari alur hotel: endpoint, model, dan status booking berbeda.
/// Harga/total selalu berasal dari server; client tidak menghitung tagihan.
class PackageRepository {
  Future<PackageRepoResult<List<TravelPackage>>> getPackages({
    String? q,
    String? destination,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final res = await ApiClient.get('/traveler/packages', params: {
        if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
        if (destination != null && destination.trim().isNotEmpty)
          'destination': destination.trim(),
        'limit': limit,
        'offset': offset,
      });
      final raw = res.data['data'];
      if (raw is! List) {
        return const PackageRepoResult.failure('Format data paket tidak valid.');
      }
      return PackageRepoResult.success(raw
          .whereType<Map>()
          .map((e) => TravelPackage.fromJson(Map<String, dynamic>.from(e)))
          .toList());
    } on DioException catch (e) {
      return PackageRepoResult.failure(
        _dioMessage(e, 'Gagal memuat paket. Coba lagi.'),
        isNetworkError: _isNetworkDioError(e),
      );
    } catch (_) {
      return const PackageRepoResult.failure('Gagal memuat paket. Coba lagi.');
    }
  }

  Future<PackageRepoResult<PackageDetail?>> getPackage(String packageId) async {
    try {
      final res = await ApiClient.get('/traveler/packages/$packageId');
      final raw = res.data['data'];
      if (raw == null) return const PackageRepoResult.success(null);
      if (raw is! Map) {
        return const PackageRepoResult.failure('Format data paket tidak valid.');
      }
      return PackageRepoResult.success(
          PackageDetail.fromJson(Map<String, dynamic>.from(raw)));
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return const PackageRepoResult.success(null);
      }
      return PackageRepoResult.failure(
        _dioMessage(e, 'Gagal memuat detail paket. Coba lagi.'),
        isNetworkError: _isNetworkDioError(e),
      );
    } catch (_) {
      return const PackageRepoResult.failure('Gagal memuat detail paket. Coba lagi.');
    }
  }

  Future<PackageRepoResult<List<Departure>>> getDepartures(
    String packageId, {
    DateTime? from,
    DateTime? to,
  }) async {
    try {
      final res = await ApiClient.get(
        '/traveler/packages/$packageId/departures',
        params: {
          if (from != null) 'from': from.toIso8601String(),
          if (to != null) 'to': to.toIso8601String(),
        },
      );
      final raw = res.data['data'];
      if (raw is! List) {
        return const PackageRepoResult.failure('Format data jadwal tidak valid.');
      }
      return PackageRepoResult.success(raw
          .whereType<Map>()
          .map((e) => Departure.fromJson(Map<String, dynamic>.from(e)))
          .toList());
    } on DioException catch (e) {
      return PackageRepoResult.failure(
        _dioMessage(e, 'Gagal memuat jadwal keberangkatan.'),
        isNetworkError: _isNetworkDioError(e),
      );
    } catch (_) {
      return const PackageRepoResult.failure('Gagal memuat jadwal keberangkatan.');
    }
  }

  Future<Map<String, dynamic>> createBooking({
    required String packageId,
    required String departureId,
    required List<ParticipantInput> participants,
    int? expiresInMinutes,
  }) async {
    try {
      final res = await ApiClient.post(
        '/traveler/packages/$packageId/departures/$departureId/bookings',
        data: {
          'participants': participants.map((p) => p.toJson()).toList(),
          'expires_in_minutes': ?expiresInMinutes,
        },
      );
      final data = res.data['data'] as Map<String, dynamic>? ?? {};
      final bookingRaw = data['booking'];
      final participantsRaw = data['participants'];
      return {
        'success': true,
        'booking': bookingRaw is Map
            ? PackageBooking.fromJson(Map<String, dynamic>.from(bookingRaw))
            : null,
        'participants': participantsRaw is List
            ? participantsRaw
                .whereType<Map>()
                .map((e) => BookingParticipant.fromJson(
                      Map<String, dynamic>.from(e),
                    ))
                .toList()
            : <BookingParticipant>[],
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': _dioMessage(e, 'Gagal membuat booking paket. Coba lagi.'),
      };
    } catch (_) {
      return {'success': false, 'message': 'Gagal membuat booking paket. Coba lagi.'};
    }
  }

  Future<PackageRepoResult<List<PackageBooking>>> getMyBookings({
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final res = await ApiClient.get('/traveler/package-bookings', params: {
        'limit': limit,
        'offset': offset,
      });
      final raw = res.data['data'];
      if (raw is! List) {
        return const PackageRepoResult.failure('Format data booking paket tidak valid.');
      }
      return PackageRepoResult.success(raw
          .whereType<Map>()
          .map((e) => PackageBooking.fromJson(Map<String, dynamic>.from(e)))
          .toList());
    } on DioException catch (e) {
      return PackageRepoResult.failure(
        _dioMessage(e, 'Gagal memuat booking. Coba lagi.'),
        isNetworkError: _isNetworkDioError(e),
      );
    } catch (_) {
      return const PackageRepoResult.failure('Gagal memuat booking. Coba lagi.');
    }
  }

  Future<PackageRepoResult<PackageBookingDetail?>> getMyBooking(
      String bookingId) async {
    try {
      final res = await ApiClient.get('/traveler/package-bookings/$bookingId');
      final raw = res.data['data'];
      if (raw == null) return const PackageRepoResult.success(null);
      if (raw is! Map) {
        return const PackageRepoResult.failure('Format data booking paket tidak valid.');
      }
      return PackageRepoResult.success(
          PackageBookingDetail.fromJson(Map<String, dynamic>.from(raw)));
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return const PackageRepoResult.success(null);
      }
      return PackageRepoResult.failure(
        _dioMessage(e, 'Gagal memuat detail booking. Coba lagi.'),
        isNetworkError: _isNetworkDioError(e),
      );
    } catch (_) {
      return const PackageRepoResult.failure('Gagal memuat detail booking. Coba lagi.');
    }
  }

  Future<Map<String, dynamic>> cancelBooking(
    String bookingId, {
    String? reason,
  }) async {
    try {
      await ApiClient.post(
        '/traveler/package-bookings/$bookingId/cancel',
        data: {if (reason != null && reason.isNotEmpty) 'reason': reason},
      );
      return {'success': true};
    } on DioException catch (e) {
      return {
        'success': false,
        'message': _dioMessage(e, 'Gagal membatalkan booking paket. Coba lagi.'),
      };
    } catch (_) {
      return {'success': false, 'message': 'Gagal membatalkan booking paket. Coba lagi.'};
    }
  }

  /// Membuat/reuse intent pembayaran Snap. Server tetap satu-satunya sumber
  /// status pembayaran; redirect URL bukan bukti lunas.
  Future<Map<String, dynamic>> createPaymentIntent(String bookingId) async {
    try {
      final res = await ApiClient.post(
        '/traveler/package-bookings/$bookingId/payment-intents',
      );
      final raw = res.data['data'];
      if (raw is! Map) {
        return {'success': false, 'message': 'Respons pembayaran paket tidak valid.'};
      }
      return {
        'success': true,
        'attempt': PackagePaymentAttempt.fromJson(Map<String, dynamic>.from(raw)),
        'message': res.data['message'],
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': _dioMessage(e, 'Gagal membuat pembayaran paket. Coba lagi.'),
      };
    } catch (_) {
      return {'success': false, 'message': 'Gagal membuat pembayaran paket. Coba lagi.'};
    }
  }

  Future<PackageRepoResult<List<PackagePaymentAttempt>>> getPayments(
      String bookingId) async {
    try {
      final res = await ApiClient.get(
        '/traveler/package-bookings/$bookingId/payments',
      );
      final raw = res.data['data'];
      final attempts = raw is Map ? raw['attempts'] : null;
      if (attempts is! List) {
        return const PackageRepoResult.failure('Format data pembayaran paket tidak valid.');
      }
      return PackageRepoResult.success(attempts
          .whereType<Map>()
          .map((e) =>
              PackagePaymentAttempt.fromJson(Map<String, dynamic>.from(e)))
          .toList());
    } on DioException catch (e) {
      return PackageRepoResult.failure(
        _dioMessage(e, 'Gagal memuat status pembayaran.'),
        isNetworkError: _isNetworkDioError(e),
      );
    } catch (_) {
      return const PackageRepoResult.failure('Gagal memuat status pembayaran.');
    }
  }

  /// Status perjalanan (trip operations) untuk booking ini.
  /// `data` null = tidak ada/404; kegagalan jaringan/server dibedakan lewat message.
  Future<PackageRepoResult<PackageBookingTrip?>> getBookingTrip(
      String bookingId) async {
    try {
      final res = await ApiClient.get(
        '/traveler/package-bookings/$bookingId/trip',
      );
      final raw = res.data['data'];
      if (raw == null) return const PackageRepoResult.success(null);
      if (raw is! Map) {
        return const PackageRepoResult.failure('Format data perjalanan tidak valid.');
      }
      return PackageRepoResult.success(
          PackageBookingTrip.fromJson(Map<String, dynamic>.from(raw)));
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return const PackageRepoResult.success(null);
      }
      return PackageRepoResult.failure(
        _dioMessage(e, 'Gagal memuat status perjalanan.'),
        isNetworkError: _isNetworkDioError(e),
      );
    } catch (_) {
      return const PackageRepoResult.failure('Gagal memuat status perjalanan.');
    }
  }
}
