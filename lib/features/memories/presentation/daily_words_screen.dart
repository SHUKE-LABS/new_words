import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/reporting/presentation/report_content_dialog.dart';
import 'package:new_words/features/word_detail/presentation/word_detail_screen.dart';
import 'package:new_words/common/widgets/state_message.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/memories_provider.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/services/content_report_service.dart';
import 'package:new_words/services/legal_link_launcher.dart';
import 'package:new_words/utils/error_text.dart';

class DailyWordsScreen extends StatefulWidget {
  final WordExplanation referenceWord;
  final LegalLinkLauncher? reportLauncher;

  const DailyWordsScreen({
    super.key,
    required this.referenceWord,
    this.reportLauncher,
  });

  @override
  State<DailyWordsScreen> createState() => _DailyWordsScreenState();
}

class _DailyWordsScreenState extends State<DailyWordsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<MemoriesProvider>(context, listen: false);
      provider.loadWordsForWordDate(widget.referenceWord);
    });
  }

  Future<void> _refreshWords() async {
    final provider = Provider.of<MemoriesProvider>(context, listen: false);
    await provider.loadWordsForWordDate(widget.referenceWord);
  }

  void _navigateToWordDetail(WordExplanation word) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (context) => WordDetailScreen(
              wordExplanation: word,
              reportLauncher: widget.reportLauncher,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.newWordsPalette;
    final radii = context.newWordsRadii;
    final localizations = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(localizations.dailyWordsTitle)),
      body: Consumer<MemoriesProvider>(
        builder: (context, provider, child) {
          if (provider.isLoadingDate) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.dateError != null) {
            return StateMessage(
              title: localizations.failedToLoadWords,
              subtitle: errorText(localizations, provider.dateError),
              variant: StateMessageVariant.error,
              action: ElevatedButton(
                onPressed: _refreshWords,
                child: Text(localizations.retryButton),
              ),
            );
          }

          if (provider.dateWords.isEmpty) {
            return StateMessage(
              title: localizations.noWordsFound,
              subtitle: localizations.noWordsOnDate,
              action: ElevatedButton(
                onPressed: _refreshWords,
                child: Text(localizations.refreshListButton),
              ),
            );
          }

          // A date-only value: converting its timezone could change the day.
          final date = provider.selectedDate;

          return Column(
            children: [
              // Date header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.accentSoft,
                  borderRadius: radii.bottomSheet,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      date == null
                          ? ''
                          : DateFormat.yMMMEd(
                              Localizations.localeOf(context).toLanguageTag(),
                            ).format(date),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: colors.ink,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      localizations.wordsLearned(provider.dateWordsCount),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.ink,
                      ),
                    ),
                  ],
                ),
              ),
              // Words list
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refreshWords,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.dateWords.length,
                    itemBuilder: (context, index) {
                      final word = provider.dateWords[index];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: colors.card,
                          borderRadius: radii.card,
                          boxShadow: [
                            BoxShadow(
                              color: colors.line,
                              offset: const Offset(0, 2),
                            ),
                            BoxShadow(
                              color: colors.cardShadow,
                              offset: const Offset(0, 6),
                              blurRadius: 14,
                            ),
                          ],
                        ),
                        child: Material(
                          color: colors.card,
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            title: Text(
                              word.wordText,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: colors.ink,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 8),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: MarkdownBody(
                                        data: _truncateMarkdown(
                                          word.markdownExplanation,
                                        ),
                                        styleSheet: MarkdownStyleSheet(
                                          p: theme.textTheme.bodyMedium
                                              ?.copyWith(color: colors.muted),
                                          textAlign: WrapAlignment.start,
                                        ),
                                      ),
                                    ),
                                    ReportContentButton(
                                      content:
                                          ReportableContent.wordExplanation(
                                            word,
                                          ),
                                      launcher: widget.reportLauncher,
                                    ),
                                  ],
                                ),
                                if (word.providerModelName != null) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    '${localizations.generatedByPrefix} '
                                    '${word.providerModelName}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.muted,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            trailing: Icon(
                              Icons.chevron_right,
                              color: colors.muted,
                            ),
                            onTap: () => _navigateToWordDetail(word),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _truncateMarkdown(String markdown) {
    // Limit markdown length for preview while preserving formatting
    if (markdown.length > 200) {
      return '${markdown.substring(0, 200)}...';
    }
    return markdown;
  }
}
