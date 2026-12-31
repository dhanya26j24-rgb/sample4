import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../models/government_scheme.dart';
import '../providers/schedule_provider.dart';
import '../routing/app_routes.dart';

class SchemeDetailsScreen extends StatelessWidget {
  const SchemeDetailsScreen({
    super.key,
    required this.scheme,
  });

  final GovernmentScheme scheme;

  static const List<String> _defaultDocuments = [
    'Government-issued photo ID (Aadhaar / Passport / Voter ID)',
    'Address proof (Utility bill / Ration card / Lease agreement)',
    'Income or eligibility certificate (if applicable)',
    'Recent passport-size photograph',
    'Active bank account details / passbook copy',
  ];

  static const List<String> _defaultSteps = [
    'Review the eligibility criteria and gather all required documents.',
    'Visit the official portal using the link below and create or sign in to your account.',
    'Complete the online application form with accurate personal details.',
    'Upload scanned copies of the required supporting documents.',
    'Submit the application and save the acknowledgement/reference number for tracking.',
  ];

  Future<void> _copyOfficialLink(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: scheme.officialUrl));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Official link copied: ${scheme.officialUrl}'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Scheme Details')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          // Overview header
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
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    scheme.category,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  scheme.name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  scheme.department,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.skyBlue,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          _SectionCard(
            title: 'Overview',
            icon: Icons.info_outline_rounded,
            child: Text(scheme.description, style: theme.textTheme.bodyLarge),
          ),
          _SectionCard(
            title: 'Eligibility',
            icon: Icons.verified_user_outlined,
            child: Text(scheme.eligibility, style: theme.textTheme.bodyLarge),
          ),
          _SectionCard(
            title: 'Benefits',
            icon: Icons.card_giftcard_outlined,
            child: Text(scheme.benefits, style: theme.textTheme.bodyLarge),
          ),
          _SectionCard(
            title: 'Required Documents',
            icon: Icons.description_outlined,
            child: Column(
              children: _defaultDocuments
                  .map(
                    (doc) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle_outline,
                            size: 18,
                            color: AppColors.success,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(doc, style: theme.textTheme.bodyMedium),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          _SectionCard(
            title: 'Application Procedure',
            icon: Icons.format_list_numbered_rounded,
            child: Column(
              children: List.generate(
                _defaultSteps.length,
                (index) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: AppColors.skyBlue,
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navyBlue,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _defaultSteps[index],
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          _SectionCard(
            title: 'Important Dates',
            icon: Icons.event_outlined,
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: AppColors.navyBlue,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Application Deadline: ${scheme.deadline}',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.navyBlue,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () {
              Navigator.of(context).pushNamed(
                AppRoutes.applicationGuide,
                arguments: scheme,
              );
            },
            icon: const Icon(Icons.checklist_rounded),
            label: const Text('Start Application Guide'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () {
              DateTime reminderDate;
              try {
                reminderDate = DateFormat('d MMM yyyy').parseStrict(scheme.deadline);
              } catch (_) {
                reminderDate = DateTime.now().add(const Duration(days: 7));
              }
              context.read<ScheduleProvider>().addItem(
                    title: '${scheme.name} Deadline',
                    description: 'Application deadline reminder for ${scheme.department}.',
                    startTime: DateTime(
                      reminderDate.year,
                      reminderDate.month,
                      reminderDate.day,
                      9,
                      0,
                    ),
                    category: scheme.category,
                  );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Reminder added for ${scheme.name}.'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            icon: const Icon(Icons.alarm_add_rounded),
            label: const Text('Set Deadline Reminder'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => _copyOfficialLink(context),
            icon: const Icon(Icons.open_in_new_rounded),
            label: const Text('Copy Official Website Link'),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: AppColors.navyBlue),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.navyBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}
