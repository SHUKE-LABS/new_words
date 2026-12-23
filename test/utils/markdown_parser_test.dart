import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/utils/markdown_parser.dart';

void main() {
  test('identifies target phrases independently of the explanation layout', () {
    for (final line in [
      'quiet voice',
      '*quiet voice*',
      '**quiet voice**',
      '> quiet voice',
      '- quiet voice',
      '2. quiet voice',
      'quiet voice /ˈkwaɪət vɔɪs/',
      '中文说明：quiet voice',
      'quiet voice（轻声）',
    ]) {
      expect(
        MarkdownParser.extractLearningLanguageRuns(
          line,
          'en',
          explanationLanguage: 'zh',
        ).map((run) => run.text),
        ['quiet voice'],
        reason: line,
      );
    }
    expect(
      MarkdownParser.extractLearningLanguageRuns(
        '説明文',
        'zh',
        explanationLanguage: 'ja',
      ),
      isEmpty,
    );
  });

  test(
    'phonetics are excluded without swallowing adjacent terms or slash alternatives',
    () {
      const line = '读 **cat** /kæt/ 或 **dog** /dɒɡ/，也可以说 yes/no。';
      final runs = MarkdownParser.extractLearningLanguageRuns(
        line,
        'en',
        explanationLanguage: 'zh',
      );
      expect(runs.map((run) => run.text), ['cat', 'dog', 'yes', 'no']);
      expect(
        MarkdownParser.extractLearningLanguageRuns(
          'desert plant /ˈdezərt plænt/',
          'en',
          explanationLanguage: 'zh',
        ).map((run) => run.text),
        ['desert plant'],
      );
      expect(runs.map((run) => line.substring(run.start, run.end)), [
        'cat**',
        'dog**',
        'yes',
        'no',
      ]);
      expect(
        MarkdownParser.extractLearningLanguageRuns(
          '**/test/**',
          'en',
          explanationLanguage: 'zh',
        ),
        isEmpty,
      );
    },
  );

  group('isLanguageText', () {
    test('English text returns true for en', () {
      expect(
        MarkdownParser.isLanguageText(
          'The architect designed a beautiful library.',
          'en',
        ),
        isTrue,
      );
    });

    test('Chinese text returns false for en', () {
      expect(MarkdownParser.isLanguageText('形容运动员的表现远超常规水平。', 'en'), isFalse);
    });

    test('Mixed text with majority English returns true for en', () {
      expect(
        MarkdownParser.isLanguageText(
          'The performance was extraordinary, breaking records.',
          'en',
        ),
        isTrue,
      );
    });

    test('Mixed text with majority Chinese returns false for en', () {
      expect(
        MarkdownParser.isLanguageText('描述实验结果或技术性能显著优于标准。', 'en'),
        isFalse,
      );
    });

    test('Chinese text returns true for zh-CN', () {
      expect(MarkdownParser.isLanguageText('形容运动员的表现远超常规水平。', 'zh-CN'), isTrue);
    });

    test('Short text returns false', () {
      expect(MarkdownParser.isLanguageText('Hi there', 'en'), isFalse);
    });
  });

  group('isKnownScriptMismatch', () {
    test('recognizes a known title script outside the target script', () {
      expect(MarkdownParser.isKnownScriptMismatch('机器味儿的声音', 'en'), isTrue);
      expect(MarkdownParser.isKnownScriptMismatch('机器味儿的声音', 'en-US'), isTrue);
      expect(MarkdownParser.isKnownScriptMismatch('机器味儿的声音', 'fr'), isTrue);
      expect(
        MarkdownParser.isKnownScriptMismatch('creosote bush', 'en'),
        isFalse,
      );
      expect(MarkdownParser.isKnownScriptMismatch('机器味儿的声音', 'zh'), isFalse);
      expect(MarkdownParser.isKnownScriptMismatch('㐀', 'zh'), isFalse);
    });

    test('keeps unknown, mixed, and shared-script titles eligible', () {
      expect(
        MarkdownParser.isKnownScriptMismatch('机器味儿的声音 robotic voice', 'en'),
        isFalse,
      );
      expect(MarkdownParser.isKnownScriptMismatch('Հայերեն', 'en'), isFalse);
      expect(MarkdownParser.isKnownScriptMismatch('123!?', 'en'), isFalse);
      // Han characters are shared by the existing Chinese/Japanese script
      // model, so a Chinese-only title stays eligible for Japanese learning.
      expect(MarkdownParser.isKnownScriptMismatch('机器味儿的声音', 'ja'), isFalse);
      expect(MarkdownParser.isKnownScriptMismatch('こんにちは', 'zh'), isTrue);
    });
  });

  group('extractLearningLanguageSentence', () {
    test('List item with English sentence returns the sentence', () {
      final result = MarkdownParser.extractLearningLanguageSentence(
        '- The architect designed a beautiful new library for the city.',
        'en',
      );
      expect(
        result,
        'The architect designed a beautiful new library for the city.',
      );
    });

    test('List item with Chinese-only text returns empty for en', () {
      final result = MarkdownParser.extractLearningLanguageSentence(
        '- 形容运动员的表现远超常规水平。',
        'en',
      );
      expect(result, isEmpty);
    });

    test(
      'List item with English + parenthesized Chinese returns English only',
      () {
        final result = MarkdownParser.extractLearningLanguageSentence(
          '- The performance was extraordinary. (表现非凡)',
          'en',
        );
        expect(result, 'The performance was extraordinary.');
      },
    );

    test('Ordered list item works', () {
      final result = MarkdownParser.extractLearningLanguageSentence(
        '1. She has a sense of humor that always lifts the mood.',
        'en',
      );
      expect(result, 'She has a sense of humor that always lifts the mood.');
    });

    test('List with dash separator returns learning language part', () {
      final result = MarkdownParser.extractLearningLanguageSentence(
        '- The athlete broke the world record - 运动员打破了世界纪录',
        'en',
      );
      expect(result, 'The athlete broke the world record');
    });

    test('Chinese sentence returns correctly for zh-CN', () {
      final result = MarkdownParser.extractLearningLanguageSentence(
        '- 他的超凡能力让所有人惊叹。',
        'zh-CN',
      );
      expect(result, '他的超凡能力让所有人惊叹。');
    });

    test(
      'List item with English + trailing Chinese (no separator) returns English only',
      () {
        final result = MarkdownParser.extractLearningLanguageSentence(
          '- English content here. 中文翻译内容',
          'en',
        );
        expect(result, 'English content here.');
      },
    );
  });

  group('extractLearningLanguageRuns', () {
    test('extracts short terms and indented example lines in order', () {
      const lines = [
        '- **Quebec**：魁北克',
        '  Quebec is a province in Canada. —— 魁北克是加拿大的一个省。',
        '- **Quebec City**：魁北克市',
        '  Quebec City is the capital of Quebec. —— 魁北克市是魁北克的首府。',
        '- **French-speaking**：讲法语的',
        '  French-speaking communities are common in Quebec. —— 魁北克有很多讲法语的社区。',
        '- **bilingual**：双语的',
        '  Bilingual services are common in Greater Montreal. —— 大蒙特利尔地区常见双语服务。',
        '- **Greater Montreal**：大蒙特利尔地区',
        '  Greater Montreal has a large bilingual population. —— 大蒙特利尔地区有大量双语人口。',
      ];

      final runs = lines
          .expand(
            (line) => MarkdownParser.extractLearningLanguageRuns(line, 'en'),
          )
          .map((run) => run.text)
          .toList();

      expect(runs, [
        'Quebec',
        'Quebec is a province in Canada.',
        'Quebec City',
        'Quebec City is the capital of Quebec.',
        'French-speaking',
        'French-speaking communities are common in Quebec.',
        'bilingual',
        'Bilingual services are common in Greater Montreal.',
        'Greater Montreal',
        'Greater Montreal has a large bilingual population.',
      ]);
    });

    test(
      'extracts a numbered example and rejects phonetics and translations',
      () {
        expect(
          MarkdownParser.extractLearningLanguageRuns(
            '4. Montreal has a widely used bilingual public transport system.',
            'en',
          ).map((run) => run.text),
          ['Montreal has a widely used bilingual public transport system.'],
        );
        expect(
          MarkdownParser.extractLearningLanguageRuns(
            '  蒙特利尔拥有广泛使用的双语公共交通系统。',
            'en',
          ),
          isEmpty,
        );
        expect(
          MarkdownParser.extractLearningLanguageRuns('- /ˌmʌntriˈɔːl/', 'en'),
          isEmpty,
        );
      },
    );

    test('keeps colons in continuation examples and bare em dashes', () {
      expect(
        MarkdownParser.extractLearningLanguageRuns(
          '  There are two official languages: English and French. —— 有两种官方语言。',
          'en',
        ).map((run) => run.text),
        ['There are two official languages: English and French.'],
      );
      expect(
        MarkdownParser.extractLearningLanguageRuns(
          '- Montreal—the largest city—is in Quebec.',
          'en',
        ).map((run) => run.text),
        ['Montreal—the largest city—is in Quebec.'],
      );
    });

    test('extracts distinct learning-language runs from explanation prose', () {
      const line =
          '接近 **overestimate** 或 **overvalue**，更自然的是 '
          '**I really appreciate it.**';

      expect(
        MarkdownParser.extractLearningLanguageRuns(
          line,
          'en',
          explanationLanguage: 'zh-CN',
        ).map((run) => run.text),
        ['overestimate', 'overvalue', 'I really appreciate it.'],
      );
      expect(
        MarkdownParser.extractLearningLanguageRuns(
          '注意，over appreciate 通常不写成两个词。',
          'en',
          explanationLanguage: 'zh-CN',
        ).map((run) => run.text),
        ['over appreciate'],
      );
    });

    test(
      'uses the target script and explicit emphasis for ambiguous prose',
      () {
        expect(
          MarkdownParser.extractLearningLanguageRuns(
            'Say **Спасибо** to thank someone.',
            'ru',
            explanationLanguage: 'en',
          ).map((run) => run.text),
          ['Спасибо'],
        );
        expect(
          MarkdownParser.extractLearningLanguageRuns(
            'Use 你好 to greet someone.',
            'zh-CN',
            explanationLanguage: 'en',
          ).map((run) => run.text),
          ['你好'],
        );
        expect(
          MarkdownParser.extractLearningLanguageRuns(
            'Spanish: **buenos días**',
            'es',
            explanationLanguage: 'en',
          ).map((run) => run.text),
          ['buenos días'],
        );
        expect(
          MarkdownParser.extractLearningLanguageRuns(
            'Spanish: buenos días',
            'es',
            explanationLanguage: 'en',
          ),
          isEmpty,
        );
        expect(
          MarkdownParser.extractLearningLanguageRuns(
            '- **Спасибо**：谢谢',
            'ru',
            explanationLanguage: 'zh-CN',
          ).map((run) => run.text),
          ['Спасибо'],
        );
      },
    );

    test('rejects non-prose targets and handles missing metadata', () {
      expect(
        MarkdownParser.extractLearningLanguageRuns(
          '# English heading',
          'en',
          explanationLanguage: 'zh-CN',
        ),
        isEmpty,
      );
      expect(
        MarkdownParser.extractLearningLanguageRuns(
          '`English code phrase`',
          'en',
          explanationLanguage: 'zh-CN',
        ),
        isEmpty,
      );
      expect(
        MarkdownParser.extractLearningLanguageRuns(
          '/ˌmʌntriˈɔːl/',
          'en',
          explanationLanguage: 'zh-CN',
        ),
        isEmpty,
      );
      expect(
        MarkdownParser.extractLearningLanguageRuns(
          'English code phrase',
          'en',
          explanationLanguage: 'zh-CN',
          isCodeLine: true,
        ),
        isEmpty,
      );
      expect(
        MarkdownParser.extractLearningLanguageRuns(
          'https://example.com/English',
          'en',
          explanationLanguage: 'zh-CN',
        ),
        isEmpty,
      );
      expect(
        MarkdownParser.extractLearningLanguageRuns(
          '- https://example.com/English',
          'en',
          explanationLanguage: 'zh-CN',
        ),
        isEmpty,
      );
      expect(
        MarkdownParser.extractLearningLanguageRuns(
          '详见 www.example.com 文档。',
          'en',
          explanationLanguage: 'zh-CN',
        ),
        isEmpty,
      );
      expect(
        MarkdownParser.extractLearningLanguageRuns(
          '纯中文解释段落。',
          'en',
          explanationLanguage: 'zh-CN',
        ),
        isEmpty,
      );
      expect(
        MarkdownParser.extractLearningLanguageRuns('English phrase', ''),
        isEmpty,
      );
      expect(
        MarkdownParser.extractLearningLanguageRuns('English phrase', 'e'),
        isEmpty,
      );
    });
  });
}
