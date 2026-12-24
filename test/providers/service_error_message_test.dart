import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/common/foundation/service_exceptions.dart';
import 'package:new_words/entities/page_data.dart';
import 'package:new_words/entities/story.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/providers/stories_provider.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:new_words/services/stories_service_v2.dart';
import 'package:new_words/services/vocabulary_service_v2.dart';

class _FailingVocabularyService extends Fake implements VocabularyServiceV2 {
  _FailingVocabularyService(this.failure);

  final ServiceException failure;

  @override
  Future<PageData<WordExplanation>> listWords(
    int pageNumber,
    int pageSize,
  ) async => throw failure;

  @override
  Future<RefreshExplanationResult> refreshExplanation(
    WordExplanation explanation,
  ) async => throw failure;
}

class _FailingStoriesService extends Fake implements StoriesServiceV2 {
  _FailingStoriesService(this.failure);

  final ServiceException failure;

  @override
  Future<PageData<Story>> getMyStories(int pageNumber, int pageSize) async =>
      throw failure;

  @override
  Future<PageData<Story>> getStorySquare(int pageNumber, int pageSize) async =>
      throw failure;

  @override
  Future<PageData<Story>> getMyFavoriteStories(
    int pageNumber,
    int pageSize,
  ) async => throw failure;

  @override
  Future<List<Story>> generateStories({List<String>? customWords}) async =>
      throw failure;
}

final _word = WordExplanation(
  id: 1,
  wordCollectionId: 7,
  wordText: 'calm',
  learningLanguage: 'en',
  explanationLanguage: 'zh',
  markdownExplanation: 'explanation',
  createdAt: 1700000000,
  updatedAt: 1700000000,
);

final _story = Story(
  id: 1,
  userId: 1,
  content: 'story',
  storyWords: 'one, two',
  learningLanguage: 'en',
  favoriteCount: 0,
  createdAt: 1700000000,
);

void main() {
  setUpAll(() => dotenv.testLoad(mergeWith: {'PAGE_SIZE': '20'}));

  group('a network failure shows only its message', () {
    const failure = NetworkException('Connection error.');
    late VocabularyProvider vocabulary;
    late StoriesProvider stories;

    setUp(() {
      vocabulary = VocabularyProvider(_FailingVocabularyService(failure));
      stories = StoriesProvider(_FailingStoriesService(failure));
    });

    test('in the word list', () async {
      await vocabulary.fetchWords();
      expect(vocabulary.listError, 'Connection error.');
    });

    test('when refreshing an explanation', () async {
      final result = await vocabulary.refreshExplanation(_word);
      expect(result.isSuccess, isFalse);
      expect(result.message, 'Connection error.');
    });

    test('in My Stories', () async {
      await stories.fetchMyStories();
      expect(stories.myStoriesError, 'Connection error.');
    });

    test('in the story square', () async {
      await stories.fetchStorySquare();
      expect(stories.storySquareError, 'Connection error.');
    });

    test('in favorites', () async {
      await stories.fetchFavoriteStories();
      expect(stories.favoritesError, 'Connection error.');
    });

    test('when generating stories', () async {
      expect(await stories.generateStories(), isNull);
      expect(stories.generateError, 'Connection error.');
    });

    test('when regenerating stories', () async {
      expect(await stories.regenerateStoriesFromExisting(_story), isNull);
      expect(stories.generateError, 'Connection error.');
    });
  });

  group('a refused generation shows only the server message', () {
    late StoriesProvider stories;

    setUp(() {
      stories = StoriesProvider(
        _FailingStoriesService(
          const ApiBusinessException('Limit reached', backendErrorCode: 42901),
        ),
      );
    });

    test('when generating stories', () async {
      await stories.generateStories();
      expect(stories.generateError, 'Limit reached');
    });

    test('when regenerating stories', () async {
      await stories.regenerateStoriesFromExisting(_story);
      expect(stories.generateError, 'Limit reached');
    });
  });
}
