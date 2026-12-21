import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/utils/markdown_parser.dart';
import 'package:new_words/utils/learning_word_tokenizer.dart';

/// Widget that displays markdown with inline TTS buttons for sample sentences
class TtsMarkdownWidget extends StatefulWidget {
  final WordExplanation explanation;
  final Future<void> Function(String sentence) onSpeak;
  final Future<void> Function(String word)? onWordTap;
  final MarkdownTapLinkCallback? onTapLink;
  final bool showTts;
  final MarkdownStyleSheet? styleSheet;

  const TtsMarkdownWidget({
    super.key,
    required this.explanation,
    required this.onSpeak,
    this.onWordTap,
    this.onTapLink,
    this.showTts = true,
    this.styleSheet,
  });

  @override
  State<TtsMarkdownWidget> createState() => _TtsMarkdownWidgetState();
}

class _TtsMarkdownWidgetState extends State<TtsMarkdownWidget> {
  late List<String> _sentencesWithTts;
  late String _processedMarkdown;

  @override
  void initState() {
    super.initState();
    _sentencesWithTts = [];
    _processedMarkdown = _processMarkdown(
      widget.explanation.markdownExplanation,
      widget.explanation.learningLanguage,
      widget.explanation.explanationLanguage,
      _sentencesWithTts,
    );
  }

  @override
  void didUpdateWidget(TtsMarkdownWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.explanation != widget.explanation ||
        oldWidget.onWordTap != widget.onWordTap ||
        oldWidget.showTts != widget.showTts) {
      _sentencesWithTts.clear();
      _processedMarkdown = _processMarkdown(
        widget.explanation.markdownExplanation,
        widget.explanation.learningLanguage,
        widget.explanation.explanationLanguage,
        _sentencesWithTts,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return _TtsMarkdownBody(
      data: _processedMarkdown,
      selectable: true,
      styleSheet: widget.styleSheet,
      sentencesWithTts: _sentencesWithTts,
      onSpeak: widget.onSpeak,
      onWordTap: widget.onWordTap,
      onTapLink: widget.onTapLink,
      showTts: widget.showTts,
    );
  }

  /// Process markdown to mark TTS sentences with bold emoji markers
  String _processMarkdown(
    String markdown,
    String learningLanguage,
    String explanationLanguage,
    List<String> sentencesWithTts,
  ) {
    final lines = markdown.split('\n');
    final processed = <String>[];
    int? activeListIndent;
    var inFencedCode = false;

    for (final line in lines) {
      final isFence = _isFenceLine(line);
      if (isFence) {
        inFencedCode = !inFencedCode;
        activeListIndent = null;
        processed.add(line);
        continue;
      }

      final isListItem = _isListItem(line);
      final isContinuation =
          !isListItem &&
          activeListIndent != null &&
          line.trim().isNotEmpty &&
          _leadingWhitespace(line) > activeListIndent;

      if (isListItem) {
        activeListIndent = _leadingWhitespace(line);
      }

      final runs = _hasLanguageMetadata(learningLanguage, explanationLanguage)
          ? MarkdownParser.extractLearningLanguageRuns(
              line,
              learningLanguage,
              explanationLanguage: explanationLanguage,
              allowUnmarkedSharedScript: isListItem || isContinuation,
              isCodeLine: inFencedCode,
            )
          : const <MarkdownLanguageRun>[];
      if (runs.isNotEmpty) {
        var annotatedLine = line;
        final ttsStartIndex = sentencesWithTts.length;
        for (var runIndex = runs.length - 1; runIndex >= 0; runIndex--) {
          final run = runs[runIndex];
          var annotatedRun = line.substring(run.start, run.end);
          if (widget.onWordTap != null) {
            annotatedRun = LearningWordTokenizer.annotateRun(
              annotatedRun,
              learningLanguage,
            );
          }
          if (widget.showTts) {
            // Carry the source-order queue index in the hidden marker. The
            // Markdown visitor may visit an inline node more than once while
            // building selectable text, so a render-order counter alone can
            // desynchronise the button from its sentence.
            annotatedRun = '$annotatedRun **🔊${ttsStartIndex + runIndex}**';
          }
          annotatedLine =
              '${annotatedLine.substring(0, run.start)}$annotatedRun'
              '${annotatedLine.substring(run.end)}';
        }
        if (widget.showTts) {
          sentencesWithTts.addAll(runs.map((run) => run.text));
        }
        processed.add(annotatedLine);
        if (!isListItem && !isContinuation && line.trim().isNotEmpty) {
          activeListIndent = null;
        }
        continue;
      }

      if (widget.onWordTap != null && !inFencedCode) {
        final lookupLine = LearningWordTokenizer.annotateMarkdownLine(
          line,
          learningLanguage,
          allowNonProseForLookup: _isHeadingLine(line),
        );
        if (lookupLine != line) {
          processed.add(lookupLine);
          if (!isListItem && !isContinuation && line.trim().isNotEmpty) {
            activeListIndent = null;
          }
          continue;
        }
      }

      if (!isListItem && !isContinuation && line.trim().isNotEmpty) {
        activeListIndent = null;
      }
      processed.add(line);
    }

    return processed.join('\n');
  }

  /// Check if line is a markdown list item
  bool _isListItem(String line) {
    final trimmed = line.trimLeft();
    // Unordered list: -, *, +
    if (RegExp(r'^[\-\*+]\s+').hasMatch(trimmed)) return true;
    // Ordered list: 1. 2. 3. etc.
    if (RegExp(r'^\d+[\.\)]\s+').hasMatch(trimmed)) return true;
    return false;
  }

  bool _isFenceLine(String line) {
    return RegExp(r'^\s*(?:```|~~~)').hasMatch(line);
  }

  bool _isHeadingLine(String line) {
    return line.trimLeft().startsWith('#');
  }

  bool _hasLanguageMetadata(
    String learningLanguage,
    String explanationLanguage,
  ) {
    final languageCode = RegExp(r'^[A-Za-z]{2}');
    return languageCode.hasMatch(learningLanguage.trim()) &&
        languageCode.hasMatch(explanationLanguage.trim());
  }

  int _leadingWhitespace(String line) {
    return line.length - line.trimLeft().length;
  }
}

/// Custom MarkdownBody that handles TTS for speaker buttons
class _TtsMarkdownBody extends StatefulWidget {
  final String data;
  final bool selectable;
  final MarkdownStyleSheet? styleSheet;
  final List<String> sentencesWithTts;
  final Future<void> Function(String sentence) onSpeak;
  final Future<void> Function(String word)? onWordTap;
  final MarkdownTapLinkCallback? onTapLink;
  final bool showTts;

  const _TtsMarkdownBody({
    required this.data,
    required this.selectable,
    this.styleSheet,
    required this.sentencesWithTts,
    required this.onSpeak,
    this.onWordTap,
    this.onTapLink,
    required this.showTts,
  });

  @override
  State<_TtsMarkdownBody> createState() => _TtsMarkdownBodyState();
}

class _TtsMarkdownBodyState extends State<_TtsMarkdownBody> {
  int _buttonIndex = 0;

  @override
  Widget build(BuildContext context) {
    // Reset button counter for each build
    _buttonIndex = 0;

    return MarkdownBody(
      data: widget.data,
      selectable: widget.selectable,
      styleSheet: widget.styleSheet,
      onTapLink: (text, href, title) {
        if (href?.startsWith('lookup:') == true) {
          widget.onWordTap?.call(text);
        } else {
          widget.onTapLink?.call(text, href, title);
        }
      },
      builders: {
        'strong': _TtsStrongBuilder(
          sentencesWithTts: widget.sentencesWithTts,
          onSpeak: widget.onSpeak,
          onButtonRendered: () {
            final index = _buttonIndex;
            _buttonIndex++;
            return index;
          },
        ),
      },
    );
  }
}

/// Custom strong builder that converts 🔊 emoji to clickable buttons
class _TtsStrongBuilder extends MarkdownElementBuilder {
  final List<String> sentencesWithTts;
  final Future<void> Function(String sentence) onSpeak;
  final int Function() onButtonRendered;

  _TtsStrongBuilder({
    required this.sentencesWithTts,
    required this.onSpeak,
    required this.onButtonRendered,
  });

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final text = _getElementText(element);

    final marker = RegExp(r'^🔊(\d+)$').firstMatch(text.trim());
    if (marker != null || text.trim() == '🔊') {
      final index = marker == null
          ? onButtonRendered()
          : int.parse(marker.group(1)!);
      if (index >= 0 && index < sentencesWithTts.length) {
        final sentence = sentencesWithTts[index];

        return Text.rich(
          TextSpan(
            children: [
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSpeak(sentence),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 4, right: 4),
                    child: Icon(
                      Icons.volume_up,
                      size: 16,
                      color: context.newWordsPalette.accent,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }
    }

    return super.visitElementAfterWithContext(
      context,
      element,
      preferredStyle,
      parentStyle,
    );
  }

  /// Get text content from an element
  String _getElementText(md.Element element) {
    final buffer = StringBuffer();

    void traverse(md.Node? node) {
      if (node == null) return;
      if (node is md.Text) {
        buffer.write(node.text);
      } else if (node is md.Element) {
        final children = node.children;
        if (children != null) {
          for (final child in children) {
            traverse(child);
          }
        }
      }
    }

    traverse(element);
    return buffer.toString();
  }
}
