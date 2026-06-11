import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/app_exception.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';
import '../models/task_model.dart';

// Implementasi repositori Task dengan local cache fallback
class TaskRepositoryImpl implements TaskRepository {
  // ignore: prefer_initializing_formals
  TaskRepositoryImpl({
    required Dio dio,
    required SharedPreferences prefs,
  })  : _dio = dio,
        _prefs = prefs;

  final Dio _dio;
  final SharedPreferences _prefs;

  // GET /tasks

  @override
  Future<List<TaskEntity>> getTasks() async {
    try {
      final response = await _dio.get('/tasks');
      final List<dynamic> data = response.data['data'] as List<dynamic>;
      final tasks = data
          .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
          .toList();

      // Simpan ke cache lokal tiap kali berhasil fetch dari network
      await _cacheTasks(tasks);
      return tasks;
    } on DioException catch (e) {
      final appEx = e.error;
      if (appEx is AppException && appEx.message.contains('internet')) {
        // Jika offline, pakai data cache lokal sebagai fallback
        final cached = _loadCachedTasks();
        if (cached != null) return cached;
      }
      throw _unwrap(e);
    }
  }

  // GET /tasks/:id

  @override
  Future<TaskEntity> getTaskById(String id) async {
    try {
      final response = await _dio.get('/tasks/$id');
      return TaskModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _unwrap(e);
    }
  }

  // POST /tasks

  @override
  Future<TaskEntity> createTask({
    required String title,
    required String description,
  }) async {
    try {
      final response = await _dio.post(
        '/tasks',
        data: {'title': title, 'description': description},
      );
      return TaskModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _unwrap(e);
    }
  }

  // PATCH /tasks/:id/status

  @override
  Future<TaskEntity> updateTaskStatus({
    required String id,
    required TaskStatus status,
  }) async {
    try {
      final response = await _dio.patch(
        '/tasks/$id/status',
        data: {'status': status.toApiString()},
      );
      return TaskModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _unwrap(e);
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    try {
      await _dio.delete('/tasks/$id');
      final cached = _loadCachedTasks();
      if (cached != null) {
        final updated = cached
            .where((t) => t.id != id)
            .map((e) => TaskModel.fromEntity(e))
            .toList();
        await _cacheTasks(updated);
      }
    } on DioException catch (e) {
      throw _unwrap(e);
    }
  }

  // Helper caching local

  Future<void> _cacheTasks(List<TaskModel> tasks) async {
    final encoded = jsonEncode(tasks.map((t) => t.toJson()).toList());
    await _prefs.setString(AppConstants.cachedTasksKey, encoded);
  }

  List<TaskEntity>? _loadCachedTasks() {
    final raw = _prefs.getString(AppConstants.cachedTasksKey);
    if (raw == null) return null;
    try {
      final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  // Konversi error DioException ke AppException internal

  AppException _unwrap(DioException e) {
    if (e.error is AppException) return e.error as AppException;
    return AppException.unknown();
  }
}
