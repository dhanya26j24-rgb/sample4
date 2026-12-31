import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../models/user_account.dart';
import '../providers/notification_provider.dart';
import '../providers/task_provider.dart';
import '../repositories/auth_repository.dart';
import '../services/scheme_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _authRepository = AuthRepository();
  List<UserAccount> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    try {
      final users = await _authRepository.fetchUsers();
      if (!mounted) return;
      setState(() => _users = users);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteUser(UserAccount user) async {
    await _authRepository.deleteUser(user.id);
    if (!mounted) return;
    await _loadUsers();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Removed user @${user.username}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final schemes = const SchemeService().getAll();
    final taskCount = context.watch<TaskProvider>().tasks.length;
    final unreadNotifications =
        context.watch<NotificationProvider>().unreadCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadUsers,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // KPI Summary
          Row(
            children: [
              _AdminMetric(
                label: 'Users',
                value: '${_users.length}',
                icon: Icons.people_outline,
                color: AppColors.navyBlue,
              ),
              const SizedBox(width: 10),
              _AdminMetric(
                label: 'Schemes',
                value: '${schemes.length}',
                icon: Icons.account_balance_outlined,
                color: AppColors.lightBlue,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _AdminMetric(
                label: 'Tasks',
                value: '$taskCount',
                icon: Icons.task_alt_outlined,
                color: AppColors.success,
              ),
              const SizedBox(width: 10),
              _AdminMetric(
                label: 'Unread Alerts',
                value: '$unreadNotifications',
                icon: Icons.notifications_active_outlined,
                color: AppColors.warning,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Registered Users Section
          Text(
            'Registered Users (${_users.length})',
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.navyBlue,
            ),
          ),
          const SizedBox(height: 10),
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_users.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('No registered users found in the database.'),
              ),
            )
          else
            ..._users.map(
              (user) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.skyBlue,
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.navyBlue,
                      ),
                    ),
                  ),
                  title: Text(user.name, style: theme.textTheme.titleSmall),
                  subtitle: Text(
                    '@${user.username} • ${user.email}',
                    style: theme.textTheme.bodySmall,
                  ),
                  trailing: IconButton(
                    tooltip: 'Delete User',
                    icon: const Icon(
                      Icons.delete_outline,
                      color: AppColors.error,
                    ),
                    onPressed: () => _deleteUser(user),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),

          // Scheme Categories Breakdown
          Text(
            'Schemes by Category',
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.navyBlue,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: SchemeService.categories.map((category) {
                final count = schemes.where((s) => s.category == category).length;
                return ListTile(
                  dense: true,
                  title: Text(category, style: theme.textTheme.bodyMedium),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.skyBlue,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$count',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.navyBlue,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminMetric extends StatelessWidget {
  const _AdminMetric({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navyBlue,
                    ),
                  ),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.mutedText,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
