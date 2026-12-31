import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../providers/favourites_documents_provider.dart';
import '../services/scheme_service.dart';
import '../widgets/scheme_card.dart';

class FavouritesDocumentsScreen extends StatelessWidget {
  const FavouritesDocumentsScreen({super.key, this.initialTab = 0});

  final int initialTab;

  void _showAddDocumentDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add Document'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Document name',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              context
                  .read<FavouritesDocumentsProvider>()
                  .addDocument(controller.text);
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allSchemes = const SchemeService().getAll();

    return DefaultTabController(
      length: 2,
      initialIndex: initialTab,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Favourites & Documents'),
          bottom: const TabBar(
            indicatorColor: AppColors.white,
            labelColor: AppColors.white,
            unselectedLabelColor: AppColors.skyBlue,
            tabs: [
              Tab(icon: Icon(Icons.favorite_outline), text: 'Favourites'),
              Tab(icon: Icon(Icons.folder_outlined), text: 'Documents'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Favourites tab
            Consumer<FavouritesDocumentsProvider>(
              builder: (context, provider, _) {
                final favSchemes = allSchemes
                    .where((s) => provider.isFavourite(s.id))
                    .toList();

                if (favSchemes.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.favorite_border_rounded,
                            size: 56,
                            color: AppColors.mutedText,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No favourite schemes yet.',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tap the heart icon on any scheme to save it here.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: favSchemes.length,
                  itemBuilder: (context, index) =>
                      SchemeCard(scheme: favSchemes[index]),
                );
              },
            ),

            // Documents checklist tab
            Consumer<FavouritesDocumentsProvider>(
              builder: (context, provider, _) {
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Document Readiness',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: AppColors.navyBlue,
                                  ),
                                ),
                                Text(
                                  '${provider.documentCompletionPercentage}%',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: AppColors.lightBlue,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${provider.completedDocumentsCount} of ${provider.totalDocumentsCount} documents ready',
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: provider.documentCompletionRate,
                                minHeight: 8,
                                backgroundColor: AppColors.skyBlue,
                                valueColor:
                                    const AlwaysStoppedAnimation<Color>(
                                  AppColors.navyBlue,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...provider.documents.map(
                      (doc) => Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: Checkbox(
                            value: doc.isReady,
                            onChanged: (_) => provider.toggleDocument(doc.id),
                          ),
                          title: Text(
                            doc.name,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: doc.isReady
                                  ? AppColors.mutedText
                                  : AppColors.slateText,
                              fontWeight: FontWeight.w600,
                              decoration: doc.isReady
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          trailing: IconButton(
                            tooltip: 'Delete',
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 20,
                              color: AppColors.error,
                            ),
                            onPressed: () => provider.deleteDocument(doc.id),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    OutlinedButton.icon(
                      onPressed: () => _showAddDocumentDialog(context),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Document'),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
