import 'package:dio/dio.dart';
import '../api/api_client.dart';
import '../model/ai_model.dart';

bool _isNetwork(DioException e) =>
    e.type == DioExceptionType.connectionError ||
    e.type == DioExceptionType.connectionTimeout ||
    e.type == DioExceptionType.sendTimeout ||
    e.type == DioExceptionType.receiveTimeout;

bool _isTimeout(DioException e) =>
    e.type == DioExceptionType.receiveTimeout ||
    e.type == DioExceptionType.sendTimeout;

String _msg(DioException e, String fallback) {
  final data = e.response?.data;
  if (data is Map && data['message'] is String && (data['message'] as String).trim().isNotEmpty) {
    return data['message'] as String;
  }
  if (_isNetwork(e)) {
    return 'Koneksi bermasalah. Periksa jaringan lalu coba lagi.';
  }
  return fallback;
}
 
class AiRepository {
  // ─── 1. Chat ─────────────────────────────────────────────────────────────
  // PERUBAHAN: sekarang kirim & terima sessionId, supaya backend tahu ini
  // sambungan dari percakapan yang mana (untuk persist ke chat_messages).
  // sessionId null di call pertama = backend akan buat sesi baru otomatis.
  Future<Map<String, dynamic>> sendMessage(
    List<ChatMessage> messages, {
    String? sessionId,
  }) async {
    try {
      final res = await ApiClient.post('/ai/chat',
          data: {
            'messages': messages.map((m) => m.toJson()).toList(),
            'sessionId': ?sessionId,
          },
          // FIX: sebelumnya 90 detik, ternyata tidak cukup lagi. Sejak chat
          // bisa memicu Agent Workflow penuh (deteksi intent + Hotel/
          // Restaurant/Activity/Budget/Composer Agent — lihat aiController.js),
          // satu request chat bisa membutuhkan waktu setara trip-plan (yang
          // sudah butuh 180s) ditambah waktu deteksi intent kalau regex
          // shortcut tidak kena. 220s dipilih sebagai margin aman, BUKAN
          // ekspektasi normal — kalau di device Anda ternyata masih sering
          // timeout di 220s, itu sinyal composer perlu dioptimalkan
          // (num_predict/topK diperkecil), bukan sekadar naikkan timeout lagi.
          timeout: const Duration(seconds: 220));
      final data = res.data['data'];
      if (data is! Map) {
        return {'success': false, 'message': 'Respons AI tidak valid. Coba lagi.'};
      }
      final reply = data['reply'];
      if (reply is! String || reply.trim().isEmpty) {
        return {'success': false, 'message': 'Respons AI tidak valid. Coba lagi.'};
      }
      return {
        'success': true,
        'reply': reply,
        // null kalau guest (backend tidak buat sesi untuk user belum login)
        'sessionId': data['sessionId'] as String?,
        // Terisi kalau backend mendeteksi intent trip-planning dari pesan ini
        // dan langsung menjalankan Agent Workflow (lihat aiController.js #4)
        'tripPlan': data['tripPlan'] is Map
            ? TripPlan.fromJson(Map<String, dynamic>.from(data['tripPlan'] as Map))
            : null,
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': _isTimeout(e)
            ? 'AI sedang lama merespons (timeout). Coba lagi sebentar lagi.'
            : _msg(e, 'AI tidak tersedia saat ini'),
      };
    } catch (_) {
      return {'success': false, 'message': 'AI tidak tersedia saat ini'};
    }
  }
 
  // ─── 1b. Restore riwayat chat terakhir ──────────────────────────────────
  // Dipanggil sekali saat AiBloc dibuat (app startup) supaya chat dengan Sasa
  // tidak "amnesia" tiap buka app. Hanya berlaku untuk user yang login —
  // guest tidak punya riwayat tersimpan di server.
  Future<Map<String, dynamic>> fetchLatestSession() async {
    try {
      final res = await ApiClient.get('/chat/sessions/latest');
      final data = res.data['data'];
      if (data == null) {
        return {'success': true, 'sessionId': null, 'messages': <ChatMessage>[]};
      }
      if (data is! Map) {
        return {'success': false, 'sessionId': null, 'messages': <ChatMessage>[]};
      }
      final rawMessages = data['messages'];
      if (rawMessages is! List) {
        return {'success': false, 'sessionId': null, 'messages': <ChatMessage>[]};
      }
      final messages = rawMessages
          .whereType<Map>()
          .map((m) => ChatMessage.fromJson(Map<String, dynamic>.from(m)))
          .toList();
      return {
        'success': true,
        'sessionId': data['sessionId'] as String?,
        'messages': messages,
      };
    } on DioException {
      // Gagal restore (offline, belum login, dll) → bukan fatal, AiBloc
      // cukup mulai dari AiInitial seperti biasa
      return {'success': false, 'sessionId': null, 'messages': <ChatMessage>[]};
    } catch (_) {
      return {'success': false, 'sessionId': null, 'messages': <ChatMessage>[]};
    }
  }
 
  // ─── 2. Smart Search ──────────────────────────────────────────────────────
  Future<Map<String, dynamic>> smartSearch(String query) async {
    try {
      final res = await ApiClient.post('/ai/search',
          data: {'query': query}, timeout: const Duration(seconds: 60));
      final data = res.data['data'];
      if (data is! Map) {
        return {'success': false, 'message': 'Respons pencarian AI tidak valid.'};
      }
      return {
        'success': true,
        'result': SmartSearchResult.fromJson(Map<String, dynamic>.from(data)),
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': _isTimeout(e)
            ? 'AI sedang lama merespons (timeout). Coba lagi sebentar lagi.'
            : _msg(e, 'Search gagal. Coba lagi.'),
      };
    } catch (_) {
      return {'success': false, 'message': 'Search gagal. Coba lagi.'};
    }
  }
 
  // ─── 3. Generate Description ──────────────────────────────────────────────
  Future<Map<String, dynamic>> generateDescription({
    required String type,
    required String name,
    required String location,
    List<String>? amenities,
    double? price,
    double? rating,
  }) async {
    try {
      final res = await ApiClient.post('/ai/generate-description', data: {
        'type': type,
        'name': name,
        'location': location,
        'amenities': ?amenities,
        'price': ?price,
        'rating': ?rating,
      });
      final data = res.data['data'];
      final description = data is Map ? data['description'] : null;
      if (description is! String || description.trim().isEmpty) {
        return {'success': false, 'message': 'Respons deskripsi AI tidak valid.'};
      }
      return {
        'success': true,
        'description': description,
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': _msg(e, 'Gagal generate deskripsi. Coba lagi.'),
      };
    } catch (_) {
      return {'success': false, 'message': 'Gagal generate deskripsi. Coba lagi.'};
    }
  }
 
  // ─── 4. Trip Planner ──────────────────────────────────────────────────────
  Future<Map<String, dynamic>> generateTripPlan({
    required int duration,
    required double budget,
    required List<String> interests,
    String? startDate,
    String? groupType,
  }) async {
    try {
      final res = await ApiClient.post('/ai/trip-plan',
          data: {
            'duration': duration,
            'budget': budget,
            'interests': interests,
            'startDate': ?startDate,
            'groupType': ?groupType,
          },
          // Itinerary JSON panjang — paling lambat dari semua fitur AI.
          // Terukur bisa 120-150 detik+ pada Ollama lokal (CPU/GPU consumer),
          // kasih ruang timeout paling lega.
          timeout: const Duration(seconds: 180));
      final data = res.data['data'];
      if (data is! Map) {
        return {'success': false, 'message': 'Respons trip plan tidak valid.'};
      }
      return {
        'success': true,
        'plan': TripPlan.fromJson(Map<String, dynamic>.from(data)),
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': _isTimeout(e)
            ? 'AI sedang lama merespons (timeout). Coba kurangi durasi trip atau coba lagi.'
            : _msg(e, 'Gagal membuat trip plan. Coba lagi.'),
      };
    } catch (_) {
      return {'success': false, 'message': 'Gagal membuat trip plan. Coba lagi.'};
    }
  }
}
