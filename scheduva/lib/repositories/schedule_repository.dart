import 'dart:convert';

import '../core/constants/app_constants.dart';
import '../models/schedule_item.dart';
import '../storage/local_storage.dart';

/// Repository responsible for persisting and retrieving [ScheduleItem] records.
class ScheduleRepository {
  const ScheduleRepository({LocalStorage? storage})
      : _storage = storage ?? const LocalStorage();

  final LocalStorage _storage;

  Future<List<ScheduleItem>> fetchAll() async {
    final raw = await _storage.readString(AppConstants.scheduleStorageKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => ScheduleItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveAll(List<ScheduleItem> items) async {
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await _storage.writeString(AppConstants.scheduleStorageKey, encoded);
  }

  Future<void> clear() async {
    await _storage.remove(AppConstants.scheduleStorageKey);
  }
}
