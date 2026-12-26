import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:new_words/apis/stories_api_v2.dart';
import 'package:new_words/entities/page_data.dart';
import 'package:new_words/entities/story.dart';
import 'package:new_words/features/add_word/widgets/add_word_fab.dart';
import 'package:new_words/features/practice/presentation/listening_view.dart';
import 'package:new_words/features/practice/presentation/speaking_view.dart';
import 'package:new_words/features/stories/presentation/story_detail_screen.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/stories_provider.dart';
import 'package:new_words/services/mic_permission_service.dart';
import 'package:new_words/services/stories_service_v2.dart';
import 'package:new_words/services/stt_service.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/utils/platform_info.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../mocks/mock_app_logger.dart';

/// A TTS service that never touches a platform channel, so the screen's wiring
/// can be driven off-device: what it was asked to speak, and in what order, is
/// what the assertions read.
class _FakeTtsService extends TtsService {
  _FakeTtsService({
    this.supported = true,
    this.availableLanguages = const ['en-US'],
    this.languageAvailable = true,
  });

  final bool supported;
  final List<String> availableLanguages;
  final bool languageAvailable;

  final List<String> spoken = [];
  int stopCount = 0;
  int pauseCount = 0;
  final List<double> rates = [];

  /// How many times the capability probe ran. One controller over one story
  /// means one probe, however often the mode changes.
  int languageProbes = 0;

  /// Playback, recognition and screen-reader events in the order they
  /// happened, shared with the STT spy and the announcement handler: what the
  /// switch has to guarantee is an order, not a set of counts.
  final List<String> ordering = [];

  /// Set to hold the current utterance open, so a test can observe the
  /// highlight while a sentence is "playing".
  bool hold = false;
  final List<Completer<TtsSpeakOutcome>> pending = [];

  @override
  bool get isSupported => supported;

  @override
  Future<void> init({String? language}) async {}

  /// Holds the capability probe open, so a test can switch modes while the
  /// host's `prepare()` is still in flight.
  Completer<List<String>>? holdLanguages;

  @override
  Future<List<String>> getLanguages() async {
    languageProbes++;
    final gate = holdLanguages;
    if (gate != null) return gate.future;
    return availableLanguages;
  }

  @override
  Future<bool> isLanguageAvailable(String languageCode) async =>
      languageAvailable;

  @override
  Future<void> setSpeechRateMultiplier(double multiplier) async {
    rates.add(multiplier);
  }

  @override
  Future<TtsSpeakOutcome> speakAndWait(String text, {String? language}) async {
    spoken.add(text);
    ordering.add('speak');
    if (!hold) return TtsSpeakOutcome.completed;
    final completer = Completer<TtsSpeakOutcome>();
    pending.add(completer);
    return completer.future;
  }

  @override
  Future<bool> pause() async {
    pauseCount++;
    return true;
  }

  /// Holds `stop()` open, so a test can observe what the caller does — or
  /// must not do — while the stop is still pending.
  Completer<void>? blockStop;

  @override
  Future<void> stop() async {
    stopCount++;
    ordering.add('tts.stop');
    final gate = blockStop;
    if (gate != null) await gate.future;
  }
}

/// Counts every microphone-facing call, so Read and Listen can be proven never
/// to make one, and behaves like a working recognizer once Speak is selected.
class _SpySttService extends SttService {
  _SpySttService({required super.logger, required this.ordering})
    : super(
        speech: SpeechToText.withMethodChannel(),
        platform: PlatformInfo.android,
      );

  final List<String> ordering;

  int initializeCount = 0;
  int attachCount = 0;
  int detachCount = 0;
  int cancelCount = 0;
  final List<String> listened = [];
  SttListener? listener;

  @override
  Future<SttInitResult> initialize() async {
    initializeCount++;
    return SttInitResult.ready;
  }

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<String?> resolveLocaleId(String languageCode) async => 'en_US';

  @override
  Future<SttStartResult> listen({required String localeId}) async {
    listened.add(localeId);
    ordering.add('listen');
    return SttStartResult.started;
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> cancel() async {
    cancelCount++;
    ordering.add('stt.cancel');
  }

  @override
  void attach(SttListener listener) {
    attachCount++;
    this.listener = listener;
  }

  @override
  void detach(SttListener listener) {
    if (this.listener != listener) return;
    detachCount++;
    this.listener = null;
    cancel();
  }
}

class _SpyStoriesService extends StoriesServiceV2 {
  _SpyStoriesService()
    : super(storiesApi: StoriesApiV2(Dio()), logger: MockAppLogger());

  int markAsReadCount = 0;
  bool failMarkAsRead = false;
  final List<int> favoriteToggleIds = [];
  List<Story> seededMyStories = [];

  @override
  Future<PageData<Story>> getMyStories(int pageNumber, int pageSize) async {
    return PageData<Story>(
      dataList: seededMyStories,
      totalCount: seededMyStories.length,
      pageIndex: pageNumber,
      pageSize: pageSize,
    );
  }

  @override
  Future<void> markAsReadIfNeeded(Story story) async {
    markAsReadCount++;
    if (failMarkAsRead) throw StateError('network error');
  }

  @override
  Future<void> toggleFavorite(int storyId) async {
    favoriteToggleIds.add(storyId);
  }
}

class _SpyPermissionService extends MicPermissionService {
  _SpyPermissionService({required super.sttService, required super.logger})
    : super(platform: PlatformInfo.android);

  int statusCount = 0;
  int requestCount = 0;

  @override
  Future<MicPermission> status() async {
    statusCount++;
    return MicPermission.granted;
  }

  @override
  Future<MicRequestOutcome> request() async {
    requestCount++;
    return MicRequestOutcome.granted;
  }
}

void main() {
  setUpAll(() {
    // AppConfig.isProduction reads dotenv, and the screen's app bar consults it.
    dotenv.testLoad(fileInput: 'API_BASE_URL=https://test.example.com\n');
  });

  // The story audio controller restores the remembered speech rate from
  // preferences on prepare(); give it a deterministic empty store.
  setUp(() => SharedPreferences.setMockInitialValues({}));

  late _FakeTtsService tts;
  late _SpySttService stt;
  late _SpyPermissionService permissions;
  late _SpyStoriesService storiesService;
  late StoriesProvider provider;
  final announcements = <String>[];

  Story storyWith(
    String content, {
    int? firstReadAt = 1700000000,
    int favoriteCount = 0,
    String? providerModelName,
    bool isFavorited = false,
    String storyWords = 'calm',
    String learningLanguage = 'en',
  }) => Story(
    id: 1,
    userId: 1,
    content: content,
    storyWords: storyWords,
    learningLanguage: learningLanguage,
    firstReadAt: firstReadAt,
    favoriteCount: favoriteCount,
    providerModelName: providerModelName,
    createdAt: 1700000000,
    isFavorited: isFavorited,
  );

  void register<T extends Object>(T service) {
    if (GetIt.I.isRegistered<T>()) {
      GetIt.I.unregister<T>();
    }
    GetIt.I.registerSingleton<T>(service);
  }

  setUp(() {
    tts = _FakeTtsService();
    register<TtsService>(tts);
    stt = _SpySttService(logger: MockAppLogger(), ordering: tts.ordering);
    permissions = _SpyPermissionService(
      sttService: stt,
      logger: MockAppLogger(),
    );
    register<SttService>(stt);
    register<MicPermissionService>(permissions);
    storiesService = _SpyStoriesService();
    provider = StoriesProvider(storiesService);
    announcements.clear();
  });

  tearDown(() {
    GetIt.I.unregister<TtsService>();
    GetIt.I.unregister<SttService>();
    GetIt.I.unregister<MicPermissionService>();
  });

  Future<void> pumpScreen(
    WidgetTester tester,
    Story story, {
    Locale? locale,
  }) async {
    // Screen-reader announcements go out on this channel; recording them in the
    // shared log is what lets a test assert what happened *before* one.
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<dynamic>(
      SystemChannels.accessibility,
      (message) async {
        tts.ordering.add('announce');
        final data = message is Map ? message['data'] : null;
        if (data is Map && data['message'] is String) {
          announcements.add(data['message'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<dynamic>(
            SystemChannels.accessibility,
            null,
          ),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<StoriesProvider>.value(
        value: provider,
        child: MaterialApp(
          theme: newWordsTheme(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: StoryDetailScreen(
            story: story,
            sttService: stt,
            permissions: permissions,
            platform: PlatformInfo.android,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// A switcher segment by its label. Scoped, because the story body carries
  /// its own "Read" — the read/unread status — and would otherwise match.
  Finder modeSegment(String label) => find.descendant(
    of: find.byType(SegmentedButton<PracticeMode>),
    matching: find.text(label),
  );

  /// Switches practice mode through the switcher, the way a user does.
  Future<void> selectMode(WidgetTester tester, String label) async {
    await tester.tap(modeSegment(label));
    await tester.pumpAndSettle();
  }

  /// Pumps a fixed number of frames. Used wherever a mode is still waiting on
  /// a probe: its spinner animates forever, so `pumpAndSettle` never returns.
  Future<void> pumpFrames(WidgetTester tester, [int frames = 4]) async {
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// Switches modes without settling, and pumps enough frames for the switch's
  /// own awaits to run.
  Future<void> selectModeWhileWaiting(WidgetTester tester, String label) async {
    await tester.tap(modeSegment(label));
    await pumpFrames(tester);
  }

  /// Sentence recognizers are shared by separators and punctuation. Word
  /// recognizers occur only once, so ignore those to exercise the preserved
  /// sentence-playback path without opening the lookup sheet.
  List<TapGestureRecognizer> recognizersInOrder(WidgetTester tester) {
    final text = tester.widget<Text>(
      find
          .descendant(
            of: find.byType(SelectionArea),
            matching: find.byType(Text),
          )
          .first,
    );
    final counts = <TapGestureRecognizer, int>{};
    void visit(InlineSpan span) {
      if (span is TextSpan) {
        final recognizer = span.recognizer;
        if (recognizer is TapGestureRecognizer) {
          counts.update(recognizer, (count) => count + 1, ifAbsent: () => 1);
        }
        for (final child in span.children ?? const <InlineSpan>[]) {
          visit(child);
        }
      }
    }

    visit(text.textSpan!);
    return counts.entries
        .where((entry) => entry.value > 1)
        .map((entry) => entry.key)
        .toList(growable: false);
  }

  group('StoryDetailScreen read-aloud', () {
    testWidgets('renders the player bar with play, stop and rate controls', (
      tester,
    ) async {
      await pumpScreen(tester, storyWith('She waited. Then it rained.'));

      expect(find.byIcon(Icons.play_arrow), findsOneWidget);
      expect(find.byIcon(Icons.stop), findsOneWidget);
      expect(find.byIcon(Icons.speed), findsOneWidget);
      expect(find.text('1.0x'), findsOneWidget);
    });

    testWidgets('play speaks every sentence in order', (tester) async {
      await pumpScreen(tester, storyWith('She waited. Then it rained.'));

      await tester.tap(find.byIcon(Icons.play_arrow));
      await tester.pumpAndSettle();

      expect(tts.spoken, ['She waited.', 'Then it rained.']);
    });

    testWidgets('tapping sentence punctuation plays that sentence, by index', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        storyWith('First one. Second **two**. Third three.'),
      );

      final recognizers = recognizersInOrder(tester);
      expect(
        recognizers.length,
        3,
        reason: 'one sentence recognizer per sentence, shared by separators',
      );

      // The middle sentence spans three TextSpans (plain, bold, plain); its
      // recognizer must still play sentence 1, not the span's ordinal.
      recognizers[1].onTap!();
      await tester.pumpAndSettle();

      expect(tts.spoken, ['Second two.']);
    });

    testWidgets(
      'the playing sentence is highlighted and cleared when it ends',
      (tester) async {
        tts.hold = true;
        await pumpScreen(tester, storyWith('She waited. Then it rained.'));

        await tester.tap(find.byIcon(Icons.play_arrow));
        await tester.pump();
        final colors =
            Theme.of(
              tester.element(find.byType(StoryDetailScreen)),
            ).newWordsPalette;

        Color? backgroundOf(String textValue) {
          final text = tester.widget<Text>(
            find
                .descendant(
                  of: find.byType(SelectionArea),
                  matching: find.byType(Text),
                )
                .first,
          );
          TextSpan? found;
          void visit(InlineSpan span) {
            if (found != null || span is! TextSpan) return;
            if (span.text == textValue) {
              found = span;
              return;
            }
            for (final child in span.children ?? const <InlineSpan>[]) {
              visit(child);
            }
          }

          visit(text.textSpan!);
          return found?.style?.backgroundColor;
        }

        expect(
          backgroundOf('She'),
          colors.accentSoft,
          reason: 'sentence 0 word spans use the accent-soft highlight',
        );
        expect(backgroundOf('Then'), isNull);

        // Finish sentence 0; the highlight moves on, then clears at the end.
        tts.pending.removeAt(0).complete(TtsSpeakOutcome.completed);
        await tester.pump();
        expect(backgroundOf('She'), isNull);
        expect(backgroundOf('Then'), colors.accentSoft);

        tts.pending.removeAt(0).complete(TtsSpeakOutcome.completed);
        await tester.pump();
        expect(backgroundOf('She'), isNull);
        expect(
          backgroundOf('Then'),
          isNull,
          reason: 'the highlight clears at the end',
        );
      },
    );

    testWidgets('pause and stop drive the service and the button icon', (
      tester,
    ) async {
      tts.hold = true;
      await pumpScreen(tester, storyWith('She waited. Then it rained.'));

      await tester.tap(find.byIcon(Icons.play_arrow));
      await tester.pump();
      expect(find.byIcon(Icons.pause), findsOneWidget);

      await tester.tap(find.byIcon(Icons.pause));
      await tester.pump();
      expect(tts.pauseCount, 1);
      expect(find.byIcon(Icons.play_arrow), findsOneWidget);

      await tester.tap(find.byIcon(Icons.stop));
      await tester.pump();
      expect(tts.stopCount, greaterThan(0));
    });

    testWidgets('highlight uses accent soft and accent for bold words', (
      tester,
    ) async {
      tts.hold = true;
      await pumpScreen(tester, storyWith('She **waited**. Then it rained.'));

      await tester.tap(find.byIcon(Icons.play_arrow));
      await tester.pump();

      final colors =
          Theme.of(
            tester.element(find.byType(StoryDetailScreen)),
          ).newWordsPalette;
      final storyText = tester.widget<Text>(
        find
            .descendant(
              of: find.byType(SelectionArea),
              matching: find.byType(Text),
            )
            .first,
      );
      final spans =
          (storyText.textSpan! as TextSpan).children!.whereType<TextSpan>();
      final boldSpan = spans.singleWhere((span) => span.text == 'waited');

      expect(boldSpan.style?.color, colors.accent);
      expect(boldSpan.style?.backgroundColor, colors.accentSoft);

      tts.pending.removeAt(0).complete(TtsSpeakOutcome.completed);
      await tester.pump();
      tts.pending.removeAt(0).complete(TtsSpeakOutcome.completed);
      await tester.pump();
    });

    testWidgets('stop is disabled while idle', (tester) async {
      await pumpScreen(tester, storyWith('She waited.'));

      final stop = tester.widget<IconButton>(
        find.ancestor(
          of: find.byIcon(Icons.stop),
          matching: find.byType(IconButton),
        ),
      );
      expect(stop.onPressed, isNull);
    });

    testWidgets(
      'an unsupported platform disables the controls and explains why',
      (tester) async {
        final unsupported = _FakeTtsService(supported: false);
        register<TtsService>(unsupported);
        await pumpScreen(tester, storyWith('She waited.'));

        final rate = tester.widget<PopupMenuButton<double>>(
          find.byType(PopupMenuButton<double>),
        );
        expect(rate.enabled, isFalse);

        // Play stays tappable so it can explain itself instead of doing nothing.
        await tester.tap(find.byIcon(Icons.play_arrow));
        await tester.pump();
        expect(unsupported.spoken, isEmpty);
        expect(
          find.text('Read aloud is not available on this device'),
          findsOneWidget,
        );
      },
    );

    testWidgets('a device with no voices reports that, not unsupported', (
      tester,
    ) async {
      final noVoices = _FakeTtsService(availableLanguages: const []);
      register<TtsService>(noVoices);
      await pumpScreen(tester, storyWith('She waited.'));

      await tester.tap(find.byIcon(Icons.play_arrow));
      await tester.pump();
      expect(noVoices.spoken, isEmpty);
      expect(
        find.text('No text-to-speech voice is installed on this device'),
        findsOneWidget,
      );
    });

    testWidgets('marks an unread story read with the current date on open', (
      tester,
    ) async {
      final unread = storyWith('She waited.', firstReadAt: null);
      storiesService.seededMyStories = [unread];
      await provider.fetchMyStories();

      await pumpScreen(tester, unread);

      expect(storiesService.markAsReadCount, 1);
      final readAt = provider.myStories.single.firstReadAt;
      expect(readAt, isNotNull);

      final now =
          DateTime.now().millisecondsSinceEpoch ~/
          Duration.millisecondsPerSecond;
      expect((now - readAt!).abs(), lessThanOrEqualTo(2));

      final expectedDate = DateFormat.yMMMd('en')
          .add_jm()
          .format(DateTime.fromMillisecondsSinceEpoch(readAt * 1000));
      final l10n = AppLocalizations.of(tester.element(find.byType(Scaffold)))!;
      expect(find.text(l10n.readAt(expectedDate)), findsOneWidget);
    });

    testWidgets('shows the dates in the interface language', (tester) async {
      await pumpScreen(
        tester,
        storyWith('She waited.', firstReadAt: 1700000000),
        locale: const Locale('zh'),
      );

      expect(find.textContaining(RegExp(r'2023年11月1[45]日 \d')), findsWidgets);
    });

    testWidgets('reverts the optimistic read when marking fails', (
      tester,
    ) async {
      final unread = storyWith('She waited.', firstReadAt: null);
      storiesService.failMarkAsRead = true;
      storiesService.seededMyStories = [unread];
      await provider.fetchMyStories();

      await pumpScreen(tester, unread);

      expect(storiesService.markAsReadCount, 1);
      expect(provider.myStories.single.firstReadAt, isNull);
      expect(find.text('Unread'), findsOneWidget);
    });

    testWidgets(
      'shows the localized message when the story language is missing',
      (tester) async {
        final missingLanguage = _FakeTtsService(languageAvailable: false);
        register<TtsService>(missingLanguage);

        await pumpScreen(tester, storyWith('She waited.'));

        final l10n =
            AppLocalizations.of(tester.element(find.byType(Scaffold)))!;
        expect(find.text(l10n.storyReadAloudLanguageMissing), findsOneWidget);
      },
    );

    testWidgets('leaving the screen stops playback without disposing the '
        'shared service', (tester) async {
      tts.hold = true;
      await pumpScreen(tester, storyWith('She waited. Then it rained.'));

      await tester.tap(find.byIcon(Icons.play_arrow));
      await tester.pump();
      final stopsBefore = tts.stopCount;

      // Replace the screen: State.dispose runs.
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      await tester.pumpAndSettle();

      expect(tts.stopCount, greaterThan(stopsBefore));
      expect(
        GetIt.I.isRegistered<TtsService>(),
        isTrue,
        reason: 'the singleton is shared with word detail and must survive',
      );
    });
  });

  const practiceStory =
      'She waited for a long time. Then it rained on the roof.';

  group('StoryDetailScreen mode switcher', () {
    testWidgets('offers Read, Listen and Speak, and shows the one selected', (
      tester,
    ) async {
      await pumpScreen(tester, storyWith(practiceStory));

      expect(modeSegment('Read'), findsOneWidget);
      expect(modeSegment('Listen'), findsOneWidget);
      expect(modeSegment('Speak'), findsOneWidget);
      // Read is the mode on arrival: its player bar is there, no exercise is.
      expect(find.byIcon(Icons.play_arrow), findsOneWidget);
      expect(find.byType(ListeningView), findsNothing);

      await selectMode(tester, 'Listen');
      expect(find.byType(ListeningView), findsOneWidget);
      expect(find.text('Listen and type the whole sentence'), findsOneWidget);

      await selectMode(tester, 'Speak');
      expect(find.byType(SpeakingView), findsOneWidget);
      expect(find.text('Record'), findsOneWidget);
    });

    testWidgets('the player bar belongs to Read alone', (tester) async {
      await pumpScreen(tester, storyWith(practiceStory));
      expect(find.byIcon(Icons.stop), findsOneWidget);

      await selectMode(tester, 'Listen');
      expect(find.byIcon(Icons.stop), findsNothing);

      await selectMode(tester, 'Read');
      expect(find.byIcon(Icons.stop), findsOneWidget);
    });

    testWidgets('Read to Listen to Speak and back re-uses one controller and '
        'one segmentation', (tester) async {
      await pumpScreen(tester, storyWith(practiceStory));

      await selectMode(tester, 'Listen');
      // Listen opens by speaking its first item.
      final firstPass = List.of(tts.spoken);
      expect(firstPass, ['She waited for a long time.']);
      expect(find.text('1 / 2'), findsOneWidget);

      await selectMode(tester, 'Speak');
      await selectMode(tester, 'Read');
      await selectMode(tester, 'Listen');

      // One probe for the whole round trip: no mode built a controller of its
      // own, so no mode re-segmented the story either.
      expect(tts.languageProbes, 1);
      // The exercise set survived the round trip rather than being rebuilt.
      expect(find.text('1 / 2'), findsOneWidget);

      tts.spoken.clear();
      await tester.tap(find.text('Replay'));
      await tester.pumpAndSettle();
      expect(tts.spoken, firstPass);
    });

    testWidgets('a switch stops playback before the next mode speaks', (
      tester,
    ) async {
      tts.hold = true;
      await pumpScreen(tester, storyWith(practiceStory));

      await tester.tap(find.byIcon(Icons.play_arrow));
      await tester.pump();
      expect(tts.spoken, ['She waited for a long time.']);

      // Release read-aloud's utterance so the awaited stop can settle.
      tts.hold = false;
      tts.ordering.clear();
      await selectMode(tester, 'Listen');

      final stopAt = tts.ordering.indexOf('tts.stop');
      final speakAt = tts.ordering.indexOf('speak');
      expect(stopAt, isNonNegative);
      expect(speakAt, isNonNegative);
      expect(
        stopAt,
        lessThan(speakAt),
        reason: 'the incoming mode may only speak into a stopped controller',
      );
    });

    testWidgets('leaving Speak closes the microphone before announcing the '
        'new mode', (tester) async {
      await pumpScreen(tester, storyWith(practiceStory));
      await selectMode(tester, 'Speak');

      tts.ordering.clear();
      await selectMode(tester, 'Read');

      // The announcement channel replies asynchronously, so the previous
      // switch's announcement can still land after the clear: this switch's own
      // events are the last of each kind.
      final cancelAt = tts.ordering.lastIndexOf('stt.cancel');
      final announceAt = tts.ordering.lastIndexOf('announce');
      expect(cancelAt, isNonNegative);
      expect(announceAt, isNonNegative);
      expect(
        cancelAt,
        lessThan(announceAt),
        reason: 'the mode is announced only once the microphone is closed',
      );
    });

    testWidgets('announces the localized name of the new mode', (tester) async {
      await pumpScreen(tester, storyWith(practiceStory));

      await selectMode(tester, 'Listen');

      final l10n = AppLocalizations.of(tester.element(find.byType(Scaffold)))!;
      expect(
        announcements,
        contains(l10n.practiceModeChanged(l10n.practiceModeListen)),
      );
    });

    testWidgets('Speak is mounted only when selected: Read and Listen never '
        'touch the microphone', (tester) async {
      await pumpScreen(tester, storyWith(practiceStory));

      await tester.tap(find.byIcon(Icons.play_arrow));
      await tester.pumpAndSettle();
      await selectMode(tester, 'Listen');

      expect(find.byType(SpeakingView), findsNothing);
      expect(stt.attachCount, 0);
      expect(stt.initializeCount, 0);
      expect(permissions.statusCount, 0);
      expect(permissions.requestCount, 0);

      // Selecting Speak is what first touches them.
      await selectMode(tester, 'Speak');
      expect(stt.attachCount, 1);
      expect(permissions.statusCount, 1);
    });

    testWidgets('leaving the screen stops audio and releases the microphone, '
        'Speak included', (tester) async {
      tts.hold = true;
      await pumpScreen(tester, storyWith(practiceStory));

      await tester.tap(find.byIcon(Icons.play_arrow));
      await tester.pump();
      tts.hold = false;
      await selectMode(tester, 'Speak');
      expect(stt.attachCount, 1);

      final stopsBefore = tts.stopCount;
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      await tester.pumpAndSettle();

      expect(tts.stopCount, greaterThan(stopsBefore));
      expect(stt.detachCount, 1);
      expect(stt.cancelCount, greaterThan(0));
      expect(stt.listener, isNull);
      expect(
        GetIt.I.isRegistered<TtsService>(),
        isTrue,
        reason: 'the singletons are shared and must survive the screen',
      );
    });

    testWidgets('leaving from Listen stops audio too', (tester) async {
      await pumpScreen(tester, storyWith(practiceStory));
      await selectMode(tester, 'Listen');
      final stopsBefore = tts.stopCount;

      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      await tester.pumpAndSettle();

      expect(tts.stopCount, greaterThan(stopsBefore));
    });

    testWidgets('a probe settling after the user left Listen speaks nothing', (
      tester,
    ) async {
      final gate = Completer<List<String>>();
      tts.holdLanguages = gate;
      await pumpScreen(tester, storyWith(practiceStory));

      await selectModeWhileWaiting(tester, 'Listen');
      expect(tts.spoken, isEmpty, reason: 'the probe has not settled yet');

      await selectModeWhileWaiting(tester, 'Read');
      // Listen is still mounted behind Read; the verdict it was waiting for
      // arrives now.
      gate.complete(const ['en-US']);
      tts.holdLanguages = null;
      await tester.pumpAndSettle();

      expect(
        tts.spoken,
        isEmpty,
        reason: 'nothing may speak into the mode the user is looking at',
      );

      // Coming back to Listen is what starts the first item.
      await selectMode(tester, 'Listen');
      expect(tts.spoken, ['She waited for a long time.']);
    });

    testWidgets('a probe settling after the user left Speak asks for no '
        'microphone', (tester) async {
      final gate = Completer<List<String>>();
      tts.holdLanguages = gate;
      await pumpScreen(tester, storyWith(practiceStory));

      await selectModeWhileWaiting(tester, 'Speak');
      expect(
        permissions.statusCount,
        0,
        reason: 'preparation is still waiting on the probe',
      );

      await selectModeWhileWaiting(tester, 'Read');
      gate.complete(const ['en-US']);
      tts.holdLanguages = null;
      // Speak stays mounted behind Read with its own spinner still turning.
      await pumpFrames(tester);

      expect(
        permissions.statusCount,
        0,
        reason: 'no permission flow may run from behind Read',
      );
      expect(permissions.requestCount, 0);

      // Coming back to Speak is what prepares it.
      await selectMode(tester, 'Speak');
      await tester.pumpAndSettle();
      expect(permissions.statusCount, 1);
      expect(find.text('Record'), findsOneWidget);
    });

    testWidgets('re-entering Speak before the probe settles still prepares '
        'it once', (tester) async {
      final gate = Completer<List<String>>();
      tts.holdLanguages = gate;
      await pumpScreen(tester, storyWith(practiceStory));

      // Out and back in while the first preparation is still waiting on the
      // host's probe: that attempt is now stale and prepares nothing.
      await selectModeWhileWaiting(tester, 'Speak');
      await selectModeWhileWaiting(tester, 'Read');
      await selectModeWhileWaiting(tester, 'Speak');
      expect(permissions.statusCount, 0, reason: 'the probe still holds');

      gate.complete(const ['en-US']);
      tts.holdLanguages = null;
      await tester.pumpAndSettle();

      expect(
        permissions.statusCount,
        1,
        reason: 'the abandoned attempt hands its retry on, exactly once',
      );
      expect(find.text('Record'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('the app bar title is localized', (tester) async {
      await pumpScreen(
        tester,
        storyWith(practiceStory),
        locale: const Locale('zh'),
      );

      // The bar title and the body's own story heading, neither hardcoded.
      expect(find.text('故事'), findsWidgets);
      expect(find.text('Story'), findsNothing);
      // The switcher is localized with it.
      expect(modeSegment('阅读'), findsOneWidget);
      expect(modeSegment('听力'), findsOneWidget);
      expect(modeSegment('口语'), findsOneWidget);
    });
  });

  group('StoryDetailScreen read view', () {
    testWidgets('favorite toggles and share copies the complete story', (
      tester,
    ) async {
      final story = storyWith('Share this story.', storyWords: 'calm, focus');
      final copiedText = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData' && call.arguments is Map) {
            copiedText.add((call.arguments as Map)['text'] as String);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      storiesService.seededMyStories = [story];
      await provider.fetchMyStories();
      await pumpScreen(tester, story);
      expect(find.byTooltip('Report'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.favorite_border));
      await tester.pump();

      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byIcon(Icons.favorite),
        ),
        findsOneWidget,
      );
      expect(storiesService.favoriteToggleIds, [story.id]);

      await tester.tap(find.byIcon(Icons.share));
      await tester.pump();

      expect(copiedText, ['Share this story.\n\nVocabulary: calm, focus']);
      final l10n = AppLocalizations.of(tester.element(find.byType(Scaffold)))!;
      expect(find.text(l10n.storyCopiedToClipboard), findsOneWidget);
    });

    testWidgets(
      'renders every metadata field and omits optional fields when absent',
      (tester) async {
        final complete = storyWith(
          'Metadata story.',
          firstReadAt: 1700000100,
          favoriteCount: 3,
          providerModelName: 'gpt-test',
          isFavorited: true,
        );
        await pumpScreen(tester, complete);

        final colors =
            Theme.of(
              tester.element(find.byType(StoryDetailScreen)),
            ).newWordsPalette;
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is Text &&
                widget.data == 'Read' &&
                widget.style?.color == colors.accent,
          ),
          findsOneWidget,
        );
        expect(find.text('3'), findsOneWidget);
        expect(find.textContaining('Created '), findsOneWidget);
        expect(find.textContaining('Read '), findsOneWidget);
        expect(find.textContaining('Generated by gpt-test'), findsOneWidget);

        await pumpScreen(
          tester,
          storyWith(
            'Metadata story.',
            firstReadAt: null,
            favoriteCount: 0,
            providerModelName: null,
            isFavorited: false,
          ),
        );

        final absentColors =
            Theme.of(
              tester.element(find.byType(StoryDetailScreen)),
            ).newWordsPalette;
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is Text &&
                widget.data == 'Unread' &&
                widget.style?.color == absentColors.warn,
          ),
          findsOneWidget,
        );
        expect(find.text('3'), findsNothing);
        expect(find.textContaining('Read '), findsNothing);
        expect(find.textContaining('Generated by'), findsNothing);
      },
    );

    testWidgets('uses the story detail redesign tokens and renders no FAB', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        storyWith('She **waited**.', storyWords: 'calm'),
      );

      final context = tester.element(find.byType(StoryDetailScreen));
      final colors = Theme.of(context).newWordsPalette;
      final radii = Theme.of(context).newWordsRadii;
      final switcher = tester.widget<SegmentedButton<PracticeMode>>(
        find.byType(SegmentedButton<PracticeMode>),
      );

      expect(
        switcher.style?.backgroundColor?.resolve({WidgetState.selected}),
        colors.surface,
      );
      expect(
        switcher.style?.backgroundColor?.resolve(<WidgetState>{}),
        Colors.transparent,
      );

      final rate = tester.widget<Text>(find.text('1.0x'));
      expect(rate.style?.color, colors.accent);
      expect(rate.style?.fontFamily, 'Space Mono');

      final vocabulary = tester.widget<Container>(
        find
            .ancestor(of: find.text('calm'), matching: find.byType(Container))
            .first,
      );
      final decoration = vocabulary.decoration! as BoxDecoration;
      expect(decoration.color, colors.accentSoft);
      expect(decoration.borderRadius, radii.pill);
      expect(find.byType(AddWordFab), findsNothing);
      expect(find.byType(FloatingActionButton), findsNothing);
    });
  });

  group('StoryDetailScreen add-word app-bar action', () {
    /// The add-word action, scoped to the app bar.
    Finder addWordAction() => find.descendant(
      of: find.byType(AppBar),
      matching: find.byTooltip('Add New Word'),
    );

    Finder dialogTitle() => find.text('Got a new word?');

    /// Raises a simulated soft keyboard over the bottom of the screen.
    Future<void> showKeyboard(WidgetTester tester) async {
      tester.view.viewInsets = const FakeViewPadding(bottom: 600);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
    }

    /// Asserts a tap at the centre of [finder] reaches it, i.e. nothing such
    /// as a floating button sits on top of it.
    Future<void> expectHittable(WidgetTester tester, Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      final target = tester.renderObject(finder);
      final result = tester.hitTestOnBinding(tester.getCenter(finder));
      expect(
        result.path.any((entry) => identical(entry.target, target)),
        isTrue,
        reason: 'a tap on $finder should reach it',
      );
    }

    Future<void> openAndCancel(WidgetTester tester) async {
      expect(addWordAction(), findsOneWidget);
      await tester.tap(addWordAction());
      await tester.pumpAndSettle();
      expect(dialogTitle(), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(dialogTitle(), findsNothing);
    }

    for (final mode in ['Read', 'Listen', 'Speak']) {
      testWidgets('$mode shows one app-bar action that opens AddWordDialog', (
        tester,
      ) async {
        await pumpScreen(tester, storyWith(practiceStory));
        if (mode != 'Read') await selectMode(tester, mode);

        expect(find.byType(FloatingActionButton), findsNothing);
        await openAndCancel(tester);
      });
    }

    testWidgets('Listen with the keyboard up keeps the answer field and '
        'actions reachable', (tester) async {
      await pumpScreen(tester, storyWith(practiceStory));
      await selectMode(tester, 'Listen');

      await tester.showKeyboard(find.byType(TextField));
      await showKeyboard(tester);

      expect(find.byType(FloatingActionButton), findsNothing);
      await expectHittable(tester, find.byType(TextField));
      await expectHittable(tester, find.byType(FilledButton));
      await expectHittable(
        tester,
        find.widgetWithText(OutlinedButton, 'Show answer'),
      );
      await openAndCancel(tester);
    });

    testWidgets('Speak with the keyboard up keeps its controls reachable', (
      tester,
    ) async {
      await pumpScreen(tester, storyWith(practiceStory));
      await selectMode(tester, 'Speak');
      await showKeyboard(tester);

      expect(find.byType(FloatingActionButton), findsNothing);
      await expectHittable(tester, find.text('Record'));
      await expectHittable(tester, find.text('Play'));
      await openAndCancel(tester);
    });

    testWidgets('cancelling the dialog keeps Listen and its typed draft', (
      tester,
    ) async {
      await pumpScreen(tester, storyWith(practiceStory));
      await selectMode(tester, 'Listen');
      await tester.enterText(find.byType(TextField), 'She waited');
      await tester.pumpAndSettle();

      await openAndCancel(tester);

      expect(find.byType(ListeningView), findsOneWidget);
      final switcher = tester.widget<SegmentedButton<PracticeMode>>(
        find.byType(SegmentedButton<PracticeMode>),
      );
      expect(switcher.selected, {PracticeMode.listen});
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text, 'She waited');
    });
  });


  group('StoryDetailScreen playback options', () {
    testWidgets('repeat and advance carry localized labels', (tester) async {
      await pumpScreen(tester, storyWith(practiceStory));

      expect(find.byIcon(Icons.repeat_one), findsOneWidget);
      expect(find.byIcon(Icons.playlist_play), findsOneWidget);
      expect(
        find.bySemanticsLabel('Repeat each sentence twice'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Continue to the next sentence'),
        findsOneWidget,
      );
    });

    testWidgets('repeat on speaks the tapped sentence twice', (tester) async {
      await pumpScreen(tester, storyWith(practiceStory));

      await tester.tap(find.byIcon(Icons.repeat_one));
      await tester.pumpAndSettle();

      recognizersInOrder(tester)[0].onTap!();
      await tester.pumpAndSettle();

      expect(tts.spoken, [
        'She waited for a long time.',
        'She waited for a long time.',
      ]);
    });

    testWidgets('advance off keeps a tap to one sentence; advance on '
        'continues into the story', (tester) async {
      await pumpScreen(tester, storyWith(practiceStory));

      recognizersInOrder(tester)[0].onTap!();
      await tester.pumpAndSettle();
      expect(tts.spoken, ['She waited for a long time.']);

      tts.spoken.clear();
      await tester.tap(find.byIcon(Icons.playlist_play));
      await tester.pumpAndSettle();

      recognizersInOrder(tester)[0].onTap!();
      await tester.pumpAndSettle();
      expect(tts.spoken, [
        'She waited for a long time.',
        'Then it rained on the roof.',
      ]);
    });

    testWidgets('an unsupported platform disables the playback options', (
      tester,
    ) async {
      register<TtsService>(_FakeTtsService(supported: false));
      await pumpScreen(tester, storyWith(practiceStory));

      for (final icon in [Icons.repeat_one, Icons.playlist_play]) {
        final button = tester.widget<IconButton>(
          find.ancestor(
            of: find.byIcon(icon),
            matching: find.byType(IconButton),
          ),
        );
        expect(button.onPressed, isNull);
      }
    });
  });
}
