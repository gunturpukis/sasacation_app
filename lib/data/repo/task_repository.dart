import 'package:dio/dio.dart';
import 'package:sasacation/data/api/api_client.dart';
import 'package:sasacation/data/model/task_model.dart';

/// F10: repository travel tasks.
class TaskRepository {
  Future<List<TaskModel>> getMyTasks({bool? upcoming}) async {
    final res = await ApiClient.get('/tasks/my', params: {
      if (upcoming != null) 'upcoming': upcoming,
    });
    final raw = res.data['data'];
    if (raw is! List) {
      throw const FormatException('Format data task tidak valid.');
    }
    return raw
        .whereType<Map>()
        .map((e) {
          try {
            return TaskModel.fromJson(Map<String, dynamic>.from(e));
          } catch (_) {
            return null;
          }
        })
        .whereType<TaskModel>()
        .toList();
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

  Future<Map<String, dynamic>> createTask({
    required String title,
    required String kind,
    String? detail,
  }) async {
    try {
      await ApiClient.post('/tasks', data: {
        'title': title,
        'kind': kind,
        if (detail != null && detail.isNotEmpty) 'detail': detail,
      });
      return {'success': true};
    } on DioException catch (e) {
      return {
        'success': false,
        'message': _msg(e, 'Gagal membuat task. Coba lagi.'),
      };
    } catch (_) {
      return {'success': false, 'message': 'Gagal membuat task. Coba lagi.'};
    }
  }

  Future<Map<String, dynamic>> setDone({required String id, required bool done}) async {
    try {
      await ApiClient.patch('/tasks/$id/done', data: {'done': done});
      return {'success': true};
    } on DioException catch (e) {
      return {'success': false, 'message': _msg(e, 'Gagal memperbarui task. Coba lagi.')};
    } catch (_) {
      return {'success': false, 'message': 'Gagal memperbarui task. Coba lagi.'};
    }
  }

  Future<Map<String, dynamic>> deleteTask(String id) async {
    try {
      await ApiClient.delete('/tasks/$id');
      return {'success': true};
    } on DioException catch (e) {
      return {'success': false, 'message': _msg(e, 'Gagal menghapus task. Coba lagi.')};
    } catch (_) {
      return {'success': false, 'message': 'Gagal menghapus task. Coba lagi.'};
    }
  }
}
