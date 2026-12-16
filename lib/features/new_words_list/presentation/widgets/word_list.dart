import 'package:flutter/material.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/utils/util.dart';
import 'package:new_words/services/legal_link_launcher.dart';
import 'word_list_item.dart';

class WordList extends StatefulWidget {
  final List<WordExplanation> words;
  final ValueChanged<WordExplanation> onItemTap;
  final Future<bool> Function(WordExplanation) onDelete;
  final Future<void> Function() onRefresh;
  final bool isLoading;
  final bool canLoadMore;
  final ScrollController scrollController;
  final Widget? header;
  final LegalLinkLauncher? reportLauncher;

  const WordList({
    super.key,
    required this.words,
    required this.onItemTap,
    required this.onDelete,
    required this.onRefresh,
    required this.scrollController,
    this.isLoading = false,
    this.canLoadMore = false,
    this.header,
    this.reportLauncher,
  });

  @override
  State<WordList> createState() => _WordListState();
}

class _WordListState extends State<WordList> {
  String? _getDateIfFirstOfDay(int index, List<WordExplanation> words) {
    if (index < 0 || index >= words.length) return null;

    final currentWord = words[index];
    final currentDate = Util.formatUnixTimestampToLocalDate(
      currentWord.updatedAt,
      'yyyy-MM-dd',
    );

    // Show date if this is the first word or if date changed from previous word
    if (index == 0) {
      return currentDate;
    }

    final previousWord = words[index - 1];
    final previousDate = Util.formatUnixTimestampToLocalDate(
      previousWord.updatedAt,
      'yyyy-MM-dd',
    );

    return currentDate != previousDate ? currentDate : null;
  }

  @override
  Widget build(BuildContext context) {
    // Use words directly as backend provides sorted data, and new words are inserted at index 0
    final allWords = widget.words;
    final headerCount = widget.header == null ? 0 : 1;

    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView.builder(
        controller: widget.scrollController,
        itemCount: headerCount + allWords.length + (widget.canLoadMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (widget.header != null && index == 0) {
            return widget.header!;
          }

          final wordIndex = index - headerCount;
          if (widget.canLoadMore && wordIndex == allWords.length) {
            return const Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final word = allWords[wordIndex];
          final dateLabel = _getDateIfFirstOfDay(wordIndex, allWords);

          return Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              dateLabel == null ? 10 : 16,
              16,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (dateLabel != null) ...[
                  Padding(
                    padding: const EdgeInsets.only(left: 2, bottom: 8),
                    child: Text(
                      dateLabel,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).newWordsPalette.muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
                WordListItem(
                  word: word,
                  onTap: () => widget.onItemTap(word),
                  onDelete: widget.onDelete,
                  reportLauncher: widget.reportLauncher,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
