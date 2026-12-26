import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/reporting/presentation/report_content_dialog.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/services/content_report_service.dart';
import 'package:new_words/services/legal_link_launcher.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/utils/markdown_parser.dart';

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
                  _buildPreview(
                    theme.textTheme.bodyMedium?.copyWith(color: colors.muted),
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

  Widget _buildPreview(TextStyle? style) {
    final meaning = _firstMeaning(word.markdownExplanation);
    if (meaning == null) {
      return MarkdownBody(
        data: _truncateMarkdownPreview(word.markdownExplanation),
        styleSheet: MarkdownStyleSheet(p: style),
      );
    }

    final full = '${meaning.title} ${meaning.text}'.characters;
    final preview = full.take(maxPreviewLength).string;
    final titleEnd = min(meaning.title.length, preview.length);
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(
            text: preview.substring(0, titleEnd),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          TextSpan(text: preview.substring(titleEnd)),
          if (full.length > maxPreviewLength) const TextSpan(text: '...'),
        ],
      ),
    );
  }

  /// The first `###` heading and the paragraph below it, as plain text.
  ///
  /// The server writes each meaning of a structured explanation this way. The
  /// section headings above are translated, so only the structure identifies it.
  static ({String title, String text})? _firstMeaning(String markdown) {
    final lines = LineSplitter.split(
      markdown,
    ).skipWhile((line) => !line.startsWith('### '));
    if (lines.isEmpty) return null;

    final paragraph = lines
        .skip(1)
        .skipWhile((line) => line.trim().isEmpty)
        .takeWhile(
          (line) => line.trim().isNotEmpty && !_headingPattern.hasMatch(line),
        )
        .map((line) => line.trim())
        .join(' ');
    final title = MarkdownParser.plainText(lines.first.substring(4)).trim();
    final text = MarkdownParser.plainText(paragraph).trim();
    if (title.isEmpty || text.isEmpty) return null;
    return (title: title, text: text);
  }

  static final _headingPattern = RegExp(r'^#{1,6}\s');

  String _truncateMarkdownPreview(String markdown) {
    // Remove newlines and truncate preview
    return markdown.length > maxPreviewLength
        ? '${markdown.substring(0, maxPreviewLength)}...'
        : markdown;
  }
}
