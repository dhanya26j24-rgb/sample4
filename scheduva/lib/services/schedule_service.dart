import 'package:uuid/uuid.dart';

import '../models/schedule_item.dart';

/// Domain service for creating, sorting, and seeding schedule items.
class ScheduleService {
  ScheduleService({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final Uuid _uuid;

  ScheduleItem createItem({
    required String title,
    String description = '',
    required DateTime startTime,
    String category = 'General',
  }) {
    return ScheduleItem(
      id: _uuid.v4(),
      title: title.trim(),
      description: description.trim(),
      startTime: startTime,
      category: category,
    );
  }

  List<ScheduleItem> sortByStartTime(List<ScheduleItem> items) {
    final sorted = List<ScheduleItem>.from(items);
    sorted.sort((a, b) => a.startTime.compareTo(b.startTime));
    return sorted;
  }

  List<ScheduleItem> defaultItems() {
    final now = DateTime.now();
    return [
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
}
