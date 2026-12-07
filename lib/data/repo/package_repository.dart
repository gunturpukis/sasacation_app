import 'package:dio/dio.dart';
import '../api/api_client.dart';
import '../model/package_model.dart';

/// Repository traveler-facing untuk paket travel (`/api/traveler/*`).
///
/// Pemisahan dari alur hotel: endpoint, model, dan status booking berbeda.
/// Harga/total selalu berasal dari server; client tidak menghitung tagihan.
class PackageRepository {
  Future<List<TravelPackage>> getPackages({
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
      if (raw is! List) return [];
      return raw
          .whereType<Map>()
          .map((e) => TravelPackage.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<PackageDetail?> getPackage(String packageId) async {
    try {
      final res = await ApiClient.get('/traveler/packages/$packageId');
      final raw = res.data['data'];
      if (raw is! Map) return null;
      return PackageDetail.fromJson(Map<String, dynamic>.from(raw));
    } catch (_) {
      return null;
    }
  }

  Future<List<Departure>> getDepartures(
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
      if (raw is! List) return [];
      return raw
          .whereType<Map>()
          .map((e) => Departure.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return [];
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
        'message': e.response?.data?['message'] ?? 'Gagal membuat booking paket',
      };
    }
  }

  Future<List<PackageBooking>> getMyBookings({
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final res = await ApiClient.get('/traveler/package-bookings', params: {
        'limit': limit,
        'offset': offset,
      });
      final raw = res.data['data'];
      if (raw is! List) return [];
      return raw
          .whereType<Map>()
          .map((e) => PackageBooking.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<PackageBookingDetail?> getMyBooking(String bookingId) async {
    try {
      final res = await ApiClient.get('/traveler/package-bookings/$bookingId');
      final raw = res.data['data'];
      if (raw is! Map) return null;
      return PackageBookingDetail.fromJson(Map<String, dynamic>.from(raw));
    } catch (_) {
      return null;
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
        'message':
            e.response?.data?['message'] ?? 'Gagal membatalkan booking paket',
      };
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
      return {
        'success': true,
        'attempt': raw is Map
            ? PackagePaymentAttempt.fromJson(
                Map<String, dynamic>.from(raw),
              )
            : null,
        'message': res.data['message'],
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message':
            e.response?.data?['message'] ?? 'Gagal membuat pembayaran paket',
      };
    }
  }

  Future<List<PackagePaymentAttempt>> getPayments(String bookingId) async {
    try {
      final res = await ApiClient.get(
        '/traveler/package-bookings/$bookingId/payments',
      );
      final raw = res.data['data'];
      final attempts = raw is Map ? raw['attempts'] : null;
      if (attempts is! List) return [];
      return attempts
          .whereType<Map>()
          .map((e) =>
              PackagePaymentAttempt.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Status perjalanan (trip operations) untuk booking ini. Mengembalikan null
  /// bila gagal; `trip` di dalamnya bisa null bila operator belum membuat trip.
  Future<PackageBookingTrip?> getBookingTrip(String bookingId) async {
    try {
      final res = await ApiClient.get(
        '/traveler/package-bookings/$bookingId/trip',
      );
      final raw = res.data['data'];
      if (raw is! Map) return null;
      return PackageBookingTrip.fromJson(Map<String, dynamic>.from(raw));
    } catch (_) {
      return null;
    }
  }
}
