import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/government_scheme.dart';

class ApplicationGuideScreen extends StatefulWidget {
  const ApplicationGuideScreen({
    super.key,
    required this.scheme,
  });

  final GovernmentScheme scheme;

  @override
  State<ApplicationGuideScreen> createState() => _ApplicationGuideScreenState();
}

class _ApplicationGuideScreenState extends State<ApplicationGuideScreen> {
  static const List<String> _documents = [
    'Government-issued photo ID (Aadhaar / Passport / Voter ID)',
    'Proof of address (Utility bill / Ration card / Lease agreement)',
    'Income or eligibility certificate',
    'Recent passport-size photograph',
    'Bank passbook or account details copy',
  ];

  static const List<_GuideStep> _steps = [
    _GuideStep(
      title: 'Verify Eligibility',
      instruction:
          'Confirm you meet the age, income, residency, and category criteria for this scheme.',
    ),
    _GuideStep(
      title: 'Prepare Scanned Documents',
      instruction:
          'Scan all required documents clearly in PDF or JPG format (under 2 MB each).',
    ),
    _GuideStep(
      title: 'Register on Official Portal',
      instruction:
          'Open the official scheme website and sign in or create a citizen account.',
    ),
    _GuideStep(
      title: 'Fill Application Form',
      instruction:
          'Enter personal, contact, and bank details accurately as shown on your ID proof.',
    ),
    _GuideStep(
      title: 'Upload Documents & Review',
      instruction:
          'Attach every required document and double-check all entered fields before submitting.',
    ),
    _GuideStep(
      title: 'Submit & Save Acknowledgement',
      instruction:
          'Submit your application and save the reference number to track future updates.',
    ),
  ];

  late final List<bool> _docChecked;
  late final List<bool> _stepChecked;

  @override
  void initState() {
    super.initState();
    _docChecked = List<bool>.filled(_documents.length, false);
    _stepChecked = List<bool>.filled(_steps.length, false);
  }

  int get _completedCount =>
      _docChecked.where((e) => e).length + _stepChecked.where((e) => e).length;

  int get _totalCount => _documents.length + _steps.length;

  double get _progress =>
      _totalCount == 0 ? 0 : _completedCount / _totalCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = widget.scheme;
    final allDone = _completedCount == _totalCount;

    return Scaffold(
      appBar: AppBar(title: const Text('Application Guide')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          // Progress Header
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.navyBlue, AppColors.lightBlue],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  scheme.name,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$_completedCount of $_totalCount checklist items completed',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.skyBlue,
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: _progress,
                    minHeight: 8,
                    backgroundColor: AppColors.white.withValues(alpha: 0.25),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (allDone) ...[
            Card(
              color: AppColors.success.withValues(alpha: 0.1),
              child: const Padding(
                padding: EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: AppColors.success),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'All set! You have completed every preparation step.',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.success,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Eligibility
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.verified_user_outlined,
                        color: AppColors.navyBlue,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Eligibility Summary',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.navyBlue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(scheme.eligibility, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Required Documents Checklist
          Text(
            'Required Documents Checklist',
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.navyBlue,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: List.generate(_documents.length, (index) {
                return CheckboxListTile(
                  value: _docChecked[index],
                  onChanged: (value) {
                    setState(() => _docChecked[index] = value ?? false);
                  },
                  title: Text(
                    _documents[index],
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.slateText,
                      decoration: _docChecked[index]
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
                );
              }),
            ),
          ),
          const SizedBox(height: 20),

          // Step-by-Step Instructions Checklist
          Text(
            'Step-by-Step Application Instructions',
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.navyBlue,
            ),
          ),
          const SizedBox(height: 8),
          ...List.generate(_steps.length, (index) {
            final step = _steps[index];
            final done = _stepChecked[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: CheckboxListTile(
                value: done,
                onChanged: (value) {
                  setState(() => _stepChecked[index] = value ?? false);
                },
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  'Step ${index + 1}: ${step.title}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: done ? AppColors.mutedText : AppColors.navyBlue,
                    decoration: done ? TextDecoration.lineThrough : null,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    step.instruction,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {
              setState(() {
                _docChecked.fillRange(0, _docChecked.length, false);
                _stepChecked.fillRange(0, _stepChecked.length, false);
              });
            },
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Reset Checklist'),
          ),
        ],
      ),
    );
  }
}

class _GuideStep {
  const _GuideStep({
    required this.title,
    required this.instruction,
  });

  final String title;
  final String instruction;
}
