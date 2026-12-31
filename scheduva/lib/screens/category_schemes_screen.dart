import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class CategorySchemesScreen extends StatelessWidget {
  const CategorySchemesScreen({
    super.key,
    required this.categoryName,
  });

  final String categoryName;

  static const Map<String, List<Map<String, String>>> _schemesByCategory = {
    'Education': [
      {
        'title': 'National Scholarship Portal',
        'department': 'Ministry of Education',
        'summary': 'Merit and means-based scholarships for school and college students.',
      },
      {
        'title': 'Skill & Digital Learning Grant',
        'department': 'Higher Education Board',
        'summary': 'Financial aid for certified online courses and vocational training.',
      },
    ],
    'Agriculture': [
      {
        'title': 'Farmer Income Support Scheme',
        'department': 'Ministry of Agriculture',
        'summary': 'Direct seasonal benefit transfers for registered small-scale farmers.',
      },
      {
        'title': 'Crop Insurance Shield',
        'department': 'Department of Agri Welfare',
        'summary': 'Subsidized protection against natural calamities and yield loss.',
      },
    ],
    'Healthcare': [
      {
        'title': 'Citizen Health Shield',
        'department': 'Department of Health',
        'summary': 'Cashless preventive and secondary care coverage for eligible families.',
      },
      {
        'title': 'Maternal & Child Wellness',
        'department': 'Public Health Mission',
        'summary': 'Free immunization, checkups, and nutrition support.',
      },
    ],
    'Employment': [
      {
        'title': 'Youth Skill Apprenticeship',
        'department': 'Ministry of Labour',
        'summary': 'Paid on-the-job training with partner public and private enterprises.',
      },
      {
        'title': 'Self-Employment Micro Grant',
        'department': 'Employment Exchange',
        'summary': 'Startup assistance for aspiring entrepreneurs and artisans.',
      },
    ],
    'Women Welfare': [
      {
        'title': 'Women Entrepreneurship Fund',
        'department': 'Ministry of Women & Child',
        'summary': 'Low-interest business loans and mentorship for women-led ventures.',
      },
      {
        'title': 'Safe Workplace & Legal Aid',
        'department': 'Citizen Welfare Bureau',
        'summary': 'Free counseling, legal support, and helpline assistance.',
      },
    ],
    'Senior Citizens': [
      {
        'title': 'Senior Pension Plan',
        'department': 'Social Security Department',
        'summary': 'Monthly pension support for eligible citizens aged 60 and above.',
      },
      {
        'title': 'Elder Care Health Rebate',
        'department': 'Department of Health',
        'summary': 'Discounted diagnostics, medicines, and priority clinic scheduling.',
      },
    ],
    'Housing': [
      {
        'title': 'Urban Housing Grant',
        'department': 'Ministry of Housing',
        'summary': 'Subsidized home loan interest support for first-time homebuyers.',
      },
      {
        'title': 'Affordable Rental Housing',
        'department': 'Urban Development Authority',
        'summary': 'Safe, subsidized rental units for migrant workers and students.',
      },
    ],
    'Financial Assistance': [
      {
        'title': 'Emergency Relief Aid',
        'department': 'Ministry of Finance',
        'summary': 'Direct financial assistance during unforeseen medical or natural crises.',
      },
      {
        'title': 'Small Business Credit Guarantee',
        'department': 'National Credit Board',
        'summary': 'Collateral-free loans for eligible micro and small enterprises.',
      },
    ],
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final schemes = _schemesByCategory[categoryName] ?? const [];

    return Scaffold(
      appBar: AppBar(title: Text(categoryName)),
      body: schemes.isEmpty
          ? const Center(
              child: Text('No schemes available in this category yet.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: schemes.length,
              itemBuilder: (context, index) {
                final scheme = schemes[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            scheme['title'] ?? '',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: AppColors.navyBlue,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            scheme['department'] ?? '',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.lightBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            scheme['summary'] ?? '',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
