import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../models/government_scheme.dart';
import '../providers/favourites_documents_provider.dart';
import '../routing/app_routes.dart';

class SchemeCard extends StatelessWidget {
  const SchemeCard({
    super.key,
    required this.scheme,
  });

  final GovernmentScheme scheme;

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

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.of(context).pushNamed(
            AppRoutes.schemeDetails,
            arguments: scheme,
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    scheme.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.navyBlue,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.skyBlue,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    scheme.category,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.navyBlue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              scheme.department,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.lightBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Text(scheme.description, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 12),
            _InfoRow(
              icon: Icons.verified_user_outlined,
              label: 'Eligibility',
              value: scheme.eligibility,
            ),
            const SizedBox(height: 6),
            _InfoRow(
              icon: Icons.card_giftcard_outlined,
              label: 'Benefits',
              value: scheme.benefits,
            ),
            const SizedBox(height: 6),
            _InfoRow(
              icon: Icons.event_outlined,
              label: 'Deadline',
              value: scheme.deadline,
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Consumer<FavouritesDocumentsProvider>(
                  builder: (context, favProvider, _) {
                    final isFav = favProvider.isFavourite(scheme.id);
                    return IconButton(
                      tooltip:
                          isFav ? 'Remove from Favourites' : 'Save Favourite',
                      icon: Icon(
                        isFav
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: isFav ? AppColors.error : AppColors.mutedText,
                      ),
                      onPressed: () => favProvider.toggleFavourite(scheme.id),
                    );
                  },
                ),
                TextButton.icon(
                  onPressed: () => _copyOfficialLink(context),
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: const Text('Official Website'),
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.navyBlue),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.slateText,
              ),
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(
                  text: value,
                  style: const TextStyle(color: AppColors.mutedText),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
