import 'package:dio/dio.dart';
import 'package:sasacation/data/api/api_client.dart';
import 'package:sasacation/data/model/group_model.dart';

/// F8: repository budget grup.
class GroupRepository {
  GroupModel? _parse(dynamic raw) {
    if (raw is! Map) return null;
    try {
      return GroupModel.fromJson(Map<String, dynamic>.from(raw));
    } catch (_) {
      return null;
    }
  }

  Future<List<GroupModel>> getMyGroups() async {
    final res = await ApiClient.get('/groups/my');
    final raw = res.data['data'];
    if (raw is! List) {
      throw const FormatException('Format data grup tidak valid.');
    }
    return raw
        .whereType<Map>()
        .map((e) => _parse(e))
        .whereType<GroupModel>()
        .toList();
  }

  Future<GroupModel?> getGroup(String id) async {
    try {
      final res = await ApiClient.get('/groups/$id');
      final raw = res.data['data'];
      if (raw == null) return null;
      final group = _parse(raw);
      if (group == null) {
        throw const FormatException('Format data grup tidak valid.');
      }
      return group;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  String _msg(DioException e, String fallback) {
    final data = e.response?.data;
    if (data is Map && data['message'] is String && (data['message'] as String).trim().isNotEmpty) {
      return data['message'] as String;
    }
    final isNetwork = e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout;
    return isNetwork ? 'Koneksi bermasalah. Periksa jaringan lalu coba lagi.' : fallback;
  }

  Future<Map<String, dynamic>> createGroup({
    required String name,
    String? destination,
    double? budgetTotal,
  }) async {
    try {
      final res = await ApiClient.post('/groups', data: {
        'name': name,
        if (destination != null && destination.isNotEmpty)
          'destination': destination,
        if (budgetTotal != null) 'budget_total': budgetTotal,
      });
      final group = _parse(res.data['data']);
      if (group == null) {
        return {'success': false, 'message': 'Respons grup tidak valid.'};
      }
      return {'success': true, 'group': group};
    } on DioException catch (e) {
      return {'success': false, 'message': _msg(e, 'Gagal membuat grup. Coba lagi.')};
    } catch (_) {
      return {'success': false, 'message': 'Gagal membuat grup. Coba lagi.'};
    }
  }

  Future<Map<String, dynamic>> addExpense({
    required String groupId,
    required String label,
    required double amount,
    String? category,
  }) async {
    try {
      await ApiClient.post('/groups/$groupId/expenses', data: {
        'label': label,
        'amount': amount,
        if (category != null && category.isNotEmpty)
          'category': category,
      });
      return {'success': true};
    } on DioException catch (e) {
      return {'success': false, 'message': _msg(e, 'Gagal menambah pengeluaran. Coba lagi.')};
    } catch (_) {
      return {'success': false, 'message': 'Gagal menambah pengeluaran. Coba lagi.'};
    }
  }

  Future<Map<String, dynamic>> deleteExpense({
    required String groupId,
    required String expenseId,
  }) async {
    try {
      await ApiClient.delete('/groups/$groupId/expenses/$expenseId');
      return {'success': true};
    } on DioException catch (e) {
      return {'success': false, 'message': _msg(e, 'Gagal menghapus pengeluaran. Coba lagi.')};
    } catch (_) {
      return {'success': false, 'message': 'Gagal menghapus pengeluaran. Coba lagi.'};
    }
  }
}
