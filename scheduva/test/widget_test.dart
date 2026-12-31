import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:scheduva/core/theme/app_theme.dart';
import 'package:scheduva/models/schedule_item.dart';
import 'package:scheduva/models/task_item.dart';
import 'package:scheduva/providers/favourites_documents_provider.dart';
import 'package:scheduva/providers/notification_provider.dart';
import 'package:scheduva/providers/schedule_provider.dart';
import 'package:scheduva/providers/session_provider.dart';
import 'package:scheduva/providers/task_provider.dart';
import 'package:scheduva/screens/home_screen.dart';
import 'package:scheduva/screens/login_screen.dart';
import 'package:scheduva/screens/register_screen.dart';
import 'package:scheduva/services/scheme_service.dart';

Widget _wrapWithProviders(Widget child) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => SessionProvider()),
      ChangeNotifierProvider(create: (_) => ScheduleProvider()),
      ChangeNotifierProvider(create: (_) => TaskProvider()),
      ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ChangeNotifierProvider(create: (_) => FavouritesDocumentsProvider()),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: child,
    ),
  );
}

void main() {
  group('Models & Services', () {
    test('ScheduleItem serializes and deserializes with category', () {
      final now = DateTime(2027, 1, 15, 10, 30);
      final item = ScheduleItem(
        id: '1',
        title: 'Scholarship Submission',
        description: 'Submit final form',
        startTime: now,
        category: 'Education',
      );
      final restored = ScheduleItem.fromJson(item.toJson());
      expect(restored.id, '1');
      expect(restored.title, 'Scholarship Submission');
      expect(restored.category, 'Education');
      expect(restored.startTime, now);
    });

    test('TaskItem serializes priority and status correctly', () {
      final due = DateTime(2027, 2, 10);
      final task = TaskItem(
        id: 't1',
        name: 'Upload ID proof',
        dueDate: due,
        priority: TaskPriority.high,
        status: TaskStatus.inProgress,
      );
      final restored = TaskItem.fromJson(task.toJson());
      expect(restored.priority, TaskPriority.high);
      expect(restored.status, TaskStatus.inProgress);
    });

    test('SchemeService filters by category', () {
      const service = SchemeService();
      final education = service.getByCategory('Education');
      expect(education, isNotEmpty);
      expect(education.every((s) => s.category == 'Education'), isTrue);
      expect(service.getByCategory('All').length, service.getAll().length);
    });

    test('NotificationProvider marks read and deletes items', () {
      final provider = NotificationProvider();
      final initialCount = provider.notifications.length;
      final firstId = provider.notifications.first.id;

      provider.markAsRead(firstId);
      expect(provider.notifications.first.isRead, isTrue);

      provider.deleteNotification(firstId);
      expect(provider.notifications.length, initialCount - 1);
    });
  });

  group('UI Smoke Tests', () {
    testWidgets('HomeScreen displays dashboard sections', (tester) async {
      await tester.pumpWidget(_wrapWithProviders(const HomeScreen()));
      await tester.pump();

      expect(find.text('Scheduva'), findsOneWidget);
      expect(find.text('Quick Actions'), findsOneWidget);
      expect(find.text('Scheme Categories'), findsOneWidget);
      expect(find.text('Featured Schemes'), findsOneWidget);
      expect(find.text('Upcoming Deadlines'), findsOneWidget);
    });

    testWidgets('LoginScreen displays fields and actions', (tester) async {
      await tester.pumpWidget(_wrapWithProviders(const LoginScreen()));
      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.text('Username'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Remember Me'), findsOneWidget);
      expect(find.text('Forgot Password?'), findsOneWidget);
    });

    testWidgets('RegisterScreen displays all registration fields', (tester) async {
      await tester.pumpWidget(_wrapWithProviders(const RegisterScreen()));
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Username'), findsOneWidget);
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('Phone Number'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Confirm Password'), findsOneWidget);
    });
  });
}
