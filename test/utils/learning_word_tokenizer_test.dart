import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/utils/learning_word_tokenizer.dart';

void main() {
  test(
    'tokenizes Unicode words and keeps internal apostrophes and hyphens',
    () {
      final tokens = LearningWordTokenizer.tokenize(
        "¿Café? l’amour co-op Привет 안녕하세요!",
      );

      expect(tokens.map((token) => token.text).toList(), [
        'Café',
        'l’amour',
        'co-op',
        'Привет',
        '안녕하세요',
      ]);
      expect(tokens[1].text, "l’amour");
      expect(
        "¿Café? l’amour co-op Привет 안녕하세요!".substring(
          tokens[2].start,
          tokens[2].end,
        ),
        'co-op',
      );
    },
  );

  test('keeps combining marks and joiners inside a word', () {
    List<String> wordsOf(String text) =>
        LearningWordTokenizer.tokenize(text).map((t) => t.text).toList();

    for (final text in [
      'उसने किताब खरीदी',
      'সে বাড়ি ফিরল',
      'அவன் வீட்டுக்கு போனான்',
    ]) {
      expect(wordsOf(text), text.split(' '));
      expect(wordsOf(text), hasLength(3));
    }
    expect(wordsOf('می\u200Cخواهم'), ['می\u200Cخواهم']);
    expect(wordsOf('it’s well-known'), ['it’s', 'well-known']);
  });

  test('does not create word links for Thai text', () {
    const thai = 'สมชายไปตลาดทุกวัน';

    expect(LearningWordTokenizer.supportsWordLinks('th'), isFalse);
    expect(LearningWordTokenizer.supportsWordLinks('th-TH'), isFalse);
    expect(LearningWordTokenizer.annotateRun(thai, 'th'), thai);
    expect(LearningWordTokenizer.annotateMarkdownLine(thai, 'th'), thai);
  });

  test('does not create word links for Chinese or Japanese runs', () {
    const chinese = '- **这是一个故事** — a story';
    const japanese = '- **これは物語です** — a story';

    expect(
      LearningWordTokenizer.annotateMarkdownLine(chinese, 'zh-CN'),
      chinese,
    );
    expect(
      LearningWordTokenizer.annotateMarkdownLine(japanese, 'ja'),
      japanese,
    );
    expect(LearningWordTokenizer.supportsWordLinks('ko'), isTrue);
  });

  test('handles missing language metadata without creating links', () {
    expect(LearningWordTokenizer.supportsWordLinks(''), isFalse);
    expect(LearningWordTokenizer.supportsWordLinks('e'), isFalse);
    expect(
      LearningWordTokenizer.annotateMarkdownLine('English phrase', ''),
      'English phrase',
    );
  });

  test('annotates each distinct prose run in source order', () {
    const line =
        '接近 **overestimate** 或 **overvalue**，更自然的是 '
        '**I really appreciate it.**';
    final annotated = LearningWordTokenizer.annotateMarkdownLine(line, 'en');

    expect(annotated, contains('[overestimate](lookup:overestimate)'));
    expect(annotated, contains('[overvalue](lookup:overvalue)'));
    expect(
      annotated,
      contains(
        '[I](lookup:I) [really](lookup:really) '
        '[appreciate](lookup:appreciate) [it](lookup:it).',
      ),
    );
  });

  test(
    'annotates learning-language runs without changing existing Markdown links',
    () {
      final annotated = LearningWordTokenizer.annotateRun(
        '[river](https://example.com) flows',
        'en',
      );

      expect(annotated, contains('[river](https://example.com)'));
      expect(
        annotated,
        contains('[flows](lookup:${Uri.encodeComponent('flows')})'),
      );
    },
  );
}
