import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../providers/notification_provider.dart';
import '../providers/schedule_provider.dart';
import '../providers/session_provider.dart';
import '../routing/app_routes.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const List<_SchemeCategory> _categories = [
    _SchemeCategory('Education', Icons.school_outlined, Color(0xFF1E5AA8)),
    _SchemeCategory('Agriculture', Icons.agriculture_outlined, Color(0xFF2E7D32)),
    _SchemeCategory('Healthcare', Icons.local_hospital_outlined, Color(0xFF1B7F4D)),
    _SchemeCategory('Employment', Icons.work_outline, Color(0xFF5C4B99)),
    _SchemeCategory('Women Welfare', Icons.volunteer_activism_outlined, Color(0xFFB53D77)),
    _SchemeCategory('Senior Citizens', Icons.elderly_outlined, Color(0xFF0A6C82)),
    _SchemeCategory('Housing', Icons.home_work_outlined, Color(0xFF8C4A1E)),
    _SchemeCategory('Financial Assistance', Icons.account_balance_wallet_outlined, Color(0xFF0A2E5C)),
  ];

  static const List<_FeaturedScheme> _featuredSchemes = [
    _FeaturedScheme(
      title: 'National Scholarship Portal',
      department: 'Ministry of Education',
      description: 'Financial assistance for meritorious students across higher education.',
      tag: 'Open',
    ),
    _FeaturedScheme(
      title: 'Citizen Health Shield',
      department: 'Department of Health',
      description: 'Cashless preventive and secondary care coverage for eligible families.',
      tag: 'Featured',
    ),
    _FeaturedScheme(
      title: 'Urban Housing Grant',
      department: 'Ministry of Housing',
      description: 'Subsidized home loan interest support for first-time homebuyers.',
      tag: 'Popular',
    ),
  ];

  static const List<_DeadlineItem> _deadlines = [
    _DeadlineItem(
      title: 'Scholarship Renewal',
      subtitle: 'Academic Year 2026–27',
      day: '15',
      month: 'JAN',
      urgent: true,
    ),
    _DeadlineItem(
      title: 'Property Tax Rebate',
      subtitle: 'Early-bird discount window',
      day: '31',
      month: 'JAN',
      urgent: false,
    ),
    _DeadlineItem(
      title: 'Health Card KYC Update',
      subtitle: 'Annual verification',
      day: '12',
      month: 'FEB',
      urgent: false,
    ),
  ];

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<SessionProvider>().logout();
    if (!context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.welcome,
      (route) => false,
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$feature selected.')),
    );
  }

  void _showAddEventSheet(BuildContext context) {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    TimeOfDay selectedTime = TimeOfDay.now();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 8,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Add Reminder / Slot',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleController,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Description (optional)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: ctx,
                        initialTime: selectedTime,
                      );
                      if (picked != null) {
                        setState(() => selectedTime = picked);
                      }
                    },
                    icon: const Icon(Icons.schedule),
                    label: Text('Time: ${selectedTime.format(ctx)}'),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () {
                      final title = titleController.text.trim();
                      if (title.isEmpty) return;

                      final now = DateTime.now();
                      final startTime = DateTime(
                        now.year,
                        now.month,
                        now.day,
                        selectedTime.hour,
                        selectedTime.minute,
                      );

                      context.read<ScheduleProvider>().addItem(
                            title: title,
                            description: descController.text,
                            startTime: startTime,
                          );
                      Navigator.of(ctx).pop();
                    },
                    child: const Text('Save'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.watch<SessionProvider>().currentUser;
    final displayName = user != null ? user.name : 'Citizen';
    final todayLabel = DateFormat('EEEE, MMMM d').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search_rounded),
            onPressed: () {
              Navigator.of(context).pushNamed(AppRoutes.search);
            },
          ),
          IconButton(
            tooltip: 'Analytics',
            icon: const Icon(Icons.analytics_outlined),
            onPressed: () {
              Navigator.of(context).pushNamed(AppRoutes.analytics);
            },
          ),
          IconButton(
            tooltip: 'Notifications',
            icon: Consumer<NotificationProvider>(
              builder: (context, notif, _) {
                final unread = notif.unreadCount;
                return Badge(
                  isLabelVisible: unread > 0,
                  label: Text('$unread'),
                  child: const Icon(Icons.notifications_outlined),
                );
              },
            ),
            onPressed: () {
              Navigator.of(context).pushNamed(AppRoutes.notifications);
            },
          ),
          IconButton(
            tooltip: 'My Profile',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () {
              Navigator.of(context).pushNamed(AppRoutes.profile);
            },
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => _confirmLogout(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: [
          // Personalized welcome banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.navyBlue, AppColors.lightBlue],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  todayLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.skyBlue,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Welcome, $displayName',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Track government schemes, book appointments, and stay ahead of deadlines.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.skyBlue,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Quick Actions
          Text('Quick Actions', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          Row(
            children: [
              _QuickActionButton(
                icon: Icons.event_available_outlined,
                label: 'Book Slot',
                onTap: () => _showAddEventSheet(context),
              ),
              const SizedBox(width: 10),
              _QuickActionButton(
                icon: Icons.assignment_outlined,
                label: 'Apply',
                onTap: () => _showComingSoon(context, 'Apply for Scheme'),
              ),
              const SizedBox(width: 10),
              _QuickActionButton(
                icon: Icons.track_changes_outlined,
                label: 'Track',
                onTap: () => _showComingSoon(context, 'Track Application'),
              ),
              const SizedBox(width: 10),
              _QuickActionButton(
                icon: Icons.folder_outlined,
                label: 'Documents',
                onTap: () {
                  Navigator.of(context).pushNamed(
                    AppRoutes.favouritesDocuments,
                    arguments: 1,
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Government Scheme Categories
          Text('Scheme Categories', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.35,
            ),
            itemBuilder: (context, index) {
              final cat = _categories[index];
              return Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    Navigator.of(context).pushNamed(
                      AppRoutes.categorySchemes,
                      arguments: cat.name,
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: cat.color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(cat.icon, color: cat.color, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            cat.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.slateText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),

          // Featured Schemes
          Text('Featured Schemes', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          ..._featuredSchemes.map(
            (scheme) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              scheme.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: AppColors.navyBlue,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.skyBlue,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              scheme.tag,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.navyBlue,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        scheme.department,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.lightBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        scheme.description,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Upcoming Deadlines
          Text('Upcoming Deadlines', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          ..._deadlines.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  leading: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: item.urgent
                          ? AppColors.error.withValues(alpha: 0.1)
                          : AppColors.skyBlue,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item.day,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: item.urgent
                                ? AppColors.error
                                : AppColors.navyBlue,
                          ),
                        ),
                        Text(
                          item.month,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: item.urgent
                                ? AppColors.error
                                : AppColors.lightBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  title: Text(item.title, style: theme.textTheme.titleSmall),
                  subtitle: Text(item.subtitle, style: theme.textTheme.bodySmall),
                  trailing: item.urgent
                      ? const Icon(
                          Icons.priority_high_rounded,
                          color: AppColors.error,
                        )
                      : const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.mutedText,
                        ),
                  onTap: () => _showComingSoon(context, item.title),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEventSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            child: Column(
              children: [
                Icon(icon, color: AppColors.navyBlue, size: 22),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slateText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SchemeCategory {
  const _SchemeCategory(this.name, this.icon, this.color);

  final String name;
  final IconData icon;
  final Color color;
}

class _FeaturedScheme {
  const _FeaturedScheme({
    required this.title,
    required this.department,
    required this.description,
    required this.tag,
  });

  final String title;
  final String department;
  final String description;
  final String tag;
}

class _DeadlineItem {
  const _DeadlineItem({
    required this.title,
    required this.subtitle,
    required this.day,
    required this.month,
    required this.urgent,
  });

  final String title;
  final String subtitle;
  final String day;
  final String month;
  final bool urgent;
}
