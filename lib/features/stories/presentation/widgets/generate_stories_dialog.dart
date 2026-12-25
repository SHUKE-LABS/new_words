import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:new_words/common/constants/app_constants.dart';
import 'package:new_words/common/widgets/hedgehog.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/stories_provider.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/utils/error_text.dart';

class GenerateStoriesDialog extends StatefulWidget {
  const GenerateStoriesDialog({super.key});

  @override
  State<GenerateStoriesDialog> createState() => _GenerateStoriesDialogState();
}

class _GenerateStoriesDialogState extends State<GenerateStoriesDialog> {
  /// The commas of Latin, Chinese, Japanese and Arabic keyboards, and line
  /// breaks. Not spaces: a custom word can be a phrase.
  static final RegExp _wordSeparator = RegExp(r'[,，、،\r\n]');

  final TextEditingController _wordsController = TextEditingController();
  bool _useCustomWords = false;
  String? _wordsError;

  @override
  void dispose() {
    _wordsController.dispose();
    super.dispose();
  }

  List<String> _parseCustomWords(String input) {
    return input
        .split(_wordSeparator)
        .map((word) => word.trim())
        .where((word) => word.isNotEmpty)
        .toList();
  }

  Future<void> _generateStories() async {
    final provider = Provider.of<StoriesProvider>(context, listen: false);
    final colors = context.newWordsPalette;
    final localizations = AppLocalizations.of(context)!;

    List<String>? customWords;
    if (_useCustomWords) {
      customWords = _parseCustomWords(_wordsController.text);
      final wordsError =
          customWords.isEmpty
              ? localizations.pleaseEnterAtLeastOneWord
              : customWords.length > AppConstants.maxCustomStoryWords
              ? localizations.tooManyCustomWords(
                AppConstants.maxCustomStoryWords,
              )
              : null;
      if (wordsError != null) {
        setState(() => _wordsError = wordsError);
        return;
      }
    }

    try {
      final newStories = await provider.generateStories(
        customWords: customWords,
      );

      if (!mounted) return;

      if (newStories != null && newStories.isNotEmpty) {
        final messenger = ScaffoldMessenger.of(context);
        Navigator.of(context).pop(newStories);
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              localizations.storiesGeneratedSuccessfully(newStories.length),
            ),
            backgroundColor: colors.accent,
          ),
        );
      } else if (provider.generateError != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${localizations.failedToGenerateStories} '
              '${errorText(localizations, provider.generateError)}',
            ),
            backgroundColor: colors.danger,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${localizations.failedToGenerateStories} '
              '${errorText(localizations, provider.generateError ?? e)}',
            ),
            backgroundColor: colors.danger,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.newWordsPalette;
    final radii = context.newWordsRadii;

    return Consumer<StoriesProvider>(
      builder: (context, provider, child) {
        final isGenerating = provider.isGenerating;
        final localizations = AppLocalizations.of(context)!;

        Widget buildSourceOption({
          required bool value,
          required String title,
          required String subtitle,
        }) {
          final selected = _useCustomWords == value;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: selected ? colors.accentSoft : colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: radii.input,
                side: BorderSide(color: selected ? colors.accent : colors.line),
              ),
              clipBehavior: Clip.antiAlias,
              child: RadioListTile<bool>(
                title: Text(title),
                subtitle: Text(subtitle),
                value: value,
                activeColor: colors.accent,
                enabled: !isGenerating,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
              ),
            ),
          );
        }

        return Dialog(
          backgroundColor: colors.surface,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(borderRadius: radii.dialog),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Hedgehog(pose: HedgehogPose.idle, size: 64),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              localizations.generateStoriesTitle,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              localizations.generateStoriesDescription,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  RadioGroup<bool>(
                    groupValue: _useCustomWords,
                    onChanged: (value) {
                      if (isGenerating || value == null) return;
                      setState(() {
                        _useCustomWords = value;
                      });
                    },
                    child: Column(
                      children: [
                        buildSourceOption(
                          value: false,
                          title: localizations.useRecentVocabularyTitle,
                          subtitle: localizations.useRecentVocabularySubtitle,
                        ),
                        buildSourceOption(
                          value: true,
                          title: localizations.customWordsTitle,
                          subtitle: localizations.customWordsSubtitle,
                        ),
                      ],
                    ),
                  ),
                  if (_useCustomWords) ...[
                    const SizedBox(height: 4),
                    TextField(
                      controller: _wordsController,
                      decoration: InputDecoration(
                        labelText: localizations.wordsCommaSeparatedLabel,
                        hintText: localizations.wordsHintText,
                        errorText: _wordsError,
                        errorMaxLines: 2,
                      ),
                      onChanged: (_) {
                        if (_wordsError != null) {
                          setState(() => _wordsError = null);
                        }
                      },
                      maxLines: 3,
                      enabled: !isGenerating,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      localizations.generateStoriesTip,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ],
                  if (provider.generateError != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors.danger.withValues(alpha: 0.1),
                        borderRadius: radii.input,
                        border: Border.all(
                          color: colors.danger.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        errorText(localizations, provider.generateError),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.danger,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed:
                            isGenerating
                                ? null
                                : () => Navigator.of(context).pop(),
                        child: Text(localizations.cancelButton),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: isGenerating ? null : _generateStories,
                        child:
                            isGenerating
                                ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(localizations.generatingText),
                                  ],
                                )
                                : Text(localizations.generateButton),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
