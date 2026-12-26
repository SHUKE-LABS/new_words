import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:new_words/entities/story.dart';
import 'package:new_words/features/reporting/presentation/report_content_dialog.dart';
import 'package:new_words/features/stories/presentation/story_detail_screen.dart';
import 'package:new_words/features/stories/utils/story_utils.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/services/content_report_service.dart';
import 'package:new_words/services/legal_link_launcher.dart';
import 'package:new_words/theme/new_words_theme.dart';

class StoryCard extends StatelessWidget {
  final Story story;
  final LegalLinkLauncher? reportLauncher;

  const StoryCard({super.key, required this.story, this.reportLauncher});

  void _navigateToDetail(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (context) =>
                StoryDetailScreen(story: story, reportLauncher: reportLauncher),
      ),
    );
  }

  String _getPreviewContent(String content) {
    // Use the utility method to get properly formatted preview
    return StoryUtils.getStoryPreview(content, maxLength: 150);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localizations = AppLocalizations.of(context)!;
    final colors = context.newWordsPalette;
    final radii = context.newWordsRadii;
    final statusColor = story.isRead ? colors.accent : colors.warn;
    final statusBackground =
        story.isRead ? colors.accentSoft : colors.warnBackground;

    return Card(
      margin: EdgeInsets.zero,
      color: colors.card,
      elevation: 3,
      shadowColor: colors.cardShadow,
      shape: RoundedRectangleBorder(
        borderRadius: radii.card,
        side: BorderSide(color: colors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => _navigateToDetail(context),
              borderRadius: radii.card,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: statusBackground,
                      borderRadius: radii.pill,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: statusColor,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          story.isRead
                              ? localizations.readStatus
                              : localizations.unreadStatus,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: statusColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Story content preview
                  Text(
                    _getPreviewContent(story.content),
                    style: theme.textTheme.bodyMedium,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  // Vocabulary words
                  if (story.vocabularyWords.isNotEmpty) ...[
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children:
                          story.vocabularyWords.take(5).map((word) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: colors.accentSoft,
                                borderRadius: radii.pill,
                              ),
                              child: Text(
                                word,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.accent,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }).toList(),
                    ),
                    if (story.vocabularyWords.length > 5)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          localizations.moreWords(
                            story.vocabularyWords.length - 5,
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.muted,
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 4),
            // Keep reporting outside the navigation InkWell so the compact
            // action cannot also open the story.
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _navigateToDetail(context),
                    borderRadius: radii.card,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Icon(Icons.schedule, size: 16, color: colors.muted),
                          const SizedBox(width: 4),
                          Text(
                            DateFormat.yMMMd(
                              Localizations.localeOf(context).toLanguageTag(),
                            ).format(
                              DateTime.fromMillisecondsSinceEpoch(
                                story.createdAt * 1000,
                              ),
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.muted,
                            ),
                          ),
                          const Spacer(),
                          // Single heart showing both user status and total count
                          if (story.isFavorited || story.favoriteCount > 0) ...[
                            Icon(
                              story.isFavorited
                                  ? Icons.favorite
                                  : Icons.favorite_outline,
                              size: 16,
                              color:
                                  story.isFavorited
                                      ? colors.danger
                                      : colors.muted,
                            ),
                            if (story.favoriteCount > 0) ...[
                              const SizedBox(width: 4),
                              Text(
                                '${story.favoriteCount}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color:
                                      story.isFavorited
                                          ? colors.danger
                                          : colors.muted,
                                ),
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ReportContentButton(
                  content: ReportableContent.story(story),
                  launcher: reportLauncher,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
