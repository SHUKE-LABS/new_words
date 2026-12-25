import 'dart:async';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/entities/add_word_request.dart';
import 'package:new_words/entities/page_data.dart';
import 'package:new_words/entities/story.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/providers/stories_provider.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:new_words/services/stories_service_v2.dart';
import 'package:new_words/services/vocabulary_service_v2.dart';
import 'package:new_words/user_session.dart';

const _pageSize = 20;

/// One list on the server, newest row first, paged by offset.
class _ServerList<T> {
  List<T> rows = [];
  final List<int> requestedPages = [];

  /// Pages that answer with something other than the matching slice of [rows].
  final Map<int, List<T>> overrides = {};
  int? totalOverride;
  bool failNext = false;

  /// Holds back the next answer, which is the server state at request time.
  Completer<void>? holdNext;

  Future<PageData<T>> page(int pageNumber, int pageSize) async {
    requestedPages.add(pageNumber);
    if (failNext) {
      failNext = false;
      throw Exception('offline');
    }
    final answer = PageData<T>(
      dataList:
          overrides[pageNumber]?.toList() ??
          rows.skip((pageNumber - 1) * pageSize).take(pageSize).toList(),
      totalCount: totalOverride ?? rows.length,
      pageIndex: pageNumber,
      pageSize: pageSize,
    );
    final hold = holdNext;
    holdNext = null;
    await hold?.future;
    return answer;
  }
}

class _FakeVocabularyService extends Fake implements VocabularyServiceV2 {
  final words = _ServerList<WordExplanation>();

  @override
  Future<PageData<WordExplanation>> listWords(int pageNumber, int pageSize) =>
      words.page(pageNumber, pageSize);

  @override
  Future<void> deleteWord(int wordId) async {
    words.rows.removeWhere((word) => word.id == wordId);
  }

  @override
  Future<Map<String, dynamic>> addWordRaw(AddWordRequest request) async {
    final word = _word(1000);
    words.rows.insert(0, word);
    return word.toJson()..['status'] = 0;
  }
}

class _FakeStoriesService extends Fake implements StoriesServiceV2 {
  final myStories = _ServerList<Story>();
  final favorites = _ServerList<Story>();
  int storiesPerGeneration = 1;

  /// Runs after the server saved a change and before the client hears of it.
  Future<void> Function()? beforeAnswer;

  @override
  Future<PageData<Story>> getMyStories(int pageNumber, int pageSize) =>
      myStories.page(pageNumber, pageSize);

  @override
  Future<PageData<Story>> getMyFavoriteStories(int pageNumber, int pageSize) =>
      favorites.page(pageNumber, pageSize);

  /// Like the backend, saves the stories one by one and returns them in that
  /// order, so the newest one comes last here but first in My Stories.
  @override
  Future<List<Story>> generateStories({List<String>? customWords}) async {
    final generated = [
      for (var i = 0; i < storiesPerGeneration; i++) _story(1000 + i),
    ];
    for (final story in generated) {
      myStories.rows.insert(0, story);
    }
    await beforeAnswer?.call();
    return generated;
  }

  @override
  Future<void> toggleFavorite(int storyId) async {
    final before = favorites.rows.length;
    favorites.rows.removeWhere((story) => story.id == storyId);
    if (favorites.rows.length == before) {
      favorites.rows.insert(0, _story(storyId, isFavorited: true));
    }
    await beforeAnswer?.call();
  }
}

WordExplanation _word(int id) => WordExplanation(
  id: id,
  wordCollectionId: id,
  wordText: 'word $id',
  learningLanguage: 'en',
  explanationLanguage: 'zh',
  markdownExplanation: 'explanation',
  createdAt: 1700000000,
  updatedAt: 1700000000,
);

Story _story(int id, {bool isFavorited = false}) => Story(
  id: id,
  userId: 1,
  content: 'story $id',
  storyWords: 'one, two',
  learningLanguage: 'en',
  favoriteCount: 0,
  createdAt: 1700000000,
  isFavorited: isFavorited,
);

/// A provider list and the server list behind it.
class _Harness<T> {
  _Harness({
    required this.server,
    required this.makeRow,
    required this.idOf,
    required this.loaded,
    required this.canLoadMore,
    required this.error,
    required this.fetch,
  });

  final _ServerList<T> server;
  final T Function(int id) makeRow;
  final int Function(T) idOf;
  final List<T> Function() loaded;
  final bool Function() canLoadMore;
  final String? Function() error;
  final Future<void> Function({bool loadMore}) fetch;

  List<int> get loadedIds => loaded().map(idOf).toList();
  List<int> get serverIds => server.rows.map(idOf).toList();

  Future<void> start(int count) async {
    server.rows = [for (var id = 1; id <= count; id++) makeRow(id)];
    await fetch();
  }

  /// Bounded, so a list that never finishes fails instead of hanging.
  Future<void> loadToEnd() async {
    for (var i = 0; i < 10 && canLoadMore(); i++) {
      await fetch(loadMore: true);
    }
  }

  void expectMatchesServer() {
    expect(loadedIds, serverIds);
    expect(canLoadMore(), isFalse);
  }
}

void main() {
  late _FakeVocabularyService vocabularyService;
  late _FakeStoriesService storiesService;
  late VocabularyProvider vocabulary;
  late StoriesProvider stories;

  setUpAll(() => dotenv.testLoad(mergeWith: {'PAGE_SIZE': '$_pageSize'}));

  setUp(() {
    vocabularyService = _FakeVocabularyService();
    storiesService = _FakeStoriesService();
    vocabulary = VocabularyProvider(vocabularyService);
    stories = StoriesProvider(storiesService);
    UserSession().currentLearningLanguage = 'en';
    UserSession().nativeLanguage = 'zh';
  });

  tearDown(() {
    UserSession().currentLearningLanguage = null;
    UserSession().nativeLanguage = null;
  });

  _Harness<WordExplanation> words() => _Harness(
    server: vocabularyService.words,
    makeRow: _word,
    idOf: (word) => word.id,
    loaded: () => vocabulary.words,
    canLoadMore: () => vocabulary.canLoadMore,
    error: () => vocabulary.listError,
    fetch: vocabulary.fetchWords,
  );

  _Harness<Story> myStories() => _Harness(
    server: storiesService.myStories,
    makeRow: _story,
    idOf: (story) => story.id,
    loaded: () => stories.myStories,
    canLoadMore: () => stories.canLoadMoreMyStories,
    error: () => stories.myStoriesError,
    fetch: stories.fetchMyStories,
  );

  _Harness<Story> favorites() => _Harness(
    server: storiesService.favorites,
    makeRow: (id) => _story(id, isFavorited: true),
    idOf: (story) => story.id,
    loaded: () => stories.favoriteStories,
    canLoadMore: () => stories.canLoadMoreFavorites,
    error: () => stories.favoritesError,
    fetch: stories.fetchFavoriteStories,
  );

  group('words', () {
    test('deleting a loaded word skips nothing', () async {
      final list = words();
      await list.start(45);

      expect(await vocabulary.deleteWord(1), isTrue);
      await list.loadToEnd();

      expect(list.loadedIds, hasLength(44));
      list.expectMatchesServer();
    });

    test('adding a word repeats nothing', () async {
      final list = words();
      await list.start(40);

      expect(await vocabulary.addNewWord('new'), isNotNull);
      await list.loadToEnd();

      expect(list.loadedIds, hasLength(41));
      list.expectMatchesServer();
    });
  });

  group('My Stories', () {
    for (final count in [1, 3]) {
      test(
        'generating $count repeats nothing and keeps server order',
        () async {
          final list = myStories();
          await list.start(40);

          storiesService.storiesPerGeneration = count;
          expect(await stories.generateStories(), hasLength(count));
          await list.loadToEnd();

          expect(list.loadedIds, hasLength(40 + count));
          list.expectMatchesServer();
        },
      );
    }

    test(
      'regenerating several repeats nothing and keeps server order',
      () async {
        final list = myStories();
        await list.start(40);

        storiesService.storiesPerGeneration = 3;
        expect(
          await stories.regenerateStoriesFromExisting(stories.myStories.first),
          hasLength(3),
        );
        await list.loadToEnd();

        expect(list.loadedIds, hasLength(43));
        list.expectMatchesServer();
      },
    );

    test(
      'a load during a generation does not repeat the new stories',
      () async {
        final list = myStories();
        await list.start(3);

        storiesService.storiesPerGeneration = 2;
        storiesService.beforeAnswer = stories.fetchMyStories;
        expect(await stories.generateStories(), hasLength(2));

        list.expectMatchesServer();
      },
    );
  });

  group('Favorites', () {
    test('unfavoriting a loaded story skips nothing', () async {
      final list = favorites();
      await list.start(45);

      await stories.toggleFavorite(stories.favoriteStories.first);
      await list.loadToEnd();

      expect(list.loadedIds, hasLength(44));
      list.expectMatchesServer();
    });

    test('favoriting a story repeats nothing', () async {
      final list = favorites();
      await list.start(40);

      await stories.toggleFavorite(_story(1000));
      await list.loadToEnd();

      expect(list.loadedIds, hasLength(41));
      list.expectMatchesServer();
    });

    test('a load while favoriting does not repeat the story', () async {
      final list = favorites();
      await list.start(3);

      storiesService.beforeAnswer = stories.fetchFavoriteStories;
      await stories.toggleFavorite(_story(1000));

      list.expectMatchesServer();
    });

    test(
      'a favorite added after a failed refresh leaves the list unloaded',
      () async {
        final list = favorites();
        await list.start(3);
        expect(stories.needsFavorites, isFalse);

        list.server.failNext = true;
        await stories.refreshFavoriteStories();
        await stories.toggleFavorite(_story(1000));

        expect(list.loadedIds, [1000]);
        expect(stories.needsFavorites, isTrue);
      },
    );

    test('a refresh while more is loading keeps the first page', () async {
      final list = favorites();
      await list.start(45);

      final hold = list.server.holdNext = Completer<void>();
      final loadMore = stories.fetchFavoriteStories(loadMore: true);
      await stories.refreshFavoriteStories();
      hold.complete();
      await loadMore;

      expect(list.loadedIds, list.serverIds.take(40));
    });
  });

  final lists = <String, _Harness<Object> Function()>{
    'words': words,
    'My Stories': myStories,
    'Favorites': favorites,
  };

  for (final MapEntry(key: name, value: harness) in lists.entries) {
    group('$name paging', () {
      test('sends one request per page when nothing changed', () async {
        final list = harness();
        await list.start(45);

        await list.fetch(loadMore: true);
        expect(list.server.requestedPages, [1, 2]);
        await list.fetch(loadMore: true);
        expect(list.server.requestedPages, [1, 2, 3]);

        list.expectMatchesServer();
        await list.fetch(loadMore: true);
        expect(list.server.requestedPages, [1, 2, 3]);
      });

      test('stops at an empty page after a page of known items', () async {
        final list = harness();
        list.server.totalOverride = 45;
        await list.start(_pageSize);
        list.server.overrides[2] = list.server.rows.toList();
        expect(list.canLoadMore(), isTrue);

        await list.fetch(loadMore: true);

        expect(list.server.requestedPages, [1, 2, 3]);
        list.expectMatchesServer();
      });

      test('a failed load keeps the items and retries the same page', () async {
        final list = harness();
        await list.start(45);
        final before = list.loadedIds;

        list.server.failNext = true;
        await list.fetch(loadMore: true);
        expect(list.error(), isNotNull);
        expect(list.loadedIds, before);
        expect(list.canLoadMore(), isTrue);

        await list.fetch(loadMore: true);
        expect(list.error(), isNull);
        expect(list.server.requestedPages, [1, 2, 2]);
        expect(list.loadedIds, list.serverIds.take(40));
      });
    });
  }
}
