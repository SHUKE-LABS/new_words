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
