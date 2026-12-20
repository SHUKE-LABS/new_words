import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:provider/provider.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/reporting/presentation/report_content_dialog.dart';
import 'package:new_words/features/memories/presentation/daily_words_screen.dart';
import 'package:new_words/features/word_detail/presentation/word_detail_screen.dart';
import 'package:new_words/providers/memories_provider.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/common/widgets/state_message.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/services/content_report_service.dart';
import 'package:new_words/services/legal_link_launcher.dart';
import 'package:new_words/utils/timezone_helper.dart';

class MemoriesScreen extends StatefulWidget {
  const MemoriesScreen({super.key, this.reportLauncher});

  final LegalLinkLauncher? reportLauncher;

  @override
  State<MemoriesScreen> createState() => _MemoriesScreenState();
}

class _MemoriesScreenState extends State<MemoriesScreen> {
  bool _hasLoadedData = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasLoadedData) return;

    // Lazy loading: Load data only when this page is first accessed
    _hasLoadedData = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = Provider.of<MemoriesProvider>(context, listen: false);
      if (provider.memoryWords.isEmpty && !provider.isLoadingMemories) {
        provider.loadSpacedRepetitionWords();
      }
    });
  }

  Future<void> _refreshMemories() async {
    await Provider.of<MemoriesProvider>(
      context,
      listen: false,
    ).refreshMemories();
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

  void _navigateToDailyWords(WordExplanation word) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (context) => DailyWordsScreen(
              referenceWord: word,
              reportLauncher: widget.reportLauncher,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.memoriesTitle)),
      body: ValueListenableBuilder<bool>(
        valueListenable: TimezoneHelper.readiness,
        builder:
            (context, _, child) => Consumer<MemoriesProvider>(
              builder: (context, provider, child) {
                if (provider.isLoadingMemories &&
                    provider.memoryWords.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.memoriesError != null &&
                    provider.memoryWords.isEmpty) {
                  return StateMessage(
                    title: AppLocalizations.of(context)!.failedToLoadMemories,
                    subtitle: provider.memoriesError,
                    variant: StateMessageVariant.error,
                    action: ElevatedButton(
                      onPressed: _refreshMemories,
                      child: Text(AppLocalizations.of(context)!.retryButton),
                    ),
                  );
                }

                if (provider.memoryWords.isEmpty) {
                  return StateMessage(
                    title: AppLocalizations.of(context)!.noMemoriesYet,
                    subtitle: AppLocalizations.of(context)!.startLearningWords,
                    action: ElevatedButton(
                      onPressed: _refreshMemories,
                      child: Text(
                        AppLocalizations.of(context)!.refreshListButton,
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _refreshMemories,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.memoryWords.length,
                    itemBuilder: (context, index) {
                      final word = provider.memoryWords[index];
                      final spacedRepetitionText = provider
                          .getSpacedRepetitionText(word);
                      final theme = Theme.of(context);
                      final colors = context.newWordsPalette;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: colors.card,
                          borderRadius: theme.newWordsRadii.card,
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
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Clickable title with word and arrow
                              GestureDetector(
                                onTap: () => _navigateToDailyWords(word),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '$spacedRepetitionText - ${word.wordText}',
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(color: colors.accent),
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right,
                                      color: colors.accent,
                                      size: 24,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              // Explanation content - clickable to go to word detail.
                              // The report action is outside this gesture target so
                              // it cannot also navigate to the detail screen.
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => _navigateToWordDetail(word),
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
                                  ),
                                  ReportContentButton(
                                    content: ReportableContent.wordExplanation(
                                      word,
                                    ),
                                    launcher: widget.reportLauncher,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
      ),
    );
  }

  String _truncateMarkdown(String markdown) {
    // Limit markdown length for preview while preserving formatting
    if (markdown.length > 150) {
      return '${markdown.substring(0, 150)}...';
    }
    return markdown;
  }
}
