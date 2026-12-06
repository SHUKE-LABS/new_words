import 'package:flutter/material.dart';
import 'package:new_words/common/widgets/hedgehog.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/theme/new_words_theme.dart';

class WordListGreeting extends StatelessWidget {
  const WordListGreeting({super.key, required this.dueCount, this.onTap});

  final int dueCount;
  final VoidCallback? onTap;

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
          onTap: onTap,
          borderRadius: radii.card,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                const Hedgehog(pose: HedgehogPose.idle, size: 72),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    localizations.wordsDueToday(dueCount),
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
