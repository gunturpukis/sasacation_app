
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

import '../api/api_client.dart';
import '../model/payment_model.dart';

bool _isNetwork(DioException e) =>
    e.type == DioExceptionType.connectionError ||
    e.type == DioExceptionType.connectionTimeout ||
    e.type == DioExceptionType.sendTimeout ||
    e.type == DioExceptionType.receiveTimeout;

String _msg(DioException e, String fallback) {
  final data = e.response?.data;
  if (data is Map && data['message'] is String && (data['message'] as String).trim().isNotEmpty) {
    return data['message'] as String;
  }
  return _isNetwork(e)
      ? 'Koneksi bermasalah. Periksa jaringan lalu coba lagi.'
      : fallback;
}

/// Repository: PaymentRepository
/// Riwayat pembayaran REAL — pengganti jujur dari konsep "Travel Wallet"
/// di mockup yang datanya fiktif (lihat catatan di payment_history_screen.dart).
class PaymentRepository {
  Future<Map<String, dynamic>> getPaymentHistory() async {
    try {
      final res = await ApiClient.get('/payments');
      final raw = res.data['data'];
      if (raw is! List) {
        return {
          'payments': <PaymentModel>[],
          'totalSpent': 0.0,
          'error': 'Format data pembayaran tidak valid.',
        };
      }
      final list = raw
          .whereType<Map>()
          .map((p) => PaymentModel.fromJson(Map<String, dynamic>.from(p)))
          .toList();
      return {
        'payments': list,
        'totalSpent': double.parse((res.data['totalSpent'] ?? 0).toString()),
      };
    } on DioException catch (e) {
      return {
        'payments': <PaymentModel>[],
        'totalSpent': 0.0,
        'error': _msg(e, 'Gagal memuat riwayat pembayaran.'),
      };
    } catch (_) {
      return {
        'payments': <PaymentModel>[],
        'totalSpent': 0.0,
        'error': 'Gagal memuat riwayat pembayaran.',
      };
    }
  }

  /// F12: unduh invoice PDF (hanya status success, pemilik/admin — aturan
  /// backend: pending → 422, asing/tak ada → 404). Berkas disimpan ke
  /// direktori temporer dan path-nya dikembalikan untuk dibuka.
  Future<Map<String, dynamic>> downloadInvoice(String transactionId) async {
    try {
      final res = await ApiClient.instance.get(
        '/payments/$transactionId/invoice',
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = res.data as List<int>;
      final safeId = transactionId.replaceAll(RegExp(r'[^A-Za-z0-9-]'), '_');
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/INV-$safeId.pdf');
      await file.writeAsBytes(bytes, flush: true);
      return {'success': true, 'path': file.path};
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      return {
        'success': false,
        'message': code == 404
            ? 'Invoice tidak ditemukan'
            : code == 422
                ? 'Invoice hanya tersedia untuk pembayaran sukses'
                : _msg(e, 'Gagal mengunduh invoice.'),
      };
    } catch (_) {
      return {'success': false, 'message': 'Gagal menyimpan berkas invoice'};
    }
  }
}

/// F9: kartu Travel Pass loyalitas (tanpa nomor kartu palsu — pass_id
/// sebagai ID member) + transfer saldo antar user.
class LoyaltyInfo {
  final String passId;
  final int points;
  final String tier;
  final int tripsCompleted;
  final String? memberSince;

  const LoyaltyInfo({
    required this.passId,
    required this.points,
    required this.tier,
    required this.tripsCompleted,
    this.memberSince,
  });

  factory LoyaltyInfo.fromJson(Map<String, dynamic> json) {
    int intVal(dynamic v) =>
        v is num ? v.toInt() : int.tryParse('$v') ?? 0;
    return LoyaltyInfo(
      passId: (json['pass_id'] ?? '').toString(),
      points: intVal(json['points']),
      tier: (json['tier'] ?? 'Bronze').toString(),
      tripsCompleted: intVal(json['trips_completed']),
      memberSince: json['member_since']?.toString(),
    );
  }
}

class LoyaltyRepoResult {
  final LoyaltyInfo? info;
  final String? message;
  final bool isNetworkError;

  const LoyaltyRepoResult.success(this.info)
      : message = null,
        isNetworkError = false;
  const LoyaltyRepoResult.failure(this.message, {this.isNetworkError = false})
      : info = null;

  bool get ok => message == null;
}

class WalletRepository {
  Future<LoyaltyRepoResult> getLoyalty() async {
    try {
      final res = await ApiClient.get('/loyalty');
      final raw = res.data['data'];
      if (raw is! Map) {
        return const LoyaltyRepoResult.failure('Data loyalitas tidak tersedia');
      }
      return LoyaltyRepoResult.success(
          LoyaltyInfo.fromJson(Map<String, dynamic>.from(raw)));
    } on DioException catch (e) {
      final isNetwork = e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout;
      return LoyaltyRepoResult.failure(
        e.response?.data is Map && e.response?.data['message'] is String
            ? e.response?.data['message'] as String
            : isNetwork
                ? 'Koneksi bermasalah. Periksa jaringan lalu coba lagi.'
                : 'Gagal memuat loyalitas. Coba lagi.',
        isNetworkError: isNetwork,
      );
    } catch (_) {
      return const LoyaltyRepoResult.failure('Gagal memuat loyalitas. Coba lagi.');
    }
  }

  Future<Map<String, dynamic>> transfer({
    required String email,
    required double amount,
    String? note,
  }) async {
    try {
      await ApiClient.post('/wallet/transfer', data: {
        'email': email,
        'amount': amount,
        if (note != null && note.isNotEmpty) 'note': note,
      });
      return {'success': true};
    } on DioException catch (e) {
      return {
        'success': false,
        'message': _msg(e, 'Transfer gagal. Coba lagi.'),
      };
    } catch (_) {
      return {'success': false, 'message': 'Transfer gagal. Coba lagi.'};
    }
  }
}
 