import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/common/constants/setting_keys.dart';
import 'package:new_words/common/foundation/foundation.dart';
import 'package:new_words/entities/add_word_request.dart';
import 'package:new_words/entities/explanations_response.dart';
import 'package:new_words/entities/page_data.dart';
import 'package:new_words/entities/review.dart';
import 'package:new_words/entities/user_settings.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:new_words/services/vocabulary_service_v2.dart';
import 'package:new_words/user_session.dart';

import 'vocabulary_provider_test.mocks.dart';

@GenerateMocks([VocabularyServiceV2])
void main() {
  WordExplanation makeWord({
    int id = 1,
    int wordCollectionId = 100,
    String explanationLanguage = 'zh',
    String markdown = 'explanation',
    List<SpeechRange>? speechRanges,
    int createdAt = 1234567890,
    int updatedAt = 1234567890,
  }) {
    return WordExplanation(
      id: id,
      wordCollectionId: wordCollectionId,
      wordText: 'test',
      learningLanguage: 'en',
      explanationLanguage: explanationLanguage,
      markdownExplanation: markdown,
      speechRanges: speechRanges,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> payloadForWord(
    WordExplanation word, {
    required int status,
  }) {
    return word.toJson()..['status'] = status;
  }

  group('VocabularyProvider', () {
    late VocabularyProvider provider;
    late MockVocabularyServiceV2 mockService;

    setUpAll(() {
      // VocabularyProvider reads AppConfig.pageSize at construction, which
      // falls back to dotenv; load a minimal env so it doesn't throw.
      dotenv.testLoad(mergeWith: {'PAGE_SIZE': '20'});
    });

    setUp(() {
      mockService = MockVocabularyServiceV2();
      // Real backoff delays would make the retry tests take tens of seconds;
      // the durations are injected so the timing stays deterministic and short.
      provider = VocabularyProvider(
        mockService,
        initialRetryDelay: const Duration(milliseconds: 1),
        maxRetryDelay: const Duration(milliseconds: 2),
      );
      UserSession().currentLearningLanguage = 'en';
      UserSession().nativeLanguage = 'zh';
      UserSession().userSettings = [
        UserSettings(
          id: 1,
          userId: 1,
          settingName: SettingKeys.timezone,
          settingValue: 'America/New_York',
        ),
      ];

      when(mockService.listWords(any, any)).thenAnswer(
        (_) async => PageData<WordExplanation>(
          dataList: [],
          totalCount: 0,
          pageIndex: 1,
          pageSize: 20,
        ),
      );
    });

    tearDown(() {
      UserSession().currentLearningLanguage = null;
      UserSession().nativeLanguage = null;
      UserSession().userSettings = null;
    });

    test(
      'retries any number of Pending add responses and merges the Ready result once',
      () async {
        final existing = makeWord(id: 1, markdown: 'old explanation');
        final pendingPayloads = List.generate(
          5,
          (_) => payloadForWord(
            makeWord(id: 1, markdown: 'placeholder'),
            status: 1,
          ),
        );
        final readyPayload = payloadForWord(
          makeWord(id: 1, markdown: 'real explanation'),
          status: 0,
        );

        when(mockService.listWords(any, any)).thenAnswer(
          (_) async => PageData<WordExplanation>(
            dataList: [existing],
            totalCount: 1,
            pageIndex: 1,
            pageSize: 20,
          ),
        );
        await provider.fetchWords();

        final responses = [...pendingPayloads, readyPayload];
        when(
          mockService.addWordRaw(any),
        ).thenAnswer((_) async => responses.removeAt(0));

        final result = await provider.addNewWord('test');

        expect(result!.markdownExplanation, equals('real explanation'));
        expect(result.toJson().containsKey('status'), isFalse);
        expect(provider.words, hasLength(1));
        expect(
          provider.words.single.markdownExplanation,
          equals('real explanation'),
        );

        final verification = verify(mockService.addWordRaw(captureAny));
        verification.called(pendingPayloads.length + 1);
        final captured = verification.captured.cast<AddWordRequest>();
        expect(captured, hasLength(pendingPayloads.length + 1));
        for (final request in captured.skip(1)) {
          expect(request.toJson(), equals(captured.first.toJson()));
        }
        expect(captured.first.toJson(), {
          'wordText': 'test',
          'learningLanguage': 'en',
          'explanationLanguage': 'zh',
          'localTimezone': 'America/New_York',
        });
      },
    );

    test('serves cached explanations without a second request', () async {
      final word = makeWord(
        speechRanges: const [SpeechRange(start: 0, end: 11)],
      );
      final response = ExplanationsResponse(
        explanations: [word],
        userDefaultExplanationId: word.id,
      );
      when(
        mockService.getExplanationsForWord(any, any, any),
      ).thenAnswer((_) async => response);

      final first = await provider.loadExplanationsForWord(word);
      final second = await provider.loadExplanationsForWord(word);

      expect(first, same(response));
      expect(second, same(response));
      expect(first.explanations.single.speechRanges, const [
        SpeechRange(start: 0, end: 11),
      ]);
      verify(mockService.getExplanationsForWord(any, any, any)).called(1);
    });

    test('explanations of one word are cached per language pair', () async {
      final english = makeWord(id: 1, explanationLanguage: 'en');
      final chinese = makeWord(id: 2, explanationLanguage: 'zh');
      when(
        mockService.getExplanationsForWord(100, 'en', 'en'),
      ).thenAnswer(
        (_) async => ExplanationsResponse(
          explanations: [english],
          userDefaultExplanationId: 1,
        ),
      );
      when(
        mockService.getExplanationsForWord(100, 'en', 'zh'),
      ).thenAnswer(
        (_) async => ExplanationsResponse(
          explanations: [chinese],
          userDefaultExplanationId: 1,
        ),
      );
      when(
        mockService.switchDefaultExplanation(any, any),
      ).thenAnswer((_) async {});

      final before = await provider.loadExplanationsForWord(english);
      final after = await provider.loadExplanationsForWord(chinese);
      expect(before.explanations.single.id, 1);
      expect(after.explanations.single.id, 2);

      // A new default reaches only the language pair that contains it.
      await provider.switchExplanation(100, 2);
      expect(after.userDefaultExplanationId, 2);
      expect(before.userDefaultExplanationId, 1);
    });

    group('switching the preferred explanation', () {
      const createdAt = 1700000000;
      const updatedAt = 1700005000;

      final before = makeWord(id: 10, wordCollectionId: 200);
      final after = makeWord(id: 11, wordCollectionId: 300);
      // The same word in another language pair.
      final otherPair = makeWord(id: 3, explanationLanguage: 'fr');
      final first = makeWord(
        id: 1,
        markdown: 'first explanation',
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
      final second = WordExplanation(
        id: 2,
        wordCollectionId: 100,
        wordText: 'test',
        learningLanguage: 'en',
        explanationLanguage: 'zh',
        markdownExplanation: 'second explanation',
        speechRanges: const [SpeechRange(start: 0, end: 6)],
        pronunciation: 'second pronunciation',
        definitions: 'second definitions',
        examples: 'second examples',
        createdAt: 1600000000,
        updatedAt: 1600000001,
        providerModelName: 'second model',
      );

      setUp(() async {
        when(mockService.listWords(any, any)).thenAnswer(
          (_) async => PageData<WordExplanation>(
            dataList: [before, first, otherPair, after],
            totalCount: 4,
            pageIndex: 1,
            pageSize: 20,
          ),
        );
        when(mockService.getExplanationsForWord(100, 'en', 'zh')).thenAnswer(
          (_) async => ExplanationsResponse(
            explanations: [first, second],
            userDefaultExplanationId: 1,
          ),
        );
        when(
          mockService.switchDefaultExplanation(any, any),
        ).thenAnswer((_) async {});
        when(mockService.deleteWord(any)).thenAnswer((_) async {});

        await provider.fetchWords();
        await provider.loadExplanationsForWord(first);
      });

      test('puts the new explanation in the list entry', () async {
        await provider.switchExplanation(100, 2);

        final expected = WordExplanation.fromJson({
          ...second.toJson(),
          'createdAt': createdAt,
          'updatedAt': updatedAt,
        });
        expect(provider.words, [before, expected, otherPair, after]);
      });

      test('keeps the review state the word had', () async {
        const state = WordReviewState(
          wordExplanationId: 1,
          reviewLevel: 2,
          seenCount: 6,
          nextDueDate: 20270101,
          lastGradedDate: 20261225,
        );
        provider.applyReviewState(state);
        expect(provider.words, [
          before,
          first.withReviewState(state),
          otherPair,
          after,
        ]);

        await provider.switchExplanation(100, 2);

        final switched = provider.words[1];
        expect(switched.id, 2);
        expect(switched.reviewLevel, 2);
        expect(switched.seenCount, 6);
        expect(switched.nextDueDate, 20270101);
        expect(switched.lastGradedDate, 20261225);
      });

      test('deletes the word by its new ID', () async {
        await provider.switchExplanation(100, 2);

        expect(await provider.deleteWord(provider.words[1].id), isTrue);

        expect(verify(mockService.deleteWord(captureAny)).captured, [2]);
        expect(provider.words, [before, otherPair, after]);
      });

      test('adding the word again keeps one entry and the total', () async {
        when(
          mockService.addWordRaw(any),
        ).thenAnswer((_) async => payloadForWord(second, status: 0));
        await provider.switchExplanation(100, 2);

        await provider.addNewWord('test');

        expect(provider.words, [second, before, otherPair, after]);
        // Every word is loaded, so a raised total would offer another page.
        expect(provider.canLoadMore, isFalse);
      });

      test('a failed switch leaves the list unchanged', () async {
        when(
          mockService.switchDefaultExplanation(any, any),
        ).thenThrow(const ApiBusinessException('rejected'));

        await expectLater(
          provider.switchExplanation(100, 2),
          throwsA(isA<ApiBusinessException>()),
        );

        expect(provider.words, [before, first, otherPair, after]);
      });
    });

    test(
      'refresh replaces a cached legacy explanation with annotated content',
      () async {
        const markdown =
            'French pain means bread. English pain means suffering.';
        final legacy = makeWord(markdown: markdown);
        final annotated = makeWord(
          markdown: markdown,
          speechRanges: const [SpeechRange(start: 7, end: 11)],
        );
        final responses = <ExplanationsResponse>[
          ExplanationsResponse(
            explanations: [legacy],
            userDefaultExplanationId: legacy.id,
          ),
          ExplanationsResponse(
            explanations: [annotated],
            userDefaultExplanationId: annotated.id,
          ),
        ];
        when(
          mockService.getExplanationsForWord(any, any, any),
        ).thenAnswer((_) async => responses.removeAt(0));
        when(mockService.refreshExplanation(any)).thenAnswer(
          (_) async => RefreshExplanationResult.updated(annotated),
        );

        final cached = await provider.loadExplanationsForWord(legacy);
        expect(cached.explanations.single.speechRanges, isNull);

        final refresh = await provider.refreshExplanation(legacy);
        expect(refresh.wasUpdated, isTrue);

        final refreshed = await provider.loadExplanationsForWord(legacy);
        expect(refreshed.explanations.single.speechRanges, const [
          SpeechRange(start: 7, end: 11),
        ]);
        verify(mockService.getExplanationsForWord(any, any, any)).called(2);
      },
    );

    group('add word retry bounds', () {
      test('returns immediately when the first response is ready', () async {
        when(mockService.addWordRaw(any)).thenAnswer(
          (_) async => payloadForWord(makeWord(markdown: 'ready'), status: 0),
        );

        final result = await provider.addNewWord('test');

        expect(result!.markdownExplanation, equals('ready'));
        expect(provider.addError, isNull);
        verify(mockService.addWordRaw(any)).called(1);
      });

      test('stops after maxAddWordRetries pending responses', () async {
        provider = VocabularyProvider(
          mockService,
          maxAddWordRetries: 3,
          initialRetryDelay: const Duration(milliseconds: 1),
          maxRetryDelay: const Duration(milliseconds: 2),
        );
        when(mockService.addWordRaw(any)).thenAnswer(
          (_) async => payloadForWord(makeWord(), status: 1),
        );

        final result = await provider.addNewWord('test');

        expect(result, isNull);
        expect(
          provider.addError,
          isA<NetworkException>()
              .having((e) => e.kind, 'kind', NetworkFailureKind.timeout)
              .having(
                (e) => e.message,
                'message',
                contains('taking longer than expected'),
              ),
        );
        expect(provider.isLoadingAdd, isFalse);
        // maxAddWordRetries pending polls on top of the initial request.
        verify(mockService.addWordRaw(any)).called(4);
      });

      test('backs off exponentially and caps the delay', () async {
        provider = VocabularyProvider(
          mockService,
          maxAddWordRetries: 10,
          initialRetryDelay: const Duration(milliseconds: 10),
          maxRetryDelay: const Duration(milliseconds: 20),
        );

        final callTimes = <Duration>[];
        final stopwatch = Stopwatch()..start();
        var pendingLeft = 8;
        when(mockService.addWordRaw(any)).thenAnswer((_) async {
          callTimes.add(stopwatch.elapsed);
          if (pendingLeft-- > 0) {
            return payloadForWord(makeWord(), status: 1);
          }
          return payloadForWord(makeWord(markdown: 'ready'), status: 0);
        });

        final result = await provider.addNewWord('test');
        stopwatch.stop();

        expect(result!.markdownExplanation, equals('ready'));
        expect(callTimes, hasLength(9));

        final gaps = [
          for (var i = 1; i < callTimes.length; i++)
            callTimes[i] - callTimes[i - 1],
        ];
        // Future.delayed waits at least the requested duration, so the first
        // two gaps prove the doubling (10ms then 20ms).
        expect(gaps[0], greaterThanOrEqualTo(const Duration(milliseconds: 10)));
        expect(gaps[1], greaterThanOrEqualTo(const Duration(milliseconds: 20)));
        // Capped, the eight waits total 10 + 20*7 = 150ms; uncapped doubling
        // would need 2550ms. The bound sits far above the former and far below
        // the latter so scheduling noise cannot flip the verdict.
        expect(stopwatch.elapsed, lessThan(const Duration(milliseconds: 1200)));
      });

      test('cancels the retry loop once the provider is disposed', () async {
        provider = VocabularyProvider(
          mockService,
          maxAddWordRetries: 50,
          initialRetryDelay: const Duration(milliseconds: 5),
          maxRetryDelay: const Duration(milliseconds: 5),
        );

        var calls = 0;
        when(mockService.addWordRaw(any)).thenAnswer((_) async {
          calls++;
          if (calls == 2) provider.dispose();
          return payloadForWord(makeWord(), status: 1);
        });

        final result = await provider.addNewWord('test');

        expect(result, isNull);
        expect(calls, equals(2));

        // No further polling happens after disposal.
        await Future<void>.delayed(const Duration(milliseconds: 50));
        expect(calls, equals(2));
      });
    });
  });
}
