import 'package:flutter/material.dart';
import 'package:new_words/common/widgets/hedgehog.dart';
import 'package:new_words/entities/review.dart';
import 'package:new_words/features/review/presentation/review_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/memories_provider.dart';
import 'package:new_words/services/legal_link_launcher.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:provider/provider.dart';

/// "N words due today". Opens the review queue.
class DueReviewCard extends StatelessWidget {
  const DueReviewCard({super.key, required this.due, this.reportLauncher});

  /// The card for [provider]'s queue, or null when there is nothing to review.
  static DueReviewCard? maybeFor(
    MemoriesProvider? provider, {
    LegalLinkLauncher? reportLauncher,
  }) {
    final due = provider?.dueReview;
    if (due == null || due.dueTodayCount <= 0 || due.items.isEmpty) return null;
    return DueReviewCard(due: due, reportLauncher: reportLauncher);
  }

  final DueReview due;
  final LegalLinkLauncher? reportLauncher;

  Future<void> _openQueue(BuildContext context) async {
    final provider = Provider.of<MemoriesProvider>(context, listen: false);
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            ReviewScreen(queue: due.items, reportLauncher: reportLauncher),
      ),
    );
    // Finished or left early, some words may no longer be due.
    await provider.loadDueReview();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = context.newWordsPalette;
    final radii = theme.newWordsRadii;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openQueue(context),
          borderRadius: radii.card,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                const Hedgehog(pose: HedgehogPose.idle, size: 72),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    localizations.wordsDueToday(due.dueTodayCount),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colors.ink,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right, color: colors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
