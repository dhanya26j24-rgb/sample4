import 'package:flutter/foundation.dart';

import '../models/schedule_item.dart';
import '../repositories/schedule_repository.dart';
import '../services/schedule_service.dart';

class ScheduleProvider extends ChangeNotifier {
  ScheduleProvider({
    ScheduleRepository? repository,
    ScheduleService? service,
  })  : _repository = repository ?? const ScheduleRepository(),
        _service = service ?? ScheduleService();

  final ScheduleRepository _repository;
  final ScheduleService _service;

  List<ScheduleItem> _items = [];
  bool _isLoading = false;

  List<ScheduleItem> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;

  int get completedCount => _items.where((item) => item.isCompleted).length;
  int get pendingCount => _items.where((item) => !item.isCompleted).length;

  Future<void> loadSchedule() async {
    _isLoading = true;
    notifyListeners();

    final saved = await _repository.fetchAll();
    _items = _service.sortByStartTime(
      saved.isNotEmpty ? saved : _service.defaultItems(),
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addItem({
    required String title,
    String description = '',
    required DateTime startTime,
    String category = 'General',
  }) async {
    final newItem = _service.createItem(
      title: title,
      description: description,
      startTime: startTime,
      category: category,
    );
    _items = _service.sortByStartTime([..._items, newItem]);
    notifyListeners();
    await _repository.saveAll(_items);
  }

  Future<void> updateItem({
    required String id,
    required String title,
    String description = '',
    required DateTime startTime,
    String category = 'General',
  }) async {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return;

    _items[index] = _items[index].copyWith(
      title: title.trim(),
      description: description.trim(),
      startTime: startTime,
      category: category,
    );
    _items = _service.sortByStartTime(_items);
    notifyListeners();
    await _repository.saveAll(_items);
  }

  Future<void> toggleCompleted(String id) async {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return;

    _items[index] = _items[index].copyWith(
      isCompleted: !_items[index].isCompleted,
    );
    notifyListeners();
    await _repository.saveAll(_items);
  }

  Future<void> deleteItem(String id) async {
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
    await _repository.saveAll(_items);
  }
}
