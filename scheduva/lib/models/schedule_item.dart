class ScheduleItem {
  final String id;
  final String title;
  final String description;
  final DateTime startTime;
  final String category;
  final bool isCompleted;

  const ScheduleItem({
    required this.id,
    required this.title,
    this.description = '',
    required this.startTime,
    this.category = 'General',
    this.isCompleted = false,
  });

  ScheduleItem copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? startTime,
    String? category,
    bool? isCompleted,
  }) {
    return ScheduleItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      startTime: startTime ?? this.startTime,
      category: category ?? this.category,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'startTime': startTime.toIso8601String(),
      'category': category,
      'isCompleted': isCompleted,
    };
  }

  factory ScheduleItem.fromJson(Map<String, dynamic> json) {
    return ScheduleItem(
      id: json['id'] as String,
      title: json['title'] as String,
      description: (json['description'] as String?) ?? '',
      startTime: DateTime.parse(json['startTime'] as String),
      category: (json['category'] as String?) ?? 'General',
      isCompleted: (json['isCompleted'] as bool?) ?? false,
    );
  }
}
