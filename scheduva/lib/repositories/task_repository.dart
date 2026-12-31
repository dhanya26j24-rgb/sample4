import 'dart:convert';

import '../models/task_item.dart';
import '../storage/local_storage.dart';

class TaskRepository {
  const TaskRepository({LocalStorage? storage})
      : _storage = storage ?? const LocalStorage();

  static const String _tasksKey = 'scheduva_tasks';
  final LocalStorage _storage;

  Future<List<TaskItem>> fetchAll() async {
    final raw = await _storage.readString(_tasksKey);
    if (raw == null || raw.isEmpty) return [];
    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => TaskItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveAll(List<TaskItem> tasks) async {
    final encoded = jsonEncode(tasks.map((t) => t.toJson()).toList());
    await _storage.writeString(_tasksKey, encoded);
  }
}
