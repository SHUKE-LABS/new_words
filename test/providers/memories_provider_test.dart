import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/entities/review.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/providers/memories_provider.dart';
import 'package:new_words/services/memories_service_v2.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/entities/user_settings.dart';
import 'package:new_words/common/constants/setting_keys.dart';
import 'package:new_words/user_session.dart';

import 'memories_provider_test.mocks.dart';

@GenerateMocks([MemoriesServiceV2])
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MemoriesProvider', () {
    late MemoriesProvider provider;
    late MockMemoriesServiceV2 mockService;

    setUp(() {
      UserSession().userSettings = [
        UserSettings(
          id: 1,
          userId: 1,
          settingName: SettingKeys.timezone,
          settingValue: 'Pacific/Auckland',
        ),
      ];
      mockService = MockMemoriesServiceV2();
      provider = MemoriesProvider(mockService);
    });

    tearDown(() {
      UserSession().userSettings = null;
    });

    group('review', () {
      WordExplanation word(int id) => WordExplanation(
        id: id,
        wordCollectionId: id,
        wordText: 'word-$id',
        learningLanguage: 'en',
        explanationLanguage: 'zh',
        markdownExplanation: 'Explanation',
        createdAt: 1700000000,
        updatedAt: 1700000000,
        reviewLevel: 0,
        seenCount: 0,
      );

      test('an empty queue still means reviews are available', () async {
        when(mockService.getDueReviews()).thenAnswer(
          (_) async => const DueReview(dueTodayCount: 0, items: []),
        );

        await provider.loadDueReview();

        expect(provider.dueReview?.dueTodayCount, 0);
      });

      test('a failure makes reviews unavailable, not browsing', () async {
        when(mockService.getDueReviews()).thenAnswer(
          (_) async => DueReview(dueTodayCount: 1, items: [word(1)]),
        );
        await provider.loadDueReview();
        when(
          mockService.getDueReviews(),
        ).thenThrow(const ApiBusinessException('Client error (404)'));

        await provider.loadDueReview();

        expect(provider.dueReview, isNull);
        expect(provider.memoriesError, isNull);
      });

      test('a load that a logout overtook is dropped', () async {
        final pending = Completer<DueReview>();
        when(mockService.getDueReviews()).thenAnswer((_) => pending.future);

        final load = provider.loadDueReview();
        provider.clearAllData();
        pending.complete(DueReview(dueTodayCount: 1, items: [word(1)]));
        await load;

        expect(provider.dueReview, isNull);
      });

      test('a grade updates the held copies of that word only', () async {
        when(
          mockService.getSpacedRepetitionWords(),
        ).thenAnswer((_) async => [word(1), word(2)]);
        when(
          mockService.getWordsFromDate(any),
        ).thenAnswer((_) async => [word(1)]);
        await provider.loadSpacedRepetitionWords();
        await provider.loadWordsForDate(DateTime(2026, 12, 25));
        when(mockService.gradeReview(1, ReviewGrade.gotIt)).thenAnswer(
          (_) async => const WordReviewState(
            wordExplanationId: 1,
            reviewLevel: 1,
            seenCount: 1,
            nextDueDate: 20261228,
            lastGradedDate: 20261225,
          ),
        );

        await provider.gradeReview(word(1), ReviewGrade.gotIt);

        expect(provider.memoryWords.map((w) => w.seenCount), [1, 0]);
        expect(provider.dateWords.single.reviewLevel, 1);
        expect(provider.dateWords.single.nextDueDate, 20261228);
      });

      test('a failed grade throws and changes nothing', () async {
        when(
          mockService.getSpacedRepetitionWords(),
        ).thenAnswer((_) async => [word(1)]);
        await provider.loadSpacedRepetitionWords();
        when(
          mockService.gradeReview(any, any),
        ).thenThrow(const ApiBusinessException('rejected'));

        await expectLater(
          provider.gradeReview(word(1), ReviewGrade.again),
          throwsA(isA<ApiBusinessException>()),
        );
        expect(provider.memoryWords, [word(1)]);
      });
    });

    group('loadSpacedRepetitionWords', () {
      test('should load words successfully', () async {
        // Arrange
        final words = <WordExplanation>[
          WordExplanation(
            id: 1,
            wordCollectionId: 100,
            wordText: 'test',
            learningLanguage: 'en',
            explanationLanguage: 'zh',
            markdownExplanation: 'Test explanation',
            createdAt: 1234567890,
            updatedAt: 1234567890,
            providerModelName: 'test-model',
          ),
        ];

        when(
          mockService.getSpacedRepetitionWords(),
        ).thenAnswer((_) async => words);

        // Act
        await provider.loadSpacedRepetitionWords();

        // Assert
        expect(provider.memoryWords, equals(words));
        expect(provider.isLoadingMemories, isFalse);
        expect(provider.memoriesError, isNull);
        verify(mockService.getSpacedRepetitionWords()).called(1);
      });

      test('should handle ServiceException correctly', () async {
        // Arrange
        const error = ApiBusinessException(
          'Failed to load memories',
          backendErrorCode: 404,
        );
        when(mockService.getSpacedRepetitionWords()).thenThrow(error);

        // Act
        await provider.loadSpacedRepetitionWords();

        // Assert
        expect(provider.memoryWords, isEmpty);
        expect(provider.isLoadingMemories, isFalse);
        expect(provider.memoriesError, equals('Failed to load memories'));
        verify(mockService.getSpacedRepetitionWords()).called(1);
      });

      test('should handle generic exceptions correctly', () async {
        // Arrange
        const error = 'Network error';
        when(mockService.getSpacedRepetitionWords()).thenThrow(error);

        // Act
        await provider.loadSpacedRepetitionWords();

        // Assert
        expect(provider.memoryWords, isEmpty);
        expect(provider.isLoadingMemories, isFalse);
        expect(
          provider.memoriesError,
          equals('Failed to load memories: Network error'),
        );
        verify(mockService.getSpacedRepetitionWords()).called(1);
      });

      test('should not load if already loading', () async {
        // Arrange
        when(
          mockService.getSpacedRepetitionWords(),
        ).thenAnswer((_) async => <WordExplanation>[]);

        // Set loading state manually
        provider.loadSpacedRepetitionWords(); // First call

        // Act - Second call while first is still running
        await provider.loadSpacedRepetitionWords();

        // Assert - Service should only be called once from the first call
        verify(mockService.getSpacedRepetitionWords()).called(1);
      });
    });

    group('loadWordsForDate', () {
      test('should load words for date successfully', () async {
        // Arrange
        final testDate = DateTime(2023, 12, 25);
        final words = <WordExplanation>[
          WordExplanation(
            id: 2,
            wordCollectionId: 200,
            wordText: 'christmas',
            learningLanguage: 'en',
            explanationLanguage: 'zh',
            markdownExplanation: 'Christmas explanation',
            createdAt: 1234567890,
            updatedAt: 1234567890,
            providerModelName: 'test-model',
          ),
        ];

        when(mockService.getWordsFromDate(any)).thenAnswer((_) async => words);

        // Act
        await provider.loadWordsForDate(testDate);

        // Assert
        expect(provider.dateWords, equals(words));
        expect(provider.selectedDate, equals(testDate));
        expect(provider.isLoadingDate, isFalse);
        expect(provider.dateError, isNull);
        verify(mockService.getWordsFromDate(testDate)).called(1);
      });

      test('loads a word using its configured-zone calendar date', () async {
        final word = WordExplanation(
          id: 3,
          wordCollectionId: 300,
          wordText: 'new year',
          learningLanguage: 'en',
          explanationLanguage: 'zh',
          markdownExplanation: 'New year explanation',
          // 2024-01-01 11:00 UTC is 2024-01-02 00:00 in NZDT.
          createdAt:
              DateTime.utc(2024, 1, 1, 11).millisecondsSinceEpoch ~/ 1000,
          updatedAt:
              DateTime.utc(2024, 1, 1, 11).millisecondsSinceEpoch ~/ 1000,
        );
        when(
          mockService.getWordsFromDate(any),
        ).thenAnswer((_) async => <WordExplanation>[]);

        await provider.loadWordsForWordDate(word);

        final expectedDate = DateTime.utc(2024, 1, 2);
        expect(provider.selectedDate, expectedDate);
        verify(mockService.getWordsFromDate(expectedDate)).called(1);
      });

      test('should handle ServiceException correctly', () async {
        // Arrange
        final testDate = DateTime(2023, 12, 25);
        const error = ApiBusinessException(
          'No words found for date',
          backendErrorCode: 404,
        );
        when(mockService.getWordsFromDate(any)).thenThrow(error);

        // Act
        await provider.loadWordsForDate(testDate);

        // Assert
        expect(provider.dateWords, isEmpty);
        expect(provider.selectedDate, equals(testDate));
        expect(provider.isLoadingDate, isFalse);
        expect(provider.dateError, equals('No words found for date'));
        verify(mockService.getWordsFromDate(testDate)).called(1);
      });

      test('should handle generic exceptions correctly', () async {
        // Arrange
        final testDate = DateTime(2023, 12, 25);
        const error = 'Database error';
        when(mockService.getWordsFromDate(any)).thenThrow(error);

        // Act
        await provider.loadWordsForDate(testDate);

        // Assert
        expect(provider.dateWords, isEmpty);
        expect(provider.selectedDate, equals(testDate));
        expect(provider.isLoadingDate, isFalse);
        expect(
          provider.dateError,
          equals('Failed to load words for date: Database error'),
        );
        verify(mockService.getWordsFromDate(testDate)).called(1);
      });
    });

    group('clearAllData', () {
      test('should clear all data and reset state', () {
        // Arrange - Set some data first
        provider.loadSpacedRepetitionWords();

        // Act
        provider.clearAllData();

        // Assert
        expect(provider.memoryWords, isEmpty);
        expect(provider.dateWords, isEmpty);
        expect(provider.selectedDate, isNull);
        expect(provider.isLoadingMemories, isFalse);
        expect(provider.isLoadingDate, isFalse);
        expect(provider.memoriesError, isNull);
        expect(provider.dateError, isNull);
      });
    });

    group('AuthAwareProvider integration', () {
      test('should load data on login', () async {
        // Arrange
        final words = <WordExplanation>[
          WordExplanation(
            id: 1,
            wordCollectionId: 100,
            wordText: 'test',
            learningLanguage: 'en',
            explanationLanguage: 'zh',
            markdownExplanation: 'Test explanation',
            createdAt: 1234567890,
            updatedAt: 1234567890,
            providerModelName: 'test-model',
          ),
        ];

        when(
          mockService.getSpacedRepetitionWords(),
        ).thenAnswer((_) async => words);

        // Act
        await provider.onLogin();
        await provider.loadSpacedRepetitionWords();

        // Assert
        expect(provider.memoryWords, equals(words));
        verify(mockService.getSpacedRepetitionWords()).called(1);
      });

      test('should clear data on logout', () async {
        // Arrange - Set some data first
        when(mockService.getSpacedRepetitionWords()).thenAnswer(
          (_) async => <WordExplanation>[
            WordExplanation(
              id: 1,
              wordCollectionId: 100,
              wordText: 'test',
              learningLanguage: 'en',
              explanationLanguage: 'zh',
              markdownExplanation: 'Test explanation',
              createdAt: 1234567890,
              updatedAt: 1234567890,
              providerModelName: 'test-model',
            ),
          ],
        );
        await provider.loadSpacedRepetitionWords();

        // Act
        await provider.onLogoutForTesting();

        // Assert
        expect(provider.memoryWords, isEmpty);
        expect(provider.dateWords, isEmpty);
      });
    });
  });
}
