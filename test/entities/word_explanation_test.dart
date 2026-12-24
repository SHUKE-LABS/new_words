import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/entities/word_explanation.dart';

void main() {
  const markdown = 'French pain means bread. English pain means suffering.';

  Map<String, dynamic> payload({Object? speechRanges}) {
    final result = <String, dynamic>{
      'id': 1,
      'wordCollectionId': 2,
      'wordText': 'pain',
      'learningLanguage': 'fr',
      'explanationLanguage': 'en',
      'markdownExplanation': markdown,
      'createdAt': 10,
      'updatedAt': 11,
    };
    if (speechRanges != null) result['speechRanges'] = speechRanges;
    return result;
  }

  test('round-trips clean Markdown and explicit ranges through JSON', () {
    final original = WordExplanation.fromJson(
      payload(
        speechRanges: const [
          {'start': 7, 'end': 11},
        ],
      ),
    );

    final restored = WordExplanation.fromJson(original.toJson());

    expect(restored, equals(original));
    expect(restored.speechRanges, const [SpeechRange(start: 7, end: 11)]);
    expect(restored.markdownExplanation, markdown);
    expect(restored.toJson()['speechRanges'], [
      {'start': 7, 'end': 11},
    ]);
  });

  test('distinguishes legacy null ranges from explicit no-speech ranges', () {
    final legacy = WordExplanation.fromJson(payload());
    final explicitEmpty = WordExplanation.fromJson(
      payload(speechRanges: const []),
    );
    final explicitNull = WordExplanation.fromJson({
      ...payload(),
      'speechRanges': null,
    });

    expect(legacy.speechRanges, isNull);
    expect(explicitNull.speechRanges, isNull);
    expect(explicitEmpty.speechRanges, isEmpty);
    expect(legacy, equals(explicitNull));
    expect(legacy, isNot(equals(explicitEmpty)));
  });

  test('rejects a malformed non-null range list as a whole', () {
    final malformedValues = <Object?>[
      'not-a-list',
      [
        {'start': 7},
      ],
      [
        {'start': 7, 'end': 7},
      ],
      [
        {'start': -1, 'end': 11},
      ],
      [
        {'start': 7, 'end': markdown.length + 1},
      ],
      [
        {'start': 20, 'end': 24},
        {'start': 7, 'end': 11},
      ],
      [
        {'start': 7, 'end': 12},
        {'start': 11, 'end': 16},
      ],
    ];

    for (final value in malformedValues) {
      final explanation = WordExplanation.fromJson(
        payload(speechRanges: value),
      );
      expect(explanation.speechRanges, isEmpty, reason: '$value');
      expect(explanation.markdownExplanation, markdown);
    }
  });

  test('rejects ranges that split a UTF-16 surrogate pair', () {
    const emojiMarkdown = 'a😀b';

    for (final range in const [
      {'start': 1, 'end': 2},
      {'start': 2, 'end': 3},
    ]) {
      final explanation = WordExplanation.fromJson({
        ...payload(),
        'markdownExplanation': emojiMarkdown,
        'speechRanges': [range],
      });
      expect(explanation.speechRanges, isEmpty, reason: '$range');
    }
  });

  test(
    'validates ranges passed to direct constructors and compares deeply',
    () {
      final invalid = WordExplanation(
        id: 1,
        wordCollectionId: 2,
        wordText: 'pain',
        learningLanguage: 'fr',
        explanationLanguage: 'en',
        markdownExplanation: markdown,
        speechRanges: const [SpeechRange(start: 7, end: 11)],
        createdAt: 10,
        updatedAt: 11,
      );
      final changed = WordExplanation(
        id: invalid.id,
        wordCollectionId: invalid.wordCollectionId,
        wordText: invalid.wordText,
        learningLanguage: invalid.learningLanguage,
        explanationLanguage: invalid.explanationLanguage,
        markdownExplanation: invalid.markdownExplanation,
        speechRanges: const [SpeechRange(start: 33, end: 37)],
        createdAt: invalid.createdAt,
        updatedAt: invalid.updatedAt,
      );

      expect(invalid.speechRanges, const [SpeechRange(start: 7, end: 11)]);
      expect(invalid, isNot(equals(changed)));
      expect(invalid.hashCode, isNot(changed.hashCode));
    },
  );

  test('review fields round-trip, and are null when the server omits them', () {
    const review = {
      'reviewLevel': 3,
      'seenCount': 4,
      'nextDueDate': 20270108,
      'lastGradedDate': 20261225,
    };
    final reviewed = WordExplanation.fromJson({...payload(), ...review});
    final legacy = WordExplanation.fromJson(payload());

    for (final field in review.entries) {
      expect(reviewed.toJson()[field.key], field.value);
      expect(legacy.toJson()[field.key], isNull);
    }
    expect(WordExplanation.fromJson(reviewed.toJson()), reviewed);
    expect(reviewed, isNot(legacy));
  });
}
