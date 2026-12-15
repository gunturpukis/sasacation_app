import 'package:dio/dio.dart';
import '../api/api_client.dart';
import '../model/explore_model.dart';

/// Hasil repository booking hotel yang membedakan sukses-kosong vs kegagalan.
class BookingRepoResult<T> {
  final T? data;
  final String? message;
  final bool isNetworkError;

  const BookingRepoResult.success(this.data)
      : message = null,
        isNetworkError = false;
  const BookingRepoResult.failure(this.message, {this.isNetworkError = false})
      : data = null;

  bool get ok => message == null;
}

bool _isNetwork(DioException e) =>
    e.type == DioExceptionType.connectionError ||
    e.type == DioExceptionType.connectionTimeout ||
    e.type == DioExceptionType.sendTimeout ||
    e.type == DioExceptionType.receiveTimeout;

String _message(DioException e, String fallback) {
  final data = e.response?.data;
  if (data is Map && data['message'] is String && (data['message'] as String).trim().isNotEmpty) {
    return data['message'] as String;
  }
  return _isNetwork(e)
      ? 'Koneksi bermasalah. Periksa jaringan lalu coba lagi.'
      : fallback;
}

/// Repository booking hotel (funnel OTA lama).
///
/// Dipisah dari [ExploreRepository] agar tanggung jawab domain tidak
/// bercampur (lihat Sasacation Master Spec §12 "Domain cleanup").
class BookingRepository {
  // Buat booking baru
  Future<Map<String, dynamic>> createBooking({
    required String hotelId,
    required DateTime checkIn,
    required DateTime checkOut,
    required int guestCount,
    String? notes,
  }) async {
    try {
      final res = await ApiClient.post('/bookings', data: {
        'hotelId': hotelId,
        'checkIn': checkIn.toIso8601String(),
        'checkOut': checkOut.toIso8601String(),
        'guestCount': guestCount,
        'notes': ?notes,
      });
      return {
        'success': true,
        'booking': BookingModel.fromJson(res.data['data']),
        'message': res.data['message'],
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data?['message'] ?? 'Gagal membuat booking',
      };
    }
  }

  // Ambil booking milik user yang sedang login
  Future<BookingRepoResult<List<BookingModel>>> getMyBookings() async {
    try {
      final res = await ApiClient.get('/bookings/my');
      final data = res.data['data'];
      if (data is! List) {
        return const BookingRepoResult.failure('Format data booking tidak valid.');
      }
      return BookingRepoResult.success(
          data.map((e) => BookingModel.fromJson(e)).toList());
    } on DioException catch (e) {
      return BookingRepoResult.failure(
        _message(e, 'Gagal memuat booking. Coba lagi.'),
        isNetworkError: _isNetwork(e),
      );
    } catch (_) {
      return const BookingRepoResult.failure('Gagal memuat booking. Coba lagi.');
    }
  }

  // Detail booking
  Future<BookingRepoResult<BookingModel?>> getBookingById(String id) async {
    try {
      final res = await ApiClient.get('/bookings/$id');
      final raw = res.data['data'];
      if (raw is! Map) {
        return const BookingRepoResult.failure('Format data booking tidak valid.');
      }
      return BookingRepoResult.success(
          BookingModel.fromJson(Map<String, dynamic>.from(raw)));
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return const BookingRepoResult.success(null);
      }
      return BookingRepoResult.failure(
        _message(e, 'Gagal memuat detail booking. Coba lagi.'),
        isNetworkError: _isNetwork(e),
      );
    } catch (_) {
      return const BookingRepoResult.failure('Gagal memuat detail booking. Coba lagi.');
    }
  }

  // Batalkan booking
  Future<Map<String, dynamic>> cancelBooking(String id) async {
    try {
      final res = await ApiClient.patch('/bookings/$id/cancel');
      return {'success': true, 'message': res.data['message']};
    } on DioException catch (e) {
      return {
        'success': false,
        'message': _message(e, 'Gagal membatalkan booking. Coba lagi.'),
      };
    } catch (_) {
      return {'success': false, 'message': 'Gagal membatalkan booking. Coba lagi.'};
    }
  }

  /// F11: jadwalkan ulang booking confirmed. Kembalikan selisih harga
  /// (price_diff > 0 = perlu bayar tambahan, belum otomatis).
  Future<Map<String, dynamic>> rescheduleBooking({
    required String id,
    required DateTime checkIn,
    required DateTime checkOut,
  }) async {
    try {
      final res = await ApiClient.patch('/bookings/$id/reschedule', data: {
        'checkIn': checkIn.toIso8601String(),
        'checkOut': checkOut.toIso8601String(),
      });
      final data = res.data['data'] as Map<String, dynamic>? ?? {};
      double numVal(String key) {
        final v = data[key];
        if (v is num) return v.toDouble();
        return double.tryParse('$v') ?? 0;
      }

      return {
        'success': true,
        'message': res.data['message'] ?? 'Jadwal booking diperbarui',
        'priceDiff': numVal('price_diff'),
        'newTotal': numVal('new_total'),
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': _message(e, 'Gagal menjadwalkan ulang. Coba lagi.'),
      };
    } catch (_) {
      return {'success': false, 'message': 'Gagal menjadwalkan ulang. Coba lagi.'};
    }
  }

  /// S1.3: info resume penuh (termasuk `expiresAt` untuk countdown).
  /// 404 = tidak ada pembayaran aktif (success null, bukan error).
  Future<BookingRepoResult<Map<String, dynamic>?>> getResumeInfo(
      String bookingId) async {
    try {
      final res = await ApiClient.get('/checkout/resume/$bookingId');
      final data = res.data['data'];
      return BookingRepoResult.success(
          data is Map ? Map<String, dynamic>.from(data) : null);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return const BookingRepoResult.success(null);
      }
      return BookingRepoResult.failure(
        _message(e, 'Gagal memuat info pembayaran. Coba lagi.'),
        isNetworkError: _isNetwork(e),
      );
    } catch (_) {
      return const BookingRepoResult.failure(
          'Gagal memuat info pembayaran. Coba lagi.');
    }
  }

  /// Lanjutkan pembayaran booking pending (F1): ambil Snap `redirectUrl`
  /// yang masih aktif. 404 = tidak ada pembayaran aktif → panggil
  /// `/checkout/pay` ulang (di luar scope fungsi ini).
  Future<Map<String, dynamic>> resumePayment(String bookingId) async {
    try {
      final res = await ApiClient.get('/checkout/resume/$bookingId');
      final raw = res.data['data'];
      if (raw is! Map || raw['redirectUrl'] is! String) {
        return {
          'success': false,
          'message': 'Respons pembayaran tidak valid. Coba lagi.',
        };
      }
      return {'success': true, 'redirectUrl': raw['redirectUrl'] as String};
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      return {
        'success': false,
        'message': code == 404
            ? 'Tidak ada pembayaran aktif untuk booking ini'
            : _message(e, 'Gagal melanjutkan pembayaran. Coba lagi.'),
      };
    } catch (_) {
      return {'success': false, 'message': 'Gagal melanjutkan pembayaran. Coba lagi.'};
    }
  }
}
