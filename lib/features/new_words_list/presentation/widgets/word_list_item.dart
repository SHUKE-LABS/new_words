import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/reporting/presentation/report_content_dialog.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/services/content_report_service.dart';
import 'package:new_words/services/legal_link_launcher.dart';
import 'package:new_words/theme/new_words_theme.dart';

class WordListItem extends StatelessWidget {
  final WordExplanation word;
  final VoidCallback onTap;
  final Future<bool> Function(WordExplanation)? onDelete;
  final int maxPreviewLength;
  final LegalLinkLauncher? reportLauncher;

  const WordListItem({
    super.key,
    required this.word,
    required this.onTap,
    this.onDelete,
    this.maxPreviewLength = 80,
    this.reportLauncher,
  });

  @override
  Widget build(BuildContext context) {
    final timeString = _formatTime(word.updatedAt);
    final colors = context.newWordsPalette;
    final theme = Theme.of(context);

    final card = Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: onTap,
              borderRadius: theme.newWordsRadii.card,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          word.wordText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(timeString, style: theme.textTheme.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 4),
                  MarkdownBody(
                    data: _truncateMarkdownPreview(word.markdownExplanation),
                    styleSheet: MarkdownStyleSheet(
                      p: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: ReportContentButton(
                content: ReportableContent.wordExplanation(word),
                launcher: reportLauncher,
              ),
            ),
          ],
        ),
      ),
    );

    if (onDelete == null) {
      return card;
    }

    return Dismissible(
      key: ValueKey(word.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        final localizations = AppLocalizations.of(context)!;
        final confirmed = await showDialog(
          context: context,
          builder:
              (dialogContext) => AlertDialog(
                title: Text(localizations.deleteWordTitle),
                content: Text(localizations.deleteWordConfirmation),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: Text(localizations.cancelButton),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    child: Text(localizations.deleteButton),
                  ),
                ],
              ),
        );
        if (confirmed != true) return false;
        return onDelete!(word);
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20.0),
        color: colors.danger,
        child: Icon(Icons.delete, color: colors.surface),
      ),
      child: card,
    );
  }

  String _formatTime(int timestamp) {
    final dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    final localTime = dateTime.toLocal();
    return '${localTime.hour}:${localTime.minute.toString().padLeft(2, '0')}';
  }

  String _truncateMarkdownPreview(String markdown) {
    // Remove newlines and truncate preview
    return markdown.length > maxPreviewLength
        ? '${markdown.substring(0, maxPreviewLength)}...'
        : markdown;
  }
}
