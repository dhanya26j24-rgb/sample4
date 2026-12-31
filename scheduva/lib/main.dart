import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'providers/favourites_documents_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/schedule_provider.dart';
import 'providers/session_provider.dart';
import 'providers/task_provider.dart';
import 'routing/app_router.dart';
import 'routing/app_routes.dart';
import 'services/scheme_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ScheduvaApp());
}

class ScheduvaApp extends StatelessWidget {
  const ScheduvaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SessionProvider()),
        ChangeNotifierProvider(create: (_) => ScheduleProvider()..loadSchedule()),
        ChangeNotifierProvider(create: (_) => TaskProvider()..loadTasks()),
        ChangeNotifierProvider(
          create: (_) => NotificationProvider()
            ..generateExpiryNotifications(const SchemeService().getAll()),
        ),
        ChangeNotifierProvider(
          create: (_) => FavouritesDocumentsProvider()..loadAll(),
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        initialRoute: AppRoutes.splash,
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    );
  }
}
