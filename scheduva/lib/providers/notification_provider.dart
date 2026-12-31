import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../models/app_notification.dart';
import '../models/government_scheme.dart';

class NotificationProvider extends ChangeNotifier {
  final List<AppNotification> _notifications = [
    AppNotification(
      id: 'n1',
      title: 'Scheme Deadline Approaching',
      message: 'National Scholarship Portal renewal is due on 15 Jan 2027.',
      type: NotificationType.deadline,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    AppNotification(
      id: 'n2',
      title: 'Upcoming Calendar Event',
      message: 'Document Verification Milestone is scheduled this month.',
      type: NotificationType.event,
      createdAt: DateTime.now().subtract(const Duration(hours: 6)),
    ),
    AppNotification(
      id: 'n3',
      title: 'Pending Task Reminder',
      message: 'Prepare income certificate copy before the due date.',
      type: NotificationType.task,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  void markAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index == -1 || _notifications[index].isRead) return;
    _notifications[index] = _notifications[index].copyWith(isRead: true);
    notifyListeners();
  }

  void markAllAsRead() {
    for (var i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    notifyListeners();
  }

  void deleteNotification(String id) {
    _notifications.removeWhere((n) => n.id == id);
    notifyListeners();
  }

  /// Generates expiry notifications for schemes whose deadline is within [withinDays].
  void generateExpiryNotifications(
    List<GovernmentScheme> schemes, {
    int withinDays = 45,
  }) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final format = DateFormat('d MMM yyyy');
    var added = false;

    for (final scheme in schemes) {
      final notifId = 'expiry_${scheme.id}';
      if (_notifications.any((n) => n.id == notifId)) continue;

      DateTime? deadlineDate;
      try {
        deadlineDate = format.parseStrict(scheme.deadline);
      } catch (_) {
        continue; // Skip non-date deadlines like "Open Year-Round"
      }

      final daysLeft = deadlineDate.difference(today).inDays;
      if (daysLeft >= 0 && daysLeft <= withinDays) {
        final message = daysLeft == 0
            ? '${scheme.name} closes today!'
            : '${scheme.name} closes in $daysLeft days (${scheme.deadline}).';
        _notifications.insert(
          0,
          AppNotification(
            id: notifId,
            title: 'Scheme Expiring Soon',
            message: message,
            type: NotificationType.deadline,
            createdAt: DateTime.now(),
          ),
        );
        added = true;
      }
    }

    if (added) {
      notifyListeners();
    }
  }
}
