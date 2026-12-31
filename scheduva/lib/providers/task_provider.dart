import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/task_item.dart';
import '../repositories/task_repository.dart';

class TaskProvider extends ChangeNotifier {
  TaskProvider({
    TaskRepository? repository,
    Uuid? uuid,
  })  : _repository = repository ?? const TaskRepository(),
        _uuid = uuid ?? const Uuid();

  final TaskRepository _repository;
  final Uuid _uuid;

  List<TaskItem> _tasks = [];
  bool _isLoading = false;

  List<TaskItem> get tasks => List.unmodifiable(_tasks);
  bool get isLoading => _isLoading;

  bool isOverdue(TaskItem task) {
    if (task.status == TaskStatus.completed) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(
      task.dueDate.year,
      task.dueDate.month,
      task.dueDate.day,
    );
    return dueDay.isBefore(today);
  }

  int get completedCount =>
      _tasks.where((t) => t.status == TaskStatus.completed).length;

  int get overdueCount => _tasks.where(isOverdue).length;

  int get pendingCount => _tasks
      .where((t) => t.status != TaskStatus.completed && !isOverdue(t))
      .length;

  double get completionRate =>
      _tasks.isEmpty ? 0.0 : completedCount / _tasks.length;

  int get completionPercentage => (completionRate * 100).round();

  List<TaskItem> get upcomingDeadlines {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _tasks
        .where((t) {
          if (t.status == TaskStatus.completed) return false;
          final dueDay =
              DateTime(t.dueDate.year, t.dueDate.month, t.dueDate.day);
          return !dueDay.isBefore(today);
        })
        .take(3)
        .toList();
  }

  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();

    final saved = await _repository.fetchAll();
    if (saved.isNotEmpty) {
      _tasks = saved;
    } else {
      final now = DateTime.now();
      _tasks = [
        TaskItem(
          id: _uuid.v4(),
          name: 'Prepare income certificate copy',
          description: 'Needed for National Scholarship renewal',
          dueDate: now.add(const Duration(days: 5)),
          priority: TaskPriority.high,
          status: TaskStatus.pending,
        ),
        TaskItem(
          id: _uuid.v4(),
          name: 'Verify bank passbook details',
          description: 'Confirm account number matches ID proof',
          dueDate: now.add(const Duration(days: 10)),
          priority: TaskPriority.medium,
          status: TaskStatus.inProgress,
        ),
      ];
    }

    _sort();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTask({
    required String name,
    String description = '',
    required DateTime dueDate,
    TaskPriority priority = TaskPriority.medium,
    TaskStatus status = TaskStatus.pending,
  }) async {
    final task = TaskItem(
      id: _uuid.v4(),
      name: name.trim(),
      description: description.trim(),
      dueDate: dueDate,
      priority: priority,
      status: status,
    );
    _tasks = [..._tasks, task];
    _sort();
    notifyListeners();
    await _repository.saveAll(_tasks);
  }

  Future<void> updateTask({
    required String id,
    required String name,
    String description = '',
    required DateTime dueDate,
    required TaskPriority priority,
    required TaskStatus status,
  }) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;

    _tasks[index] = _tasks[index].copyWith(
      name: name.trim(),
      description: description.trim(),
      dueDate: dueDate,
      priority: priority,
      status: status,
    );
    _sort();
    notifyListeners();
    await _repository.saveAll(_tasks);
  }

  Future<void> toggleCompleted(String id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;

    final current = _tasks[index].status;
    final next = current == TaskStatus.completed
        ? TaskStatus.pending
        : TaskStatus.completed;
    _tasks[index] = _tasks[index].copyWith(status: next);
    notifyListeners();
    await _repository.saveAll(_tasks);
  }

  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
    await _repository.saveAll(_tasks);
  }

  void _sort() {
    _tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));
  }
}
