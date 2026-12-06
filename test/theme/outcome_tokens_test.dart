import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/entities/story.dart';
import 'package:new_words/features/practice/presentation/listening_view.dart';
import 'package:new_words/features/practice/presentation/speaking_view.dart';
import 'package:new_words/features/practice/utils/listening_set_builder.dart';
import 'package:new_words/features/stories/controllers/story_audio_controller.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/services/mic_permission_service.dart';
import 'package:new_words/services/stt_service.dart';
import 'package:new_words/services/tts_service.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/utils/platform_info.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../mocks/mock_app_logger.dart';

class _FakeTtsService extends TtsService {
  @override
  bool get isSupported => true;

  @override
  Future<void> init({String? language}) async {}

  @override
  Future<List<String>> getLanguages() async => const ['en-US'];

  @override
  Future<bool> isLanguageAvailable(String languageCode) async => true;

  @override
  Future<void> setSpeechRateMultiplier(double multiplier) async {}

  @override
  Future<TtsSpeakOutcome> speakAndWait(String text, {String? language}) async =>
      TtsSpeakOutcome.completed;

  @override
  Future<bool> pause() async => true;

  @override
  Future<void> stop() async {}
}

class _FakeSttService extends SttService {
  _FakeSttService()
    : super(
        logger: MockAppLogger(),
        speech: SpeechToText.withMethodChannel(),
        platform: PlatformInfo.android,
      );

  SttListener? _listener;

  @override
  Future<SttInitResult> initialize() async => SttInitResult.ready;

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<String?> resolveLocaleId(String languageCode) async => 'en_US';

  @override
  Future<SttStartResult> listen({required String localeId}) async =>
      SttStartResult.started;

  @override
  Future<void> stop() async {}

  @override
  Future<void> cancel() async {}

  @override
  void attach(SttListener listener) => _listener = listener;

  @override
  void detach(SttListener listener) {
    if (_listener == listener) _listener = null;
  }

  void emitFinal(String transcript) {
    _listener?.onSttResult(transcript, isFinal: true);
  }
}

class _FakePermissionService extends MicPermissionService {
  _FakePermissionService(SttService stt)
    : super(
        sttService: stt,
        logger: MockAppLogger(),
        platform: PlatformInfo.android,
      );

  @override
  Future<MicPermission> status() async => MicPermission.granted;

  @override
  Future<MicRequestOutcome> request() async => MicRequestOutcome.granted;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  const content =
      'The morning air was cold and clean. '
      'She walked to the river without speaking.';

  Story story() => Story(
    id: 1,
    userId: 1,
    content: content,
    storyWords: 'morning',
    learningLanguage: 'en',
    firstReadAt: 1700000000,
    favoriteCount: 0,
    createdAt: 1700000000,
  );

  Color headlineColor(WidgetTester tester, String label) {
    final text = tester.widget<Text>(find.text(label));
    return text.style!.color!;
  }

  Future<void> assertListeningColor(
    WidgetTester tester, {
    required String input,
    required String label,
    required Color expected,
  }) async {
    final tts = _FakeTtsService();
    final currentStory = story();
    final audio = StoryAudioController.forContent(
      ttsService: tts,
      languageCode: currentStory.learningLanguage,
      content: currentStory.content,
    );
    await audio.prepare();
    addTearDown(audio.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: newWordsTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ListeningView(
            story: currentStory,
            audio: audio,
            items: ListeningSetBuilder.build(
              languageCode: currentStory.learningLanguage,
              sentences: audio.sentences,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), input);
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();

    expect(headlineColor(tester, label), expected);
  }

  Future<void> assertSpeakingColor(
    WidgetTester tester, {
    required String transcript,
    required String label,
    required Color expected,
  }) async {
    final tts = _FakeTtsService();
    final stt = _FakeSttService();
    final permissions = _FakePermissionService(stt);
    final currentStory = story();
    final audio = StoryAudioController.forContent(
      ttsService: tts,
      languageCode: currentStory.learningLanguage,
      content: currentStory.content,
    );
    await audio.prepare();
    addTearDown(audio.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: newWordsTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SpeakingView(
            story: currentStory,
            audio: audio,
            items: ListeningSetBuilder.build(
              languageCode: currentStory.learningLanguage,
              sentences: audio.sentences,
            ),
            sttService: stt,
            permissions: permissions,
            platform: PlatformInfo.android,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Record'));
    await tester.pump();
    stt.emitFinal(transcript);
    await tester.pumpAndSettle();

    expect(headlineColor(tester, label), expected);
  }

  testWidgets('listening outcome panels use distinct semantic colors', (
    tester,
  ) async {
    final colors = NewWordsColors.light;

    await assertListeningColor(
      tester,
      input: 'the morning air was cold and clean',
      label: 'Correct',
      expected: colors.accent,
    );
    await tester.pumpWidget(const SizedBox());

    await assertListeningColor(
      tester,
      input: 'the morning air was cold',
      label: 'Almost there',
      expected: colors.warn,
    );
    await tester.pumpWidget(const SizedBox());

    await assertListeningColor(
      tester,
      input: 'nothing like that',
      label: 'Not quite',
      expected: colors.danger,
    );
  });

  testWidgets('speaking outcome panels use distinct semantic colors', (
    tester,
  ) async {
    final colors = NewWordsColors.light;

    await assertSpeakingColor(
      tester,
      transcript: 'the morning air was cold and clean',
      label: 'Well said',
      expected: colors.accent,
    );
    await tester.pumpWidget(const SizedBox());

    await assertSpeakingColor(
      tester,
      transcript: 'the morning air was cold',
      label: 'Almost there',
      expected: colors.warn,
    );
    await tester.pumpWidget(const SizedBox());

    await assertSpeakingColor(
      tester,
      transcript: 'nothing like that',
      label: 'Not quite',
      expected: colors.danger,
    );
  });
}
