import 'package:flutter/material.dart';

import '../services/scheme_service.dart';
import '../widgets/scheme_card.dart';

class CategorySchemesScreen extends StatelessWidget {
  const CategorySchemesScreen({
    super.key,
    required this.categoryName,
  });

  final String categoryName;

  @override
  Widget build(BuildContext context) {
    final schemes = const SchemeService().getByCategory(categoryName);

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
                return SchemeCard(scheme: schemes[index]);
              },
            ),
    );
  }
}
