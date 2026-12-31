import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/government_scheme.dart';
import '../routing/app_routes.dart';
import '../services/scheme_service.dart';
import '../widgets/scheme_card.dart';

class EligibilityCheckerScreen extends StatefulWidget {
  const EligibilityCheckerScreen({super.key});

  @override
  State<EligibilityCheckerScreen> createState() =>
      _EligibilityCheckerScreenState();
}

class _EligibilityCheckerScreenState extends State<EligibilityCheckerScreen> {
  final _ageController = TextEditingController();
  final _incomeController = TextEditingController();
  String _occupation = 'Student';
  bool _isWoman = false;
  bool _noPermanentHouse = false;

  List<GovernmentScheme>? _results;

  static const List<String> _occupations = [
    'Student',
    'Farmer',
    'Job Seeker / Employee',
    'Business Owner',
    'Senior Citizen',
    'Other',
  ];

  @override
  void dispose() {
    _ageController.dispose();
    _incomeController.dispose();
    super.dispose();
  }

  void _checkEligibility() {
    final age = int.tryParse(_ageController.text.trim()) ?? 0;
    final income = double.tryParse(_incomeController.text.trim()) ?? 0;
    final all = const SchemeService().getAll();
    final matched = <GovernmentScheme>[];

    for (final scheme in all) {
      switch (scheme.category) {
        case 'Education':
          if (_occupation == 'Student' || (age >= 16 && age <= 30)) {
            matched.add(scheme);
          }
          break;
        case 'Agriculture':
          if (_occupation == 'Farmer') {
            matched.add(scheme);
          }
          break;
        case 'Healthcare':
          if (income <= 500000) {
            matched.add(scheme);
          }
          break;
        case 'Employment':
          if (age >= 18 && age <= 35 && _occupation == 'Job Seeker / Employee') {
            matched.add(scheme);
          }
          break;
        case 'Women Welfare':
          if (_isWoman) {
            matched.add(scheme);
          }
          break;
        case 'Senior Citizens':
          if (age >= 60 || _occupation == 'Senior Citizen') {
            matched.add(scheme);
          }
          break;
        case 'Housing':
          if (_noPermanentHouse) {
            matched.add(scheme);
          }
          break;
        case 'Financial Assistance':
          if (_occupation == 'Business Owner' || income <= 300000) {
            matched.add(scheme);
          }
          break;
      }
    }

    setState(() => _results = matched);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Eligibility Checker')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Tell us about yourself',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.navyBlue,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _ageController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Age',
                      prefixIcon: Icon(Icons.cake_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _incomeController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Annual Household Income',
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _occupation,
                    decoration: const InputDecoration(
                      labelText: 'Occupation',
                      prefixIcon: Icon(Icons.work_outline),
                    ),
                    items: _occupations
                        .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _occupation = value);
                    },
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Woman applicant'),
                    value: _isWoman,
                    onChanged: (v) => setState(() => _isWoman = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Do not own a permanent house'),
                    value: _noPermanentHouse,
                    onChanged: (v) => setState(() => _noPermanentHouse = v),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _checkEligibility,
                    icon: const Icon(Icons.verified_outlined),
                    label: const Text('Check Eligible Schemes'),
                  ),
                ],
              ),
            ),
          ),
          if (_results != null) ...[
            const SizedBox(height: 20),
            Text(
              'Recommended Schemes (${_results!.length})',
              style: theme.textTheme.titleMedium?.copyWith(
                color: AppColors.navyBlue,
              ),
            ),
            const SizedBox(height: 10),
            if (_results!.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text(
                        'No exact matches found for the entered criteria.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pushNamed(AppRoutes.schemes);
                        },
                        child: const Text('Browse All Schemes'),
                      ),
                    ],
                  ),
                ),
              )
            else
              ..._results!.map((scheme) => SchemeCard(scheme: scheme)),
          ],
        ],
      ),
    );
  }
}
