import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_colors.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final _messageController = TextEditingController();

  static const List<Map<String, String>> _faqs = [
    {
      'q': 'How do I check which schemes I am eligible for?',
      'a': 'Open the Eligibility Checker, enter your age, annual household income, and occupation, and tap Check Eligible Schemes.',
    },
    {
      'q': 'How do I save a government scheme for later?',
      'a': 'Tap the heart icon on any scheme card. All saved schemes appear in the Favourites tab inside Favourites & Documents.',
    },
    {
      'q': 'How do deadline reminders work?',
      'a': 'On any Scheme Details page, tap Set Deadline Reminder to add the closing date to your personal calendar events.',
    },
    {
      'q': 'Where is my account information stored?',
      'a': 'Your account is stored securely in the local SQLite database with a per-user random salt and SHA-256 password hash.',
    },
    {
      'q': 'How can I update my name, email, or phone number?',
      'a': 'Tap the profile icon in the top-right corner of the Home Dashboard to edit and save your personal information.',
    },
  ];

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _copyText(String label, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copied: $value')),
    );
  }

  void _submitFeedback() {
    final text = _messageController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your question or feedback.')),
      );
      return;
    }
    _messageController.clear();
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Thank you! Your message has been received.'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Contact Support
          Text(
            'Contact Support',
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.navyBlue,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.phone_outlined,
                    color: AppColors.navyBlue,
                  ),
                  title: const Text('Citizen Helpline'),
                  subtitle: const Text('1800-11-0001 (Toll-Free)'),
                  trailing: const Icon(Icons.copy_rounded, size: 18),
                  onTap: () => _copyText('Helpline', '1800-11-0001'),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(
                    Icons.email_outlined,
                    color: AppColors.navyBlue,
                  ),
                  title: const Text('Support Email'),
                  subtitle: const Text('support@scheduva.gov.in'),
                  trailing: const Icon(Icons.copy_rounded, size: 18),
                  onTap: () =>
                      _copyText('Email', 'support@scheduva.gov.in'),
                ),
                const Divider(),
                const ListTile(
                  leading: Icon(
                    Icons.access_time_outlined,
                    color: AppColors.navyBlue,
                  ),
                  title: Text('Support Hours'),
                  subtitle: Text('Mon – Sat, 9:00 AM – 6:00 PM'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // FAQs
          Text(
            'Frequently Asked Questions',
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.navyBlue,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: _faqs.map((faq) {
                return ExpansionTile(
                  title: Text(
                    faq['q'] ?? '',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: AppColors.navyBlue,
                    ),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  children: [
                    Text(
                      faq['a'] ?? '',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),

          // Feedback Form
          Text(
            'Send Feedback or Report an Issue',
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.navyBlue,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _messageController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Describe your question or issue',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _submitFeedback,
                    icon: const Icon(Icons.send_rounded, size: 18),
                    label: const Text('Submit'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
