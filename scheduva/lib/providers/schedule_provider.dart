import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/schedule_item.dart';
import '../services/storage_service.dart';

class ScheduleProvider extends ChangeNotifier {
  ScheduleProvider({StorageService? storageService})
      : _storageService = storageService ?? StorageService();

  final StorageService _storageService;
  final Uuid _uuid = const Uuid();

  List<ScheduleItem> _items = [];
  bool _isLoading = false;

  List<ScheduleItem> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;

  int get completedCount => _items.where((item) => item.isCompleted).length;
  int get pendingCount => _items.where((item) => !item.isCompleted).length;

  Future<void> loadSchedule() async {
    _isLoading = true;
    notifyListeners();

    final saved = await _storageService.loadItems();
    if (saved.isNotEmpty) {
      _items = saved;
    } else {
      final now = DateTime.now();
      _items = [
        ScheduleItem(
          id: _uuid.v4(),
          title: 'Morning Standup',
          description: 'Quick sync with the team on daily goals',
          startTime: DateTime(now.year, now.month, now.day, 9, 30),
        ),
        ScheduleItem(
          id: _uuid.v4(),
          title: 'Project Planning',
          description: 'Review upcoming milestones for Scheduva',
          startTime: DateTime(now.year, now.month, now.day, 14, 0),
        ),
      ];
    }

    _sortItems();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addItem({
    required String title,
    String description = '',
    required DateTime startTime,
  }) async {
    final newItem = ScheduleItem(
      id: _uuid.v4(),
      title: title.trim(),
      description: description.trim(),
      startTime: startTime,
    );
    _items.add(newItem);
    _sortItems();
    notifyListeners();
    await _storageService.saveItems(_items);
  }

  Future<void> toggleCompleted(String id) async {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return;

    _items[index] = _items[index].copyWith(
      isCompleted: !_items[index].isCompleted,
    );
    notifyListeners();
    await _storageService.saveItems(_items);
  }

  Future<void> deleteItem(String id) async {
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
    await _storageService.saveItems(_items);
  }

  void _sortItems() {
    _items.sort((a, b) => a.startTime.compareTo(b.startTime));
  }
}
