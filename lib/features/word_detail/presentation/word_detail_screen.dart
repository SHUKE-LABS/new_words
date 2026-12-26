import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:provider/provider.dart';
import 'package:new_words/common/widgets/hedgehog.dart';
import 'package:new_words/entities/review.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/add_word/widgets/add_word_fab.dart';
import 'package:new_words/entities/story.dart';
import 'package:new_words/features/practice/utils/practice_entry.dart';
import 'package:new_words/features/reporting/presentation/report_content_dialog.dart';
import 'package:new_words/features/stories/presentation/story_detail_screen.dart';
import 'package:new_words/providers/memories_provider.dart';
import 'package:new_words/providers/stories_provider.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/services/content_report_service.dart';
import 'package:new_words/services/legal_link_launcher.dart';
import 'package:new_words/features/word_detail/widgets/tts_markdown_builder.dart';
import 'package:new_words/features/word_lookup/widgets/word_lookup_sheet.dart';
import 'package:new_words/common/constants/api_constants.dart';
import 'package:new_words/common/constants/language_constants.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/dependency_injection.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/utils/error_text.dart';
import 'package:new_words/utils/platform_info.dart';
import 'package:new_words/utils/util.dart';
import 'package:new_words/utils/markdown_parser.dart';

/// Puts a [WordDetailScreen] in review mode: the explanation stays hidden until
/// the learner asks for it, and only then can the word be graded.
class WordReview {
  const WordReview({
    required this.position,
    required this.total,
    required this.onGrade,
  });

  final int position;
  final int total;

  /// Saves the grade and moves on. Returns false when it was not saved, so the
  /// learner can try again.
  final Future<bool> Function(ReviewGrade grade) onGrade;
}

class WordDetailScreen extends StatefulWidget {
  final WordExplanation wordExplanation;
  final LegalLinkLauncher? reportLauncher;
  final PlatformInfo platform;

  /// Null outside a review queue.
  final WordReview? review;

  const WordDetailScreen({
    super.key,
    required this.wordExplanation,
    this.reportLauncher,
    this.platform = PlatformInfo.current,
    this.review,
  });

  static const routeName = '/word-detail';

  @override
  State<WordDetailScreen> createState() => _WordDetailScreenState();
}

class _WordDetailScreenState extends State<WordDetailScreen> {
  /// Release speed, in logical pixels per second, that makes a horizontal drag
  /// a swipe. A slower or stopped drag changes nothing.
  static const double _minSwipeVelocity = 200;

  /// Height the centred add-word button takes at the bottom of the page: the
  /// button, its margin, and the same gap above it.
  static const double _fabClearance =
      AddWordFab.size + 2 * kFloatingActionButtonMargin;

  final ScrollController _scrollController = ScrollController();
  late WordExplanation _currentExplanation;
  final TtsService _ttsService = locator<TtsService>();

  // New state for multiple explanations
  List<WordExplanation> _allExplanations = [];
  int _selectedIndex = 0;
  bool _allModelsExhausted = false;
  int? _userDefaultExplanationId;

  /// Set while a story for this word is being looked up or generated, so the
  /// affordance cannot be tapped twice into two generations.
  bool _resolvingPractice = false;

  bool _revealed = false;
  bool _grading = false;
  bool _savingPreferred = false;

  bool get _showsExplanation => widget.review == null || _revealed;

  bool get _hasVersions => widget.review == null && _allExplanations.length > 1;

  bool get _isPreferred => _currentExplanation.id == _userDefaultExplanationId;

  @override
  void initState() {
    super.initState();
    _currentExplanation = widget.wordExplanation;
    _userDefaultExplanationId = widget.wordExplanation.id;

    // Initialize with current explanation - show immediately without blocking
    _allExplanations = [_currentExplanation];
    _selectedIndex = 0;

    // A review grades the word as it is in the queue, so it has no versions.
    if (widget.review != null) return;

    // Load other explanations asynchronously in background
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadExplanationsInBackground();
    });
  }

  Future<void> _loadExplanationsInBackground() async {
    // Check if wordCollectionId is valid (0 means old data before migration)
    if (_currentExplanation.wordCollectionId <= 0) {
      return;
    }

    try {
      final provider = Provider.of<VocabularyProvider>(context, listen: false);
      final response = await provider.loadExplanationsForWord(
        _currentExplanation,
      );

      if (!mounted) return;

      setState(() {
        _allExplanations = response.explanations;
        _userDefaultExplanationId = response.userDefaultExplanationId;

        // Always show user's default explanation when entering detail screen
        _selectedIndex = _allExplanations.indexWhere(
          (e) => e.id == _userDefaultExplanationId,
        );
        if (_selectedIndex == -1) _selectedIndex = 0;

        // Update to show default explanation
        if (_allExplanations.isNotEmpty) {
          _currentExplanation = _allExplanations[_selectedIndex];
        }
      });
    } catch (e) {
      // Graceful degradation: keep showing current explanation
      // No need to update UI - user can already see the content
    }
  }

  void _previousExplanation() => _stepExplanation(-1);

  void _nextExplanation() => _stepExplanation(1);

  /// Moves through the explanations in a loop, starting each at its top.
  void _stepExplanation(int step) {
    setState(() {
      _selectedIndex = (_selectedIndex + step) % _allExplanations.length;
      _currentExplanation = _allExplanations[_selectedIndex];
    });
    _scrollController.jumpTo(0);
  }

  void _handleSwipe(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity <= -_minSwipeVelocity) {
      _nextExplanation();
    } else if (velocity >= _minSwipeVelocity) {
      _previousExplanation();
    }
  }

  void _showPreferredMessage() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.defaultExplanationUpdated,
          ),
          backgroundColor: context.newWordsPalette.accent,
        ),
      );
  }

  Future<void> _setAsPreferred() async {
    if (_savingPreferred) return;
    _savingPreferred = true;

    final colors = context.newWordsPalette;
    // A swipe can change the current explanation before the request ends.
    final chosen = _currentExplanation;
    try {
      final provider = Provider.of<VocabularyProvider>(context, listen: false);
      final memories = Provider.of<MemoriesProvider?>(context, listen: false);
      await provider.switchExplanation(chosen.wordCollectionId, chosen.id);
      // The queue may hold this word under its previous explanation ID, which
      // the server no longer accepts for grading.
      memories?.loadDueReview();

      if (!mounted) return;

      setState(() => _userDefaultExplanationId = chosen.id);
      _showPreferredMessage();
    } catch (e) {
      if (!mounted) return;
      final localizations = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${localizations.failedToUpdateDefault}: '
            '${errorText(localizations, e)}',
          ),
          backgroundColor: colors.danger,
        ),
      );
    } finally {
      _savingPreferred = false;
    }
  }

  bool get _canRefresh {
    // Only disable refresh when backend says all models are exhausted
    return !_allModelsExhausted;
  }

  Future<void> _refreshExplanation() async {
    final provider = Provider.of<VocabularyProvider>(context, listen: false);
    final colors = context.newWordsPalette;

    final result = await provider.refreshExplanation(_currentExplanation);

    if (!mounted) return;

    if (result.isSuccess) {
      if (result.wasUpdated && result.updatedExplanation != null) {
        final newExplanation = result.updatedExplanation!;

        // Reset exhausted flag - successful refresh means there was an available model
        setState(() {
          _allModelsExhausted = false;
        });

        // Reload all explanations to include the new one
        await _loadExplanationsInBackground();
        if (!mounted) return;

        // Switch to the newly generated explanation
        final newIndex = _allExplanations.indexWhere(
          (e) => e.id == newExplanation.id,
        );
        if (newIndex != -1) {
          setState(() {
            _selectedIndex = newIndex;
            _currentExplanation = _allExplanations[newIndex];
          });
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.newExplanationGenerated,
            ),
            backgroundColor: colors.accent,
          ),
        );
      } else {
        final localizations = AppLocalizations.of(context)!;
        final reason = result.error;
        final modelsExhausted =
            reason is ServiceException &&
            reason.errorCode ==
                ApiConstants.explanationModelsExhaustedErrorCode;
        if (modelsExhausted) {
          setState(() => _allModelsExhausted = true);
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              modelsExhausted
                  ? localizations.allModelsExplainedWord
                  : errorText(localizations, reason),
            ),
            backgroundColor: colors.warn,
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            errorText(AppLocalizations.of(context)!, result.error),
          ),
          backgroundColor: colors.warn,
        ),
      );
    }
  }

  bool get _canSpeakWord =>
      _ttsService.isSupported &&
      !MarkdownParser.isKnownScriptMismatch(
        _currentExplanation.wordText,
        _currentExplanation.learningLanguage,
      );

  Future<void> _speakWord() async {
    if (!_canSpeakWord) return;
    await _speakText(_currentExplanation.wordText);
  }

  Future<void> _speakSentence(String sentence) {
    return _speakText(sentence);
  }

  Future<void> _speakText(String text) async {
    if (!_ttsService.isSupported) return;

    final languageCode = _currentExplanation.learningLanguage;
    final availability = await _ttsService.checkVoiceAvailability(languageCode);
    if (!mounted) return;

    final localizations = AppLocalizations.of(context)!;
    switch (availability) {
      case TtsVoiceAvailability.available:
        return _ttsService.speak(text, language: languageCode);
      case TtsVoiceAvailability.queryFailed:
        _showTtsMessage(localizations.ttsVoiceQueryFailed);
        return;
      case TtsVoiceAvailability.missing:
        return _recoverMissingVoice(languageCode, localizations);
    }
  }

  Future<void> _recoverMissingVoice(
    String languageCode,
    AppLocalizations localizations,
  ) async {
    final languageName = _languageName(languageCode, localizations);
    if (widget.platform.isAndroid) {
      final installRequested = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text(localizations.ttsVoiceMissingTitle),
            content: Text(localizations.ttsVoiceMissingMessage(languageName)),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(localizations.cancelButton),
              ),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(localizations.ttsVoiceInstallButton),
              ),
            ],
          );
        },
      );
      if (!mounted || installRequested != true) return;

      final opened = await _ttsService.launchTtsDataInstaller();
      if (!opened && mounted) {
        _showTtsMessage(localizations.ttsVoiceInstallFailed(languageName));
      }
      return;
    }

    final guidance = widget.platform.isIOS
        ? localizations.ttsVoiceIosInstructions(languageName)
        : localizations.ttsVoiceManualInstructions(languageName);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(localizations.ttsVoiceMissingTitle),
          content: Text(guidance),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(localizations.cancelButton),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(localizations.okButton),
            ),
          ],
        );
      },
    );
  }

  String _languageName(String languageCode, AppLocalizations localizations) {
    final normalized = languageCode.trim().replaceAll('_', '-').toLowerCase();
    if (normalized.isEmpty) return localizations.learningLanguage;

    for (final language in LanguageConstants.supportedLanguages) {
      final candidate = language.code.replaceAll('_', '-').toLowerCase();
      if (candidate == normalized) {
        return language.name;
      }
    }

    for (final language in LanguageConstants.supportedLanguages) {
      final candidate = language.code.replaceAll('_', '-').toLowerCase();
      if (candidate.split('-').first == normalized.split('-').first) {
        return language.name;
      }
    }
    return languageCode;
  }

  void _showTtsMessage(String message) {
    Util.showError(ScaffoldMessenger.of(context), message);
  }

  Future<void> _openWordLookup(String word) {
    return WordLookupSheet.show(context, word);
  }

  @override
  void dispose() {
    _ttsService.stop();
    _scrollController.dispose();
    super.dispose();
  }

  /// Opens practice for this word: an existing story that uses it, or a story
  /// generated from it when the user has none.
  Future<void> _practiseWord() async {
    if (_resolvingPractice) return;

    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final stories = Provider.of<StoriesProvider>(context, listen: false);
    final word = _currentExplanation.wordText;

    setState(() => _resolvingPractice = true);
    Story? story;
    try {
      story = await PracticeEntry.resolveStory(stories, word);
    } finally {
      if (mounted) setState(() => _resolvingPractice = false);
    }
    if (!mounted) return;

    if (story != null) {
      _openPractice(story);
      return;
    }

    final confirmed = await _confirmGeneration(l10n, word);
    if (confirmed != true || !mounted) return;

    messenger.showSnackBar(
      SnackBar(content: Text(l10n.practiceWordGenerating)),
    );

    setState(() => _resolvingPractice = true);
    List<Story>? generated;
    try {
      generated = await stories.generateStories(customWords: [word]);
    } finally {
      if (mounted) setState(() => _resolvingPractice = false);
    }
    if (!mounted) return;

    // The "generating" notice has served its purpose: leave it up and it either
    // buries the failure behind its own four seconds or follows the user into
    // the story.
    messenger.hideCurrentSnackBar();

    if (generated == null || generated.isEmpty) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            stories.generateError == null
                ? l10n.practiceWordGenerateFailed
                : errorText(l10n, stories.generateError),
          ),
        ),
      );
      return;
    }
    _openPractice(generated.first);
  }

  Future<bool?> _confirmGeneration(AppLocalizations l10n, String word) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.practiceWordNoStoryTitle),
        content: Text(l10n.practiceWordNoStoryMessage(word)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.generateButton),
          ),
        ],
      ),
    );
  }

  void _openPractice(Story story) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => StoryDetailScreen(story: story)),
    );
  }

  Future<void> _submitGrade(ReviewGrade grade) async {
    if (_grading) return;
    setState(() => _grading = true);
    final saved = await widget.review!.onGrade(grade);
    // Once saved, this card is on its way out: keep it from grading again.
    if (mounted && !saved) setState(() => _grading = false);
  }

  Widget _buildGradeButtons() {
    final localizations = AppLocalizations.of(context)!;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed:
                    _grading ? null : () => _submitGrade(ReviewGrade.again),
                child: Text(localizations.reviewGradeAgain),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed:
                    _grading ? null : () => _submitGrade(ReviewGrade.gotIt),
                child: Text(localizations.reviewGradeGotIt),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Familiarity dots and "Seen N×", or null when there is nothing to show.
  ///
  /// Reads the word this screen was opened with: the explanations loaded later
  /// do not carry the review state.
  Widget? _buildReviewState(ThemeData theme, NewWordsColors colors) {
    if (widget.review != null) return null;
    final reviewsAvailable =
        Provider.of<MemoriesProvider?>(context)?.dueReview != null;
    final level = widget.wordExplanation.reviewLevel;
    final seenCount = widget.wordExplanation.seenCount;
    if (!reviewsAvailable || level == null || seenCount == null) return null;

    final localizations = AppLocalizations.of(context)!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          localizations.wordSeenCount(seenCount),
          style: theme.textTheme.bodySmall?.copyWith(color: colors.muted),
        ),
        Semantics(
          label: localizations.wordFamiliarity(level),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var dot = 1; dot <= 5; dot++)
                Container(
                  key: Key('familiarity_dot_$dot'),
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(left: 4),
                  decoration: BoxDecoration(
                    color: dot <= level ? colors.accent : colors.line,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreferredButton(NewWordsColors colors) {
    final localizations = AppLocalizations.of(context)!;
    return IconButton(
      icon: Icon(
        _isPreferred ? Icons.favorite : Icons.favorite_border,
        color: _isPreferred ? colors.danger : colors.muted,
      ),
      onPressed: _isPreferred ? _showPreferredMessage : _setAsPreferred,
      tooltip: _isPreferred
          ? localizations.preferred
          : localizations.setAsPreferred,
    );
  }

  Widget _buildVersionNavigator(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 0),
      child: Row(
        key: const Key('word_detail_version_navigator'),
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: _previousExplanation,
          ),
          Text(
            '${_selectedIndex + 1}/${_allExplanations.length}',
            style: theme.textTheme.labelSmall,
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: _nextExplanation,
          ),
        ],
      ),
    );
  }

  MarkdownStyleSheet _buildExplanationStyle(
    ThemeData theme,
    NewWordsColors colors,
  ) {
    final body = theme.textTheme.bodyMedium!;
    return MarkdownStyleSheet.fromTheme(theme).copyWith(
      p: body,
      listBullet: body,
      a: TextStyle(color: colors.accent, decoration: TextDecoration.none),
      strong: body.copyWith(color: colors.accent, fontWeight: FontWeight.w800),
    );
  }

  Widget _buildWordCard(ThemeData theme, NewWordsColors colors) {
    final cardRadius = theme.newWordsRadii.dialog;
    final explanationStyle = _buildExplanationStyle(theme, colors);
    final reviewState = _buildReviewState(theme, colors);
    final wordStyle = theme.textTheme.headlineSmall?.copyWith(
      fontSize: 28,
      fontWeight: FontWeight.w800,
      height: 1.1,
    );

    return Container(
      key: const Key('word_detail_card'),
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: cardRadius,
        boxShadow: [
          BoxShadow(color: colors.line, offset: const Offset(0, 3)),
          BoxShadow(
            color: colors.ink.withValues(alpha: 0.08),
            offset: const Offset(0, 14),
            blurRadius: 28,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: cardRadius,
        child: CustomPaint(
          painter: _DottedPatternPainter(colors.line),
          child: Stack(
            children: [
              const Positioned(
                top: 8,
                right: 10,
                child: Hedgehog(pose: HedgehogPose.idle, size: 56),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 22, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 56),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              _currentExplanation.wordText,
                              key: const Key('word_detail_card_word'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: wordStyle,
                            ),
                          ),
                          if (_canSpeakWord)
                            IconButton(
                              icon: const Icon(Icons.volume_up),
                              onPressed: _speakWord,
                              tooltip: AppLocalizations.of(
                                context,
                              )!.pronounceWord,
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 32,
                                minHeight: 32,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_showsExplanation) ...[
                      TtsMarkdownWidget(
                        explanation: _currentExplanation,
                        onSpeak: _speakSentence,
                        onWordTap: _openWordLookup,
                        showTts: _ttsService.isSupported,
                        styleSheet: explanationStyle,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${AppLocalizations.of(context)!.generatedByPrefix} ${_currentExplanation.providerModelName ?? AppLocalizations.of(context)!.unknownModel}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.muted,
                        ),
                      ),
                    ] else
                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          onPressed: () => setState(() => _revealed = true),
                          child: Text(
                            AppLocalizations.of(context)!.reviewShowExplanation,
                          ),
                        ),
                      ),
                    if (reviewState != null) ...[
                      const SizedBox(height: 12),
                      reviewState,
                    ],
                  ],
                ),
              ),
              // Lies over the text, not around it: selectable text claims
              // horizontal drags on Android before any ancestor can. Touch
              // only, so a mouse still selects text by dragging.
              if (_hasVersions)
                Positioned.fill(
                  child: GestureDetector(
                    key: const Key('word_detail_swipe_area'),
                    behavior: HitTestBehavior.translucent,
                    excludeFromSemantics: true,
                    supportedDevices: const {PointerDeviceKind.touch},
                    onHorizontalDragEnd: _handleSwipe,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.newWordsPalette;
    final review = widget.review;
    return Consumer<VocabularyProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          resizeToAvoidBottomInset: true,
          appBar: AppBar(
            title: Text(
              review == null
                  ? _currentExplanation.wordText
                  : AppLocalizations.of(
                    context,
                  )!.reviewProgress(review.position, review.total),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium,
            ),
            actions: [
              if (_hasVersions) _buildPreferredButton(colors),
              if (review == null)
                IconButton(
                  icon: _resolvingPractice
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.school),
                  onPressed: _resolvingPractice ? null : _practiseWord,
                  tooltip: _resolvingPractice
                      ? AppLocalizations.of(context)!.practiceWordSearching
                      : AppLocalizations.of(context)!.practiceWordTooltip,
                ),
              if (_showsExplanation)
                ReportContentButton(
                  content: ReportableContent.wordExplanation(
                    _currentExplanation,
                  ),
                  launcher: widget.reportLauncher,
                ),
              if (review != null)
                const SizedBox.shrink()
              else if (provider.isRefreshing)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else
                IconButton(
                  icon: const Icon(Icons.shuffle),
                  onPressed: _canRefresh ? _refreshExplanation : null,
                  tooltip: AppLocalizations.of(context)!.refreshButton,
                ),
              const SizedBox(width: 8),
            ],
          ),
          body: SingleChildScrollView(
            controller: _scrollController,
            padding: EdgeInsets.fromLTRB(
              16,
              8,
              16,
              review == null
                  ? _fabClearance + MediaQuery.viewPaddingOf(context).bottom
                  : 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _buildWordCard(theme, colors),
                if (_hasVersions) _buildVersionNavigator(theme),
              ],
            ),
          ),
          bottomNavigationBar:
              review != null && _revealed ? _buildGradeButtons() : null,
          floatingActionButton:
              review == null ? const AddWordFab(replacePage: true) : null,
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerFloat,
        );
      },
    );
  }
}

class _DottedPatternPainter extends CustomPainter {
  const _DottedPatternPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var y = 6.0; y < size.height; y += 12) {
      for (var x = 6.0; x < size.width; x += 12) {
        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DottedPatternPainter oldDelegate) =>
      oldDelegate.color != color;
}
