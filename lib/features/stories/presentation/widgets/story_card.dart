import 'package:flutter/material.dart';
import 'package:new_words/entities/story.dart';
import 'package:new_words/features/stories/presentation/story_detail_screen.dart';
import 'package:new_words/features/stories/utils/story_utils.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/utils/util.dart';

class StoryCard extends StatelessWidget {
  final Story story;

  const StoryCard({super.key, required this.story});

  void _navigateToDetail(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => StoryDetailScreen(story: story)),
    );
  }

  String _getPreviewContent(String content) {
    // Use the utility method to get properly formatted preview
    return StoryUtils.getStoryPreview(content, maxLength: 150);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.newWordsPalette;
    final radii = context.newWordsRadii;

    return Card(
      elevation: 2,
      child: InkWell(
        onTap: () => _navigateToDetail(context),
        borderRadius: radii.card,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with read status only
              Row(
                children: [
                  // Read status indicator
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: story.isRead ? colors.accent : colors.warn,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    story.isRead ? 'Read' : 'Unread',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: story.isRead ? colors.accent : colors.warn,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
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
                            color: theme.colorScheme.primary.withValues(
                              alpha: 0.1,
                            ),
                            borderRadius: radii.pill,
                            border: Border.all(
                              color: theme.colorScheme.primary.withValues(
                                alpha: 0.3,
                              ),
                            ),
                          ),
                          child: Text(
                            word,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.primary,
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
                      '+${story.vocabularyWords.length - 5} more words',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
              ],

              // Footer with metadata
              Row(
                children: [
                  Icon(Icons.schedule, size: 16, color: colors.muted),
                  const SizedBox(width: 4),
                  Text(
                    Util.formatUnixTimestampToLocalDate(
                      story.createdAt,
                      'MMM d, yyyy',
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
                      color: story.isFavorited ? colors.danger : colors.muted,
                    ),
                    if (story.favoriteCount > 0) ...[
                      const SizedBox(width: 4),
                      Text(
                        '${story.favoriteCount}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color:
                              story.isFavorited ? colors.danger : colors.muted,
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
