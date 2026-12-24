import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/apis/vocabulary_api_v2.dart';
import 'package:new_words/entities/review.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/entities/user_settings.dart';
import 'package:new_words/common/constants/setting_keys.dart';
import 'package:new_words/providers/memories_provider.dart';
import 'package:new_words/services/memories_service_v2.dart';
import 'package:new_words/common/foundation/foundation.dart';
import 'package:new_words/utils/app_logger_interface.dart';
import 'package:new_words/user_session.dart';
import 'package:new_words/utils/timezone_helper.dart';

import '../helpers/device_timezone.dart';
import 'memories_service_v2_test.mocks.dart';

@GenerateMocks([VocabularyApiV2, AppLoggerInterface])
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MemoriesServiceV2', () {
    late MemoriesServiceV2 memoriesService;
    late MockVocabularyApiV2 mockVocabularyApi;
    late MockAppLoggerInterface mockLogger;

    setUp(() {
      UserSession().userSettings = null;
      mockVocabularyApi = MockVocabularyApiV2();
      mockLogger = MockAppLoggerInterface();
      memoriesService = MemoriesServiceV2(
        vocabularyApi: mockVocabularyApi,
        logger: mockLogger,
      );
    });

    tearDown(() {
      UserSession().userSettings = null;
    });

    group('review', () {
      setUp(() {
        UserSession().userSettings = [
          UserSettings(
            id: 1,
            userId: 1,
            settingName: SettingKeys.timezone,
            settingValue: 'Pacific/Kiritimati',
          ),
        ];
      });

      test('uses the configured timezone for the queue and grades', () async {
        when(mockVocabularyApi.getDueReviews(any)).thenAnswer(
          (_) async => ApiResponseV2.success(
            const DueReview(dueTodayCount: 0, items: []),
          ),
        );
        const state = WordReviewState(
          wordExplanationId: 7,
          reviewLevel: 1,
          seenCount: 1,
          nextDueDate: 20261228,
        );
        when(
          mockVocabularyApi.gradeReview(any, any, any),
        ).thenAnswer((_) async => ApiResponseV2.success(state));

        expect((await memoriesService.getDueReviews()).dueTodayCount, 0);
        expect(
          await memoriesService.gradeReview(7, ReviewGrade.gotIt),
          same(state),
        );

        verify(mockVocabularyApi.getDueReviews('Pacific/Kiritimati')).called(1);
        verify(
          mockVocabularyApi.gradeReview(
            7,
            ReviewGrade.gotIt,
            'Pacific/Kiritimati',
          ),
        ).called(1);
      });

      test('failures surface as service exceptions', () async {
        when(
          mockVocabularyApi.getDueReviews(any),
        ).thenThrow(const ApiBusinessException('Client error (404)'));
        when(mockVocabularyApi.gradeReview(any, any, any)).thenAnswer(
          (_) async => ApiResponseV2.error('User word not found'),
        );

        await expectLater(
          memoriesService.getDueReviews(),
          throwsA(isA<ApiBusinessException>()),
        );
        await expectLater(
          memoriesService.gradeReview(7, ReviewGrade.again),
          throwsA(isA<ServiceException>()),
        );
      });
    });

    test('requests and labels follow the device zone', () async {
      mockDeviceTimezone(() async => 'Europe/Berlin');
      addTearDown(TimezoneHelper.resetForTesting);
      await TimezoneHelper.refreshDeviceTimezone();
      // Noon UTC on 1 January is already 2 January in Auckland.
      final word = WordExplanation(
        id: 7,
        wordCollectionId: 7,
        wordText: 'test',
        learningLanguage: 'en',
        explanationLanguage: 'zh',
        markdownExplanation: 'Test explanation',
        createdAt: DateTime.utc(2024, 1, 1, 12).millisecondsSinceEpoch ~/
            1000,
        updatedAt: 0,
      );
      when(
        mockVocabularyApi.getMemories(any),
      ).thenAnswer((_) async => ApiResponseV2.success([word]));
      when(
        mockVocabularyApi.getMemoriesOnDate(any, any),
      ).thenAnswer((_) async => ApiResponseV2.success([word]));
      when(mockVocabularyApi.getDueReviews(any)).thenAnswer(
        (_) async =>
            ApiResponseV2.success(const DueReview(dueTodayCount: 0, items: [])),
      );
      when(mockVocabularyApi.gradeReview(any, any, any)).thenAnswer(
        (_) async => ApiResponseV2.success(
          const WordReviewState(
            wordExplanationId: 7,
            reviewLevel: 1,
            seenCount: 1,
            nextDueDate: 20240105,
          ),
        ),
      );

      // 00:30 on 2 January in Berlin, still 1 January in UTC.
      final provider = MemoriesProvider(
        memoriesService,
        clock: () => DateTime.utc(2024, 1, 1, 23, 30),
      );
      await provider.loadSpacedRepetitionWords();
      await provider.loadWordsForWordDate(word);
      await provider.loadDueReview();
      await provider.gradeReview(word, ReviewGrade.gotIt);

      verify(mockVocabularyApi.getMemories('Europe/Berlin')).called(1);
      verify(
        mockVocabularyApi.getMemoriesOnDate('Europe/Berlin', '20240101'),
      ).called(1);
      verify(mockVocabularyApi.getDueReviews('Europe/Berlin')).called(1);
      verify(
        mockVocabularyApi.gradeReview(7, ReviewGrade.gotIt, 'Europe/Berlin'),
      ).called(1);
      expect(word.createdDate, '2024-01-01');
      // Auckland and UTC would both say today.
      expect(provider.relativeAge(word), (
        count: 1,
        unit: RelativeAgeUnit.day,
      ));
    });

    group('getSpacedRepetitionWords', () {
      test('uses the configured timezone for the memories request', () async {
        UserSession().userSettings = [
          UserSettings(
            id: 1,
            userId: 1,
            settingName: SettingKeys.timezone,
            settingValue: 'Pacific/Kiritimati',
          ),
        ];
        when(
          mockVocabularyApi.getMemories(any),
        ).thenAnswer((_) async => ApiResponseV2.success(<WordExplanation>[]));

        await memoriesService.getSpacedRepetitionWords();

        verify(mockVocabularyApi.getMemories('Pacific/Kiritimati')).called(1);
      });

      test('should return list of words when API call succeeds', () async {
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

        final successResponse = ApiResponseV2<List<WordExplanation>>.success(
          words,
        );

        when(
          mockVocabularyApi.getMemories(any),
        ).thenAnswer((_) async => successResponse);

        // Act
        final result = await memoriesService.getSpacedRepetitionWords();

        // Assert
        expect(result.length, equals(1));
        expect(result[0].wordText, equals('test'));
        verify(mockVocabularyApi.getMemories('Pacific/Auckland')).called(1);
      });

      test('should throw ServiceException when API call fails', () async {
        // Arrange
        final errorResponse = ApiResponseV2<List<WordExplanation>>.error(
          'Memory words not found',
          statusCode: 200,
          errorCode: 404,
        );

        when(
          mockVocabularyApi.getMemories(any),
        ).thenAnswer((_) async => errorResponse);

        // Act & Assert
        expect(
          () => memoriesService.getSpacedRepetitionWords(),
          throwsA(isA<ServiceException>()),
        );

        verify(mockVocabularyApi.getMemories(any)).called(1);
      });

      test('should handle and convert exceptions correctly', () async {
        // Arrange
        when(
          mockVocabularyApi.getMemories(any),
        ).thenThrow(const NetworkException('Connection failed'));

        // Act & Assert
        expect(
          () => memoriesService.getSpacedRepetitionWords(),
          throwsA(isA<ServiceException>()),
        );

        verify(mockVocabularyApi.getMemories(any)).called(1);
      });

      test('should return empty list when API returns empty data', () async {
        // Arrange
        final emptyResponse = ApiResponseV2<List<WordExplanation>>.success(
          <WordExplanation>[],
        );

        when(
          mockVocabularyApi.getMemories(any),
        ).thenAnswer((_) async => emptyResponse);

        // Act
        final result = await memoriesService.getSpacedRepetitionWords();

        // Assert
        expect(result.isEmpty, isTrue);
        verify(mockVocabularyApi.getMemories(any)).called(1);
      });
    });

    group('getWordsFromDate', () {
      test(
        'should return list of words for specific date when API call succeeds',
        () async {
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

          final successResponse = ApiResponseV2<List<WordExplanation>>.success(
            words,
          );

          when(
            mockVocabularyApi.getMemoriesOnDate(any, any),
          ).thenAnswer((_) async => successResponse);

          // Act
          final result = await memoriesService.getWordsFromDate(testDate);

          // Assert
          expect(result.length, equals(1));
          expect(result[0].wordText, equals('christmas'));
          verify(
            mockVocabularyApi.getMemoriesOnDate('Pacific/Auckland', '20231225'),
          ).called(1);
        },
      );

      test('should throw ServiceException when API call fails', () async {
        // Arrange
        final testDate = DateTime(2023, 12, 25);
        final errorResponse = ApiResponseV2<List<WordExplanation>>.error(
          'Words for date not found',
          statusCode: 200,
          errorCode: 404,
        );

        when(
          mockVocabularyApi.getMemoriesOnDate(any, any),
        ).thenAnswer((_) async => errorResponse);

        // Act & Assert
        expect(
          () => memoriesService.getWordsFromDate(testDate),
          throwsA(isA<ServiceException>()),
        );

        verify(mockVocabularyApi.getMemoriesOnDate(any, any)).called(1);
      });

      test('should handle and convert exceptions correctly', () async {
        // Arrange
        final testDate = DateTime(2023, 12, 25);
        when(
          mockVocabularyApi.getMemoriesOnDate(any, any),
        ).thenThrow(const NetworkException('Connection failed'));

        // Act & Assert
        expect(
          () => memoriesService.getWordsFromDate(testDate),
          throwsA(isA<ServiceException>()),
        );

        verify(mockVocabularyApi.getMemoriesOnDate(any, any)).called(1);
      });

      test(
        'should return empty list when API returns empty data for date',
        () async {
          // Arrange
          final testDate = DateTime(2023, 12, 25);
          final emptyResponse = ApiResponseV2<List<WordExplanation>>.success(
            <WordExplanation>[],
          );

          when(
            mockVocabularyApi.getMemoriesOnDate(any, any),
          ).thenAnswer((_) async => emptyResponse);

          // Act
          final result = await memoriesService.getWordsFromDate(testDate);

          // Assert
          expect(result.isEmpty, isTrue);
          verify(mockVocabularyApi.getMemoriesOnDate(any, any)).called(1);
        },
      );
    });
  });
}
