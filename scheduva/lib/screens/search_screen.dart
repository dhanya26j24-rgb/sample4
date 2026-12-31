import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/government_scheme.dart';
import '../routing/app_routes.dart';
import '../services/scheme_service.dart';

class _ServiceShortcut {
  const _ServiceShortcut({
    required this.title,
    required this.subtitle,
    required this.route,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final String route;
  final IconData icon;
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _queryController = TextEditingController();
  final _schemeService = const SchemeService();
  String _query = '';

  static const List<_ServiceShortcut> _services = [
    _ServiceShortcut(
      title: 'Government Schemes',
      subtitle: 'Browse and filter all schemes',
      route: AppRoutes.schemes,
      icon: Icons.account_balance_outlined,
    ),
    _ServiceShortcut(
      title: 'Scheme Calendar',
      subtitle: 'Opening, closing & renewal dates',
      route: AppRoutes.calendar,
      icon: Icons.calendar_month_outlined,
    ),
    _ServiceShortcut(
      title: 'My Events',
      subtitle: 'Manage personal calendar events',
      route: AppRoutes.myEvents,
      icon: Icons.event_note_outlined,
    ),
    _ServiceShortcut(
      title: 'My Tasks',
      subtitle: 'Track tasks and completion',
      route: AppRoutes.myTasks,
      icon: Icons.task_alt_outlined,
    ),
    _ServiceShortcut(
      title: 'Favourites & Documents',
      subtitle: 'Saved schemes & document checklist',
      route: AppRoutes.favouritesDocuments,
      icon: Icons.favorite_outline,
    ),
    _ServiceShortcut(
      title: 'Notifications',
      subtitle: 'Deadlines & task reminders',
      route: AppRoutes.notifications,
      icon: Icons.notifications_outlined,
    ),
    _ServiceShortcut(
      title: 'Government References',
      subtitle: 'Official portals & department links',
      route: AppRoutes.references,
      icon: Icons.public_rounded,
    ),
    _ServiceShortcut(
      title: 'Analytics Dashboard',
      subtitle: 'Saved schemes, tasks & progress charts',
      route: AppRoutes.analytics,
      icon: Icons.analytics_outlined,
    ),
  ];

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final q = _query.trim().toLowerCase();

    final List<GovernmentScheme> matchedSchemes = q.isEmpty
        ? _schemeService.getAll()
        : _schemeService.getAll().where((s) {
            return s.name.toLowerCase().contains(q) ||
                s.category.toLowerCase().contains(q) ||
                s.department.toLowerCase().contains(q) ||
                s.description.toLowerCase().contains(q);
          }).toList();

    final List<_ServiceShortcut> matchedServices = q.isEmpty
        ? _services
        : _services.where((svc) {
            return svc.title.toLowerCase().contains(q) ||
                svc.subtitle.toLowerCase().contains(q);
          }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _queryController,
              autofocus: true,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Search schemes, categories, or services...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _queryController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: matchedSchemes.isEmpty && matchedServices.isEmpty
                ? const Center(
                    child: Text('No matching schemes or services found.'),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    children: [
                      if (matchedServices.isNotEmpty) ...[
                        Text(
                          'Services',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppColors.navyBlue,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...matchedServices.map(
                          (svc) => Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.skyBlue,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  svc.icon,
                                  color: AppColors.navyBlue,
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                svc.title,
                                style: theme.textTheme.titleSmall,
                              ),
                              subtitle: Text(
                                svc.subtitle,
                                style: theme.textTheme.bodySmall,
                              ),
                              trailing: const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.mutedText,
                              ),
                              onTap: () {
                                Navigator.of(context).pushNamed(svc.route);
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (matchedSchemes.isNotEmpty) ...[
                        Text(
                          'Government Schemes (${matchedSchemes.length})',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppColors.navyBlue,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...matchedSchemes.map(
                          (scheme) => Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.lightBlue
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.description_outlined,
                                  color: AppColors.lightBlue,
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                scheme.name,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: AppColors.navyBlue,
                                ),
                              ),
                              subtitle: Text(
                                '${scheme.category} • Deadline: ${scheme.deadline}',
                                style: theme.textTheme.bodySmall,
                              ),
                              trailing: const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.mutedText,
                              ),
                              onTap: () {
                                Navigator.of(context).pushNamed(
                                  AppRoutes.schemeDetails,
                                  arguments: scheme,
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
