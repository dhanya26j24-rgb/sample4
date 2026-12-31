import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_colors.dart';

class _ReferenceItem {
  const _ReferenceItem({
    required this.title,
    required this.description,
    required this.url,
    required this.icon,
  });

  final String title;
  final String description;
  final String url;
  final IconData icon;
}

class _ReferenceGroup {
  const _ReferenceGroup({
    required this.heading,
    required this.items,
  });

  final String heading;
  final List<_ReferenceItem> items;
}

class GovernmentReferencesScreen extends StatelessWidget {
  const GovernmentReferencesScreen({super.key});

  static const List<_ReferenceGroup> _groups = [
    _ReferenceGroup(
      heading: 'Official Government Portals',
      items: [
        _ReferenceItem(
          title: 'National Portal of India',
          description: 'Single-window access to government information and services.',
          url: 'https://www.india.gov.in',
          icon: Icons.public_rounded,
        ),
        _ReferenceItem(
          title: 'myScheme Portal',
          description: 'Discover government schemes tailored to your eligibility.',
          url: 'https://www.myscheme.gov.in',
          icon: Icons.search_rounded,
        ),
        _ReferenceItem(
          title: 'DigiLocker',
          description: 'Store and verify official government documents digitally.',
          url: 'https://www.digilocker.gov.in',
          icon: Icons.folder_shared_outlined,
        ),
      ],
    ),
    _ReferenceGroup(
      heading: 'Department Websites',
      items: [
        _ReferenceItem(
          title: 'Ministry of Education',
          description: 'Higher education policies, institutions, and student programs.',
          url: 'https://www.education.gov.in',
          icon: Icons.school_outlined,
        ),
        _ReferenceItem(
          title: 'Ministry of Health & Family Welfare',
          description: 'Public health advisories, schemes, and wellness missions.',
          url: 'https://www.mohfw.gov.in',
          icon: Icons.local_hospital_outlined,
        ),
        _ReferenceItem(
          title: 'Ministry of Agriculture',
          description: 'Farmer welfare initiatives, subsidies, and crop advisories.',
          url: 'https://agricoop.nic.in',
          icon: Icons.agriculture_outlined,
        ),
      ],
    ),
    _ReferenceGroup(
      heading: 'Direct Application Links',
      items: [
        _ReferenceItem(
          title: 'National Scholarship Portal',
          description: 'Apply and renew central/state student scholarships.',
          url: 'https://scholarships.gov.in',
          icon: Icons.assignment_outlined,
        ),
        _ReferenceItem(
          title: 'PM-KISAN Portal',
          description: 'Registration, status check, and e-KYC for farmers.',
          url: 'https://pmkisan.gov.in',
          icon: Icons.payments_outlined,
        ),
        _ReferenceItem(
          title: 'PMAY Urban Housing',
          description: 'Online housing subsidy applications and tracking.',
          url: 'https://pmaymis.gov.in',
          icon: Icons.home_work_outlined,
        ),
      ],
    ),
    _ReferenceGroup(
      heading: 'Public Service Resources',
      items: [
        _ReferenceItem(
          title: 'UMANG App Services',
          description: 'Unified mobile access to 1,000+ central and state services.',
          url: 'https://web.umang.gov.in',
          icon: Icons.apps_rounded,
        ),
        _ReferenceItem(
          title: 'CPGRAMS Grievance Portal',
          description: 'Lodge and track public service grievances online.',
          url: 'https://pgportal.gov.in',
          icon: Icons.support_agent_rounded,
        ),
      ],
    ),
  ];

  Future<void> _copyLink(BuildContext context, String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Link copied: $url')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Government References')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: _groups.map((group) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                group.heading,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.navyBlue,
                ),
              ),
              const SizedBox(height: 10),
              ...group.items.map(
                (item) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.skyBlue,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        item.icon,
                        color: AppColors.navyBlue,
                        size: 22,
                      ),
                    ),
                    title: Text(item.title, style: theme.textTheme.titleSmall),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(item.description, style: theme.textTheme.bodySmall),
                        const SizedBox(height: 4),
                        Text(
                          item.url,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.lightBlue,
                          ),
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      tooltip: 'Copy link',
                      icon: const Icon(
                        Icons.open_in_new_rounded,
                        color: AppColors.navyBlue,
                        size: 20,
                      ),
                      onPressed: () => _copyLink(context, item.url),
                    ),
                    onTap: () => _copyLink(context, item.url),
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],
          );
        }).toList(),
      ),
    );
  }
}
