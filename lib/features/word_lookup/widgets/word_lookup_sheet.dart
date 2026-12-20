import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:provider/provider.dart';

import 'package:new_words/common/foundation/foundation.dart';
import 'package:new_words/dependency_injection.dart';
import 'package:new_words/entities/lookup_word_response.dart';
import 'package:new_words/features/word_detail/widgets/tts_markdown_builder.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/theme/new_words_theme.dart';

enum _LookupSheetState { loading, loaded, added, error }

/// Bottom sheet used by target-language words in the reading surfaces.
class WordLookupSheet extends StatefulWidget {
  final String word;
  final VocabularyProvider vocabularyProvider;
  final TtsService? ttsService;

  const WordLookupSheet({
    super.key,
    required this.word,
    required this.vocabularyProvider,
    this.ttsService,
  });

  static Future<void> show(BuildContext context, String word) async {
    final provider = Provider.of<VocabularyProvider>(context, listen: false);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder:
          (context) =>
              WordLookupSheet(word: word, vocabularyProvider: provider),
    );
  }

  @override
  State<WordLookupSheet> createState() => _WordLookupSheetState();
}

class _WordLookupSheetState extends State<WordLookupSheet> {
  late final TtsService _ttsService;
  _LookupSheetState _state = _LookupSheetState.loading;
  LookupWordResponse? _lookup;
  String? _error;
  bool _adding = false;

  @override
  void initState() {
    super.initState();
    _ttsService = widget.ttsService ?? locator<TtsService>();
    _lookupWord();
  }

  Future<void> _lookupWord() async {
    try {
      final result = await widget.vocabularyProvider.lookupWord(widget.word);
      if (!mounted) return;
      setState(() {
        _lookup = result;
        _state =
            result.inMyList
                ? _LookupSheetState.added
                : _LookupSheetState.loaded;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = _messageFor(error);
        _state = _LookupSheetState.error;
      });
    }
  }

  Future<void> _addWord() async {
    if (_adding || _lookup == null) return;
    setState(() => _adding = true);

    final added = await widget.vocabularyProvider.addNewWord(widget.word);
    if (!mounted) return;

    if (added != null) {
      setState(() {
        _adding = false;
        _state = _LookupSheetState.added;
      });
      return;
    }

    setState(() {
      _adding = false;
      _error = widget.vocabularyProvider.addError ?? 'Could not add word.';
      _state = _LookupSheetState.error;
    });
  }

  static String _messageFor(Object error) {
    if (error is ServiceException) return error.message;
    return error.toString();
  }

  Future<void> _speakSentence(String sentence) async {
    if (!_ttsService.isSupported) return;
    await _ttsService.speak(
      sentence,
      language: _lookup?.explanation.learningLanguage,
    );
  }

  Widget _buildExplanation(BuildContext context) {
    final explanation = _lookup!.explanation;
    final theme = Theme.of(context);
    final colors = context.newWordsPalette;
    final body = theme.textTheme.bodyMedium!;
    final styleSheet = MarkdownStyleSheet.fromTheme(theme).copyWith(
      p: body,
      listBullet: body,
      a: body.copyWith(
        color: colors.accent,
        fontWeight: FontWeight.normal,
        decoration: TextDecoration.none,
      ),
      strong: body.copyWith(color: colors.accent, fontWeight: FontWeight.w800),
    );

    return TtsMarkdownWidget(
      explanation: explanation,
      onSpeak: _speakSentence,
      showTts: _ttsService.isSupported,
      styleSheet: styleSheet,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = context.newWordsPalette;
    final radii = context.newWordsRadii;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.82,
      ),
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.vertical(top: radii.dialog.topLeft),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.line,
                    borderRadius: radii.pill,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(l10n.lookupWordTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                widget.word,
                key: const Key('word_lookup_word'),
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: colors.accent,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              if (_state == _LookupSheetState.loading)
                const Center(
                  key: Key('word_lookup_loading'),
                  child: Padding(
                    padding: EdgeInsets.all(28),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_state == _LookupSheetState.error)
                Text(
                  _error ?? '',
                  key: const Key('word_lookup_error'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.danger,
                  ),
                )
              else
                _buildExplanation(context),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.closeButton),
                  ),
                  if (_state == _LookupSheetState.loaded ||
                      _state == _LookupSheetState.added) ...[
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed:
                          _state == _LookupSheetState.added || _adding
                              ? null
                              : _addWord,
                      child:
                          _adding
                              ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                              : Text(
                                _state == _LookupSheetState.added
                                    ? l10n.addedButton
                                    : l10n.addToMyWordsButton,
                              ),
                    ),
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
