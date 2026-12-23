import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:lazy_load_indexed_stack/lazy_load_indexed_stack.dart';
import 'package:provider/provider.dart';
import 'package:new_words/app_config.dart';
import 'package:new_words/dependency_injection.dart';
import 'package:new_words/entities/story.dart';
import 'package:new_words/features/add_word/presentation/add_word_dialog.dart';
import 'package:new_words/features/reporting/presentation/report_content_dialog.dart';
import 'package:new_words/features/practice/models/listening_item.dart';
import 'package:new_words/features/practice/presentation/listening_view.dart';
import 'package:new_words/features/practice/presentation/speaking_view.dart';
import 'package:new_words/features/practice/utils/listening_set_builder.dart';
import 'package:new_words/features/stories/controllers/story_audio_controller.dart';
import 'package:new_words/features/stories/utils/sentence_segmenter.dart';
import 'package:new_words/features/word_lookup/widgets/word_lookup_sheet.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/stories_provider.dart';
import 'package:new_words/services/mic_permission_service.dart';
import 'package:new_words/services/content_report_service.dart';
import 'package:new_words/services/legal_link_launcher.dart';
import 'package:new_words/services/stt_service.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/utils/platform_info.dart';
import 'package:new_words/utils/learning_word_tokenizer.dart';
import 'package:new_words/utils/util.dart';

/// The three ways to work through one story, in the order they are offered.
enum PracticeMode { read, listen, speak }

class StoryDetailScreen extends StatefulWidget {
  final Story story;

  /// Injection seam for tests; production resolves the shared singleton.
  final TtsService? ttsService;

  /// Injection seams for tests, forwarded to the Speak mode; production
  /// resolves the shared singletons and reads the real platform.
  final SttService? sttService;
  final MicPermissionService? permissions;
  final PlatformInfo? platform;
  final LegalLinkLauncher? reportLauncher;

  const StoryDetailScreen({
    super.key,
    required this.story,
    this.ttsService,
    this.sttService,
    this.permissions,
    this.platform,
    this.reportLauncher,
  });

  @override
  State<StoryDetailScreen> createState() => _StoryDetailScreenState();
}

class _StoryDetailScreenState extends State<StoryDetailScreen> {
  /// One controller over one segmentation for all three modes: switching modes
  /// re-segments nothing and refetches nothing.
  late final StoryAudioController _audio;

  /// One exercise set, built from that same segmentation and shared by Listen
  /// and Speak, so both address the sentences the controller speaks.
  late final List<ListeningItem> _items;

  /// Lets the switch await the microphone actually closing before the incoming
  /// mode is allowed to speak.
  final GlobalKey<SpeakingViewState> _speakingKey =
      GlobalKey<SpeakingViewState>();

  /// Lets the switch tell Listen it is no longer visible: the lazy stack does
  /// not rebuild a child that stops being shown, so the leaving mode learns it
  /// from here rather than from its own `isActive`.
  final GlobalKey<ListeningViewState> _listeningKey =
      GlobalKey<ListeningViewState>();

  PracticeMode _mode = PracticeMode.read;

  /// One recognizer per sentence, shared by all spans of that sentence.
  final List<TapGestureRecognizer> _sentenceRecognizers = [];

  /// One recognizer per tappable word position. The story content is stable for
  /// the lifetime of this screen, so these can be safely reused across the
  /// playback-highlight rebuilds.
  final Map<String, TapGestureRecognizer> _wordRecognizers = {};

  @override
  void initState() {
    super.initState();

    _audio = StoryAudioController.forContent(
      ttsService: widget.ttsService ?? locator<TtsService>(),
      languageCode: widget.story.learningLanguage,
      content: widget.story.content,
    );
    _items = ListeningSetBuilder.build(
      languageCode: widget.story.learningLanguage,
      sentences: _audio.sentences,
    );
    for (var i = 0; i < _audio.sentences.length; i++) {
      final index = i;
      _sentenceRecognizers.add(
        TapGestureRecognizer()
          ..onTap =
              // Tapping a sentence honours auto-advance; the practice modes
              // never do, so a reference utterance cannot run on into the next
              // exercise's answer.
              () => _audio.playSentence(index, advance: _audio.autoAdvance),
      );
    }

    // Mark as read when screen opens (only if not already read)
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<StoriesProvider>(context, listen: false);
      final currentStory = getCurrentStory(provider);
      if (!currentStory.isRead) {
        provider.markAsReadIfNeeded(currentStory);
      }

      await _audio.prepare();
      if (!mounted) return;
      if (_audio.languageMissing) {
        _showAudioMessage(
          AppLocalizations.of(context)!.storyReadAloudLanguageMissing,
        );
      }
    });
  }

  @override
  void dispose() {
    // Stops playback on dispose and on route pop; the TtsService singleton is
    // shared with word detail, so the controller only stops it.
    _audio.dispose();
    for (final recognizer in _sentenceRecognizers) {
      recognizer.dispose();
    }
    for (final recognizer in _wordRecognizers.values) {
      recognizer.dispose();
    }
    super.dispose();
  }

  Future<void> _openWordLookup(String word) {
    return WordLookupSheet.show(context, word);
  }

  TapGestureRecognizer _wordRecognizer(String key, String word) {
    return _wordRecognizers.putIfAbsent(
      key,
      () => TapGestureRecognizer()..onTap = () => _openWordLookup(word),
    );
  }

  void _showAudioMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
    );
  }

  String _unavailableMessage(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    switch (_audio.unavailableReason) {
      case StoryAudioUnavailableReason.noVoices:
        return l10n.storyReadAloudNoVoices;
      case StoryAudioUnavailableReason.probeFailed:
        return l10n.audioPreparationFailed;
      case StoryAudioUnavailableReason.emptyStory:
        return l10n.storyReadAloudEmptyStory;
      case StoryAudioUnavailableReason.platformUnsupported:
      case null:
        return l10n.storyReadAloudUnsupported;
    }
  }

  // Get the current story from provider or fall back to widget.story
  Story getCurrentStory(StoriesProvider provider) {
    // Try to find updated story in provider's lists
    Story? updatedStory;

    // Check in my stories
    updatedStory =
        provider.myStories.where((s) => s.id == widget.story.id).firstOrNull;
    if (updatedStory != null) return updatedStory;

    // Check in story square
    updatedStory =
        provider.storySquare.where((s) => s.id == widget.story.id).firstOrNull;
    if (updatedStory != null) return updatedStory;

    // Check in favorites
    updatedStory =
        provider.favoriteStories
            .where((s) => s.id == widget.story.id)
            .firstOrNull;
    if (updatedStory != null) return updatedStory;

    // Fall back to original story
    return widget.story;
  }

  /// Switches the visible practice mode.
  ///
  /// Order matters and is the whole point of doing this here: the microphone
  /// closes first — awaited, so nothing is still listening — then the reference
  /// stops, and only then does the incoming mode mount and get to speak.
  Future<void> _selectMode(PracticeMode mode) async {
    if (mode == _mode) return;

    _listeningKey.currentState?.releasePlayback();
    await _speakingKey.currentState?.releaseRecognition();
    if (!mounted) return;
    await _audio.stop();
    if (!mounted) return;

    setState(() => _mode = mode);
    _announceMode(mode);
  }

  /// Tells a screen reader which mode is now showing; the switcher itself is a
  /// set of buttons, so nothing else announces the change.
  void _announceMode(PracticeMode mode) {
    final l10n = AppLocalizations.of(context)!;
    SemanticsService.sendAnnouncement(
      View.of(context),
      l10n.practiceModeChanged(_modeLabel(l10n, mode)),
      Directionality.of(context),
    );
  }

  static String _modeLabel(AppLocalizations l10n, PracticeMode mode) {
    switch (mode) {
      case PracticeMode.read:
        return l10n.practiceModeRead;
      case PracticeMode.listen:
        return l10n.practiceModeListen;
      case PracticeMode.speak:
        return l10n.practiceModeSpeak;
    }
  }

  /// The Read | Listen | Speak switcher under the AppBar.
  Widget _buildModeSwitcher(AppLocalizations l10n) {
    final colors = context.newWordsPalette;
    final radii = context.newWordsRadii;
    final segmentStyle = ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith<Color?>(
        (states) =>
            states.contains(WidgetState.selected)
                ? colors.surface
                : Colors.transparent,
      ),
      foregroundColor: WidgetStateProperty.resolveWith<Color?>(
        (states) =>
            states.contains(WidgetState.selected)
                ? colors.accent
                : colors.muted,
      ),
      overlayColor: WidgetStatePropertyAll(colors.accentSoft),
      side: const WidgetStatePropertyAll(BorderSide.none),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: radii.pill),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      elevation: WidgetStateProperty.resolveWith<double?>(
        (states) => states.contains(WidgetState.selected) ? 2 : 0,
      ),
      shadowColor: WidgetStatePropertyAll(colors.cardShadow),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.tagBackground,
          borderRadius: radii.pill,
          border: Border.all(color: colors.line),
        ),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: SegmentedButton<PracticeMode>(
            style: segmentStyle,
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: PracticeMode.read,
                icon: const Icon(Icons.menu_book),
                label: Text(l10n.practiceModeRead),
                tooltip: l10n.practiceModeRead,
              ),
              ButtonSegment(
                value: PracticeMode.listen,
                icon: const Icon(Icons.headphones),
                label: Text(l10n.practiceModeListen),
                tooltip: l10n.listeningTooltip,
              ),
              ButtonSegment(
                value: PracticeMode.speak,
                icon: const Icon(Icons.mic),
                label: Text(l10n.practiceModeSpeak),
                tooltip: l10n.speakingTooltip,
              ),
            ],
            selected: {_mode},
            onSelectionChanged: (selection) => _selectMode(selection.first),
          ),
        ),
      ),
    );
  }

  void _toggleFavorite() {
    final provider = Provider.of<StoriesProvider>(context, listen: false);
    final story = getCurrentStory(provider);
    provider.toggleFavorite(story);
  }

  void _shareStory() {
    final provider = Provider.of<StoriesProvider>(context, listen: false);
    final story = getCurrentStory(provider);
    final l10n = AppLocalizations.of(context)!;
    final shareText =
        '${story.content}\n\n${l10n.vocabularySharePrefix} ${story.storyWords}';

    // Copy to clipboard
    Clipboard.setData(ClipboardData(text: shareText));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.storyCopiedToClipboard),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _regenerateStory() async {
    final colors = context.newWordsPalette;
    final provider = Provider.of<StoriesProvider>(context, listen: false);
    final story = getCurrentStory(provider);
    final localizations = AppLocalizations.of(context)!;

    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(localizations.regenerateStoryTitle),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(localizations.regenerateStoryDescription),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children:
                      story.vocabularyWords
                          .map(
                            (word) => Chip(
                              label: Text(word),
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            ),
                          )
                          .toList(),
                ),
                const SizedBox(height: 12),
                Text(localizations.regenerateStoryWarning),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(localizations.cancelButton),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(localizations.regenerateButton),
              ),
            ],
          ),
    );

    if (confirmed == true && mounted) {
      try {
        final newStories = await provider.regenerateStoriesFromExisting(story);

        if (newStories != null && newStories.isNotEmpty && mounted) {
          // Navigate to the first newly generated story
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => StoryDetailScreen(story: newStories.first),
            ),
          );

          // Show success message without View action since we're already viewing
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                localizations.newStoriesGenerated(newStories.length),
              ),
              backgroundColor: colors.accent,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${localizations.failedToRegenerateStories} '
                '${provider.generateError ?? e.toString()}',
              ),
              backgroundColor: colors.danger,
            ),
          );
        }
      }
    }
  }

  /// Renders the story as one flowing paragraph of per-sentence span groups.
  ///
  /// `SelectableText.rich` does not dispatch span recognizers, so the content
  /// is a `SelectionArea` + `Text.rich`. Learning-language word spans open the
  /// lookup sheet; the sentence recognizer remains on separators and
  /// punctuation so playback controls, highlighting, and selection stay
  /// available. A word glyph intentionally no longer starts sentence playback.
  Widget _buildStoryContent(ThemeData theme) {
    final sentences = _audio.sentences;
    if (sentences.isEmpty) {
      return SelectionArea(
        child: Text.rich(
          TextSpan(
            children: _buildTokenSpans(
              widget.story.content,
              theme.textTheme.bodyLarge?.copyWith(height: 1.6),
              sentenceRecognizer: null,
              keyPrefix: 'empty',
            ),
          ),
        ),
      );
    }

    return ListenableBuilder(
      listenable: _audio,
      builder: (context, _) {
        final spans = <InlineSpan>[];
        for (var i = 0; i < sentences.length; i++) {
          spans.addAll(
            _buildSentenceSpans(
              sentences[i],
              theme,
              sentenceIndex: i,
              recognizer: _sentenceRecognizers[i],
              highlighted: _audio.currentIndex == i,
            ),
          );
        }
        return SelectionArea(child: Text.rich(TextSpan(children: spans)));
      },
    );
  }

  /// Builds the spans of a single sentence, applying the existing
  /// **bold** / __underline__ markdown styling within that sentence.
  List<InlineSpan> _buildSentenceSpans(
    SentenceSpan sentence,
    ThemeData theme, {
    required int sentenceIndex,
    required TapGestureRecognizer recognizer,
    required bool highlighted,
  }) {
    final content = sentence.raw;
    final colors = theme.newWordsPalette;
    final highlight = highlighted ? colors.accentSoft : null;

    final plainStyle = theme.textTheme.bodyLarge?.copyWith(
      height: 1.6,
      backgroundColor: highlight,
    );
    final boldStyle = theme.textTheme.bodyLarge?.copyWith(
      fontWeight: FontWeight.bold,
      color: colors.accent,
      height: 1.6,
      backgroundColor: highlight,
    );
    final underlineStyle = theme.textTheme.bodyLarge?.copyWith(
      decoration: TextDecoration.underline,
      decorationColor: colors.accent,
      color: colors.accent,
      height: 1.6,
      backgroundColor: highlight,
    );

    final List<InlineSpan> spans = [];
    int lastEnd = 0;

    // Parse content for both **bold** and __underline__ markdown
    final RegExp combinedRegex = RegExp(r'(\*\*(.+?)\*\*)|(__(.+?)__)');
    final matches = combinedRegex.allMatches(content);

    for (final match in matches) {
      // Add regular text before the match
      if (match.start > lastEnd) {
        spans.addAll(
          _buildTokenSpans(
            content.substring(lastEnd, match.start),
            plainStyle,
            sentenceRecognizer: recognizer,
            keyPrefix: '$sentenceIndex:$lastEnd',
          ),
        );
      }

      // Determine if it's bold or underline and add styled text
      if (match.group(1) != null) {
        // **bold** syntax
        final text = match.group(2) ?? '';
        spans.addAll(
          _buildTokenSpans(
            text,
            boldStyle,
            sentenceRecognizer: recognizer,
            keyPrefix: '$sentenceIndex:${match.start}',
          ),
        );
      } else if (match.group(3) != null) {
        // __underline__ syntax
        final text = match.group(4) ?? '';
        spans.addAll(
          _buildTokenSpans(
            text,
            underlineStyle,
            sentenceRecognizer: recognizer,
            keyPrefix: '$sentenceIndex:${match.start}',
          ),
        );
      }

      lastEnd = match.end;
    }

    // Add remaining text after the last match
    if (lastEnd < content.length) {
      spans.addAll(
        _buildTokenSpans(
          content.substring(lastEnd),
          plainStyle,
          sentenceRecognizer: recognizer,
          keyPrefix: '$sentenceIndex:$lastEnd',
        ),
      );
    }

    return spans;
  }

  List<InlineSpan> _buildTokenSpans(
    String text,
    TextStyle? style, {
    required TapGestureRecognizer? sentenceRecognizer,
    required String keyPrefix,
  }) {
    final tokens = LearningWordTokenizer.tokenize(text);
    if (tokens.isEmpty) {
      return [
        TextSpan(text: text, style: style, recognizer: sentenceRecognizer),
      ];
    }

    final supportsWordLinks = LearningWordTokenizer.supportsWordLinks(
      widget.story.learningLanguage,
    );
    final spans = <InlineSpan>[];
    var lastEnd = 0;
    for (final token in tokens) {
      if (token.start > lastEnd) {
        spans.add(
          TextSpan(
            text: text.substring(lastEnd, token.start),
            style: style,
            recognizer: sentenceRecognizer,
          ),
        );
      }
      spans.add(
        TextSpan(
          text: token.text,
          style: style,
          recognizer:
              supportsWordLinks
                  ? _wordRecognizer('$keyPrefix:${token.start}', token.text)
                  : sentenceRecognizer,
        ),
      );
      lastEnd = token.end;
    }
    if (lastEnd < text.length) {
      spans.add(
        TextSpan(
          text: text.substring(lastEnd),
          style: style,
          recognizer: sentenceRecognizer,
        ),
      );
    }
    return spans;
  }

  /// Sticky player bar: play/pause, stop and playback rate.
  Widget _buildPlayerBar(ThemeData theme) {
    final l10n = AppLocalizations.of(context)!;
    final colors = theme.newWordsPalette;
    final radii = theme.newWordsRadii;

    return ListenableBuilder(
      listenable: _audio,
      builder: (context, _) {
        final available = _audio.isAvailable;
        final unavailableMessage = _unavailableMessage(context);
        final playing = _audio.isPlaying;
        final toggleStyle = ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
            if (states.contains(WidgetState.disabled)) {
              return colors.muted.withValues(alpha: 0.45);
            }
            return states.contains(WidgetState.selected)
                ? colors.accent
                : colors.muted;
          }),
          backgroundColor: WidgetStateProperty.resolveWith<Color?>(
            (states) =>
                states.contains(WidgetState.selected)
                    ? colors.accentSoft
                    : Colors.transparent,
          ),
          overlayColor: WidgetStatePropertyAll(colors.accentSoft),
          shape: const WidgetStatePropertyAll(CircleBorder()),
          padding: const WidgetStatePropertyAll(EdgeInsets.all(10)),
        );
        final playStyle = ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(colors.surface),
          backgroundColor: WidgetStatePropertyAll(colors.accent),
          overlayColor: WidgetStatePropertyAll(colors.accentSoft),
          shape: const WidgetStatePropertyAll(CircleBorder()),
          padding: const WidgetStatePropertyAll(EdgeInsets.all(10)),
        );

        return Material(
          color: colors.surface,
          elevation: 0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.line)),
              boxShadow: [
                BoxShadow(
                  color: colors.cardShadow,
                  offset: const Offset(0, -2),
                  blurRadius: 14,
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    Semantics(
                      button: true,
                      label:
                          playing
                              ? l10n.storyPausePlayback
                              : l10n.storyReadAloud,
                      child: IconButton(
                        style: playStyle,
                        icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                        tooltip:
                            available
                                ? (playing
                                    ? l10n.storyPausePlayback
                                    : l10n.storyReadAloud)
                                : unavailableMessage,
                        onPressed:
                            available
                                ? () => playing ? _audio.pause() : _audio.play()
                                : () => _showAudioMessage(unavailableMessage),
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: l10n.storyStopPlayback,
                      child: IconButton(
                        style: toggleStyle,
                        icon: const Icon(Icons.stop),
                        tooltip:
                            available
                                ? l10n.storyStopPlayback
                                : unavailableMessage,
                        onPressed:
                            available && _audio.state != StoryPlaybackState.idle
                                ? _audio.stop
                                : null,
                      ),
                    ),
                    Semantics(
                      button: true,
                      toggled: _audio.repeatCount > 1,
                      label: l10n.storyAutoRepeat,
                      child: IconButton(
                        style: toggleStyle,
                        icon: const Icon(Icons.repeat_one),
                        isSelected: _audio.repeatCount > 1,
                        tooltip:
                            available
                                ? l10n.storyAutoRepeat
                                : unavailableMessage,
                        onPressed:
                            available
                                ? () => _audio.setRepeatCount(
                                  _audio.repeatCount > 1 ? 1 : 2,
                                )
                                : null,
                      ),
                    ),
                    Semantics(
                      button: true,
                      toggled: _audio.autoAdvance,
                      label: l10n.storyAutoAdvance,
                      child: IconButton(
                        style: toggleStyle,
                        icon: const Icon(Icons.playlist_play),
                        isSelected: _audio.autoAdvance,
                        tooltip:
                            available
                                ? l10n.storyAutoAdvance
                                : unavailableMessage,
                        onPressed:
                            available
                                ? () =>
                                    _audio.setAutoAdvance(!_audio.autoAdvance)
                                : null,
                      ),
                    ),
                    const Spacer(),
                    PopupMenuButton<double>(
                      tooltip:
                          available
                              ? l10n.storyPlaybackSpeed
                              : unavailableMessage,
                      enabled: available,
                      initialValue: _audio.rate,
                      onSelected: _audio.setRate,
                      itemBuilder:
                          (context) =>
                              StoryAudioController.rateOptions
                                  .map(
                                    (rate) => PopupMenuItem<double>(
                                      value: rate,
                                      child: Text(_formatRate(rate)),
                                    ),
                                  )
                                  .toList(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.accentSoft,
                            borderRadius: radii.pill,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.speed,
                                  size: 20,
                                  color: colors.accent,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _formatRate(_audio.rate),
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colors.accent,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  static String _formatRate(double rate) =>
      '${rate.toStringAsFixed(rate == rate.roundToDouble() ? 1 : 2)}x';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.newWordsPalette;

    return Consumer<StoriesProvider>(
      builder: (context, provider, child) {
        final story = getCurrentStory(provider);

        final l10n = AppLocalizations.of(context)!;

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.storyTitle),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(56),
              child: _buildModeSwitcher(l10n),
            ),
            actions: [
              // Lives in the app bar rather than a FAB so it never covers the
              // practice controls or the answer field when the keyboard is up.
              IconButton(
                icon: const Icon(Icons.add),
                style: IconButton.styleFrom(foregroundColor: colors.muted),
                onPressed: () => AddWordDialog.show(context),
                tooltip: l10n.addNewWordTooltip,
              ),
              IconButton(
                icon: Icon(
                  story.isFavorited ? Icons.favorite : Icons.favorite_border,
                  color: story.isFavorited ? colors.danger : colors.muted,
                ),
                style: IconButton.styleFrom(foregroundColor: colors.muted),
                onPressed: _toggleFavorite,
                tooltip:
                    story.isFavorited
                        ? l10n.removeFromFavorites
                        : l10n.addToFavorites,
              ),
              IconButton(
                icon: const Icon(Icons.share),
                style: IconButton.styleFrom(foregroundColor: colors.muted),
                onPressed: _shareStory,
                tooltip: l10n.shareStoryTooltip,
              ),
              ReportContentButton(
                content: ReportableContent.story(story),
                launcher: widget.reportLauncher,
              ),
              // Show regenerate button only in non-production environments
              if (!AppConfig.isProduction)
                Consumer<StoriesProvider>(
                  builder: (context, provider, child) {
                    return IconButton(
                      icon:
                          provider.isGenerating
                              ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                              : const Icon(Icons.refresh),
                      style: IconButton.styleFrom(
                        foregroundColor: colors.muted,
                      ),
                      onPressed:
                          provider.isGenerating ? null : _regenerateStory,
                      tooltip: l10n.regenerateWithSameWordsTooltip,
                    );
                  },
                ),
            ],
          ),
          body: LazyLoadIndexedStack(
            index: _mode.index,
            children: [
              _buildReadMode(theme, story),
              ListeningView(
                key: _listeningKey,
                story: story,
                audio: _audio,
                items: _items,
                isActive: _mode == PracticeMode.listen,
              ),
              SpeakingView(
                key: _speakingKey,
                story: story,
                audio: _audio,
                items: _items,
                isActive: _mode == PracticeMode.speak,
                sttService: widget.sttService,
                permissions: widget.permissions,
                platform: widget.platform ?? PlatformInfo.current,
              ),
            ],
          ),
          // Read owns the player bar: the practice modes carry their own
          // transport, and their reference playback must not be driveable from
          // underneath them.
          bottomNavigationBar:
              _mode == PracticeMode.read ? _buildPlayerBar(theme) : null,
        );
      },
    );
  }

  /// Read mode: the story itself, its vocabulary and its metadata.
  Widget _buildReadMode(ThemeData theme, Story story) {
    final l10n = AppLocalizations.of(context)!;
    final colors = theme.newWordsPalette;
    final radii = theme.extension<NewWordsRadii>() ?? NewWordsRadii.light;
    final metadataStyle = theme.textTheme.bodySmall?.copyWith(
      color: colors.muted,
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Vocabulary words section
          if (story.vocabularyWords.isNotEmpty) ...[
            Text(
              l10n.storyVocabularyWords,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  story.vocabularyWords.map((word) {
                    return GestureDetector(
                      onTap: () => _openWordLookup(word),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: colors.accentSoft,
                          borderRadius: radii.pill,
                        ),
                        child: Text(
                          word,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
            ),
            const SizedBox(height: 24),
          ],

          // Story content
          Text(
            l10n.storyTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),

          // Render selectable, sentence-aware content with markdown emphasis.
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: radii.card,
              border: Border.all(color: colors.line),
              boxShadow: [
                BoxShadow(
                  color: colors.cardShadow,
                  offset: const Offset(0, 2),
                  blurRadius: 14,
                ),
              ],
            ),
            child: _buildStoryContent(theme),
          ),

          const SizedBox(height: 32),

          // Story metadata (moved to bottom)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: story.isRead ? colors.accent : colors.warn,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      story.isRead ? l10n.readStatus : l10n.unreadStatus,
                      style: metadataStyle?.copyWith(
                        color: story.isRead ? colors.accent : colors.warn,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    if (story.favoriteCount > 0) ...[
                      Icon(Icons.favorite, size: 16, color: colors.muted),
                      const SizedBox(width: 4),
                      Text('${story.favoriteCount}', style: metadataStyle),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.schedule, size: 16, color: colors.muted),
                    const SizedBox(width: 4),
                    Text(
                      l10n.createdAt(
                        Util.formatUnixTimestampToLocalDate(
                          story.createdAt,
                          'MMM d, yyyy \'at\' h:mm a',
                        ),
                      ),
                      style: metadataStyle,
                    ),
                  ],
                ),
                if (story.firstReadAt != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.visibility, size: 16, color: colors.muted),
                      const SizedBox(width: 4),
                      Text(
                        l10n.readAt(
                          Util.formatUnixTimestampToLocalDate(
                            story.firstReadAt!,
                            'MMM d, yyyy \'at\' h:mm a',
                          ),
                        ),
                        style: metadataStyle,
                      ),
                    ],
                  ),
                ],
                if (story.providerModelName != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.smart_toy, size: 16, color: colors.muted),
                      const SizedBox(width: 4),
                      Text(
                        l10n.generatedBy(story.providerModelName!),
                        style: metadataStyle,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
