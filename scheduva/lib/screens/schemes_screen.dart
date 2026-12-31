import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../services/scheme_service.dart';
import '../widgets/scheme_card.dart';

class SchemesScreen extends StatefulWidget {
  const SchemesScreen({super.key, this.initialCategory = 'All'});

  final String initialCategory;

  @override
  State<SchemesScreen> createState() => _SchemesScreenState();
}

class _SchemesScreenState extends State<SchemesScreen> {
  final _schemeService = const SchemeService();
  late String _selectedCategory;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
  }

  @override
  Widget build(BuildContext context) {
    final allCategories = ['All', ...SchemeService.categories];
    final schemes = _schemeService.getByCategory(_selectedCategory);

    return Scaffold(
      appBar: AppBar(title: const Text('Government Schemes')),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              scrollDirection: Axis.horizontal,
              itemCount: allCategories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = allCategories[index];
                final isSelected = category == _selectedCategory;
                return ChoiceChip(
                  label: Text(category),
                  selected: isSelected,
                  selectedColor: AppColors.navyBlue,
                  labelStyle: TextStyle(
                    color: isSelected ? AppColors.white : AppColors.navyBlue,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  onSelected: (_) {
                    setState(() => _selectedCategory = category);
                  },
                );
              },
            ),
          ),
          Expanded(
            child: schemes.isEmpty
                ? const Center(
                    child: Text('No schemes found for this category.'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                    itemCount: schemes.length,
                    itemBuilder: (context, index) {
                      return SchemeCard(scheme: schemes[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
