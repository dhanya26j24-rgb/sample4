import 'package:flutter/material.dart';

import '../models/government_scheme.dart';
import '../screens/admin_dashboard_screen.dart';
import '../screens/analytics_screen.dart';
import '../screens/application_guide_screen.dart';
import '../screens/calendar_screen.dart';
import '../screens/category_schemes_screen.dart';
import '../screens/eligibility_checker_screen.dart';
import '../screens/favourites_documents_screen.dart';
import '../screens/government_references_screen.dart';
import '../screens/help_support_screen.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/my_events_screen.dart';
import '../screens/my_tasks_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/register_screen.dart';
import '../screens/scheme_details_screen.dart';
import '../screens/schemes_screen.dart';
import '../screens/search_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/welcome_screen.dart';
import 'app_routes.dart';

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute<void>(
          builder: (_) => const SplashScreen(),
          settings: settings,
        );
      case AppRoutes.welcome:
        return MaterialPageRoute<void>(
          builder: (_) => const WelcomeScreen(),
          settings: settings,
        );
      case AppRoutes.login:
        return MaterialPageRoute<void>(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );
      case AppRoutes.register:
        return MaterialPageRoute<void>(
          builder: (_) => const RegisterScreen(),
          settings: settings,
        );
      case AppRoutes.home:
        return MaterialPageRoute<void>(
          builder: (_) => const HomeScreen(),
          settings: settings,
        );
      case AppRoutes.schemes:
        final initialCategory = (settings.arguments as String?) ?? 'All';
        return MaterialPageRoute<void>(
          builder: (_) => SchemesScreen(initialCategory: initialCategory),
          settings: settings,
        );
      case AppRoutes.schemeDetails:
        final scheme = settings.arguments as GovernmentScheme;
        return MaterialPageRoute<void>(
          builder: (_) => SchemeDetailsScreen(scheme: scheme),
          settings: settings,
        );
      case AppRoutes.applicationGuide:
        final scheme = settings.arguments as GovernmentScheme;
        return MaterialPageRoute<void>(
          builder: (_) => ApplicationGuideScreen(scheme: scheme),
          settings: settings,
        );
      case AppRoutes.calendar:
        return MaterialPageRoute<void>(
          builder: (_) => const CalendarScreen(),
          settings: settings,
        );
      case AppRoutes.myEvents:
        return MaterialPageRoute<void>(
          builder: (_) => const MyEventsScreen(),
          settings: settings,
        );
      case AppRoutes.myTasks:
        return MaterialPageRoute<void>(
          builder: (_) => const MyTasksScreen(),
          settings: settings,
        );
      case AppRoutes.notifications:
        return MaterialPageRoute<void>(
          builder: (_) => const NotificationsScreen(),
          settings: settings,
        );
      case AppRoutes.favouritesDocuments:
        final initialTab = (settings.arguments as int?) ?? 0;
        return MaterialPageRoute<void>(
          builder: (_) => FavouritesDocumentsScreen(initialTab: initialTab),
          settings: settings,
        );
      case AppRoutes.references:
        return MaterialPageRoute<void>(
          builder: (_) => const GovernmentReferencesScreen(),
          settings: settings,
        );
      case AppRoutes.search:
        return MaterialPageRoute<void>(
          builder: (_) => const SearchScreen(),
          settings: settings,
        );
      case AppRoutes.analytics:
        return MaterialPageRoute<void>(
          builder: (_) => const AnalyticsScreen(),
          settings: settings,
        );
      case AppRoutes.profile:
        return MaterialPageRoute<void>(
          builder: (_) => const ProfileScreen(),
          settings: settings,
        );
      case AppRoutes.eligibilityChecker:
        return MaterialPageRoute<void>(
          builder: (_) => const EligibilityCheckerScreen(),
          settings: settings,
        );
      case AppRoutes.adminDashboard:
        return MaterialPageRoute<void>(
          builder: (_) => const AdminDashboardScreen(),
          settings: settings,
        );
      case AppRoutes.helpSupport:
        return MaterialPageRoute<void>(
          builder: (_) => const HelpSupportScreen(),
          settings: settings,
        );
      case AppRoutes.categorySchemes:
        final categoryName = (settings.arguments as String?) ?? 'Schemes';
        return MaterialPageRoute<void>(
          builder: (_) => CategorySchemesScreen(categoryName: categoryName),
          settings: settings,
        );
      default:
        return MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Not Found')),
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
          settings: settings,
        );
    }
  }
}
