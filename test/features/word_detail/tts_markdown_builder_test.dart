import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/word_detail/widgets/tts_markdown_builder.dart';
import 'package:new_words/theme/new_words_theme.dart';

import '../../helpers/text_span_finder.dart';

void main() {
  setUpAll(() async {
    final nunito = FontLoader('Nunito')
      ..addFont(rootBundle.load('assets/fonts/Nunito-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Nunito-Bold.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Nunito-ExtraBold.ttf'));
    await nunito.load();
  });

  WordExplanation explanation(
    String markdown, {
    String learningLanguage = 'en',
    String explanationLanguage = 'zh',
    List<SpeechRange>? speechRanges,
  }) {
    return WordExplanation(
      id: 1,
      wordCollectionId: 1,
      wordText: 'test',
      learningLanguage: learningLanguage,
      explanationLanguage: explanationLanguage,
      markdownExplanation: markdown,
      speechRanges: speechRanges,
      createdAt: 0,
      updatedAt: 0,
    );
  }

  Widget wrap({
    required WordExplanation wordExplanation,
    required Future<void> Function(String sentence) onSpeak,
    Future<void> Function(String word)? onWordTap,
    MarkdownTapLinkCallback? onTapLink,
    bool showTts = true,
    MarkdownStyleSheet? styleSheet,
  }) {
    return MaterialApp(
      theme: newWordsTheme(),
      home: Scaffold(
        body: TtsMarkdownWidget(
          explanation: wordExplanation,
          onSpeak: onSpeak,
          onWordTap: onWordTap,
          onTapLink: onTapLink,
          showTts: showTts,
          styleSheet: styleSheet,
        ),
      ),
    );
  }

  bool containsWidgetSpan(InlineSpan? span) {
    if (span is WidgetSpan) return true;
    if (span is! TextSpan) return false;
    return (span.children ?? const <InlineSpan>[]).any(containsWidgetSpan);
  }

  List<InlineSpan> flattenSpans(InlineSpan span) {
    if (span is! TextSpan || span.children == null) return [span];
    return span.children!.expand(flattenSpans).toList();
  }

  testWidgets('keeps ordinary bold text and its stylesheet style', (
    tester,
  ) async {
    const strongStyle = TextStyle(
      color: Colors.deepPurple,
      fontWeight: FontWeight.w900,
    );
    final styleSheet = MarkdownStyleSheet.fromTheme(
      newWordsTheme(),
    ).copyWith(strong: strongStyle);

    await tester.pumpWidget(
      wrap(
        wordExplanation: explanation('Meaning: **BOLDWORD** here.'),
        onSpeak: (_) async {},
        styleSheet: styleSheet,
      ),
    );

    final boldFinder = find.textContaining('BOLDWORD', findRichText: true);
    expect(boldFinder, findsOneWidget);
    final selectableFinder = find.ancestor(
      of: boldFinder,
      matching: find.byType(SelectableText),
    );
    expect(selectableFinder, findsOneWidget);
    final selectableText = tester.widget<SelectableText>(selectableFinder);
    final boldSpan = findTextSpan(selectableText.textSpan!, 'BOLDWORD');

    expect(boldSpan, isNotNull);
    expect(boldSpan!.style?.color, strongStyle.color);
    expect(boldSpan.style?.fontWeight, strongStyle.fontWeight);
  });

  testWidgets(
    'adds word lookup links while preserving ordinary Markdown links',
    (tester) async {
      final lookedUp = <String>[];
      final ordinaryLinks = <String>[];

      await tester.pumpWidget(
        wrap(
          wordExplanation: explanation(
            '- **calm** — 平静\n'
            '  [river](https://example.com) flows.\n',
          ),
          onSpeak: (_) async {},
          onWordTap: (word) async => lookedUp.add(word),
          onTapLink: (text, href, title) {
            ordinaryLinks.add('$text|$href|$title');
          },
        ),
      );
      await tester.pumpAndSettle();

      final selectable = tester.widget<SelectableText>(
        find.byType(SelectableText).first,
      );
      final calmSpan = findTextSpan(selectable.textSpan!, 'calm');
      final riverSpan = findTextSpan(selectable.textSpan!, 'river');
      final nativeSpan = findTextSpan(selectable.textSpan!, '平静');

      expect(calmSpan?.recognizer, isA<TapGestureRecognizer>());
      expect(riverSpan?.recognizer, isA<TapGestureRecognizer>());
      expect(nativeSpan?.recognizer, isNull);

      (calmSpan!.recognizer! as TapGestureRecognizer).onTap!();
      (riverSpan!.recognizer! as TapGestureRecognizer).onTap!();
      await tester.pump();

      expect(lookedUp, ['calm']);
      expect(ordinaryLinks, ['river|https://example.com|']);
      expect(find.byIcon(Icons.volume_up), findsNWidgets(2));
    },
  );

  testWidgets('keeps word links when TTS is unavailable', (tester) async {
    final lookedUp = <String>[];

    await tester.pumpWidget(
      wrap(
        wordExplanation: explanation('- **calm** — 平静'),
        onSpeak: (_) async {},
        onWordTap: (word) async => lookedUp.add(word),
        showTts: false,
      ),
    );
    await tester.pumpAndSettle();

    final selectable = tester.widget<SelectableText>(
      find.byType(SelectableText).first,
    );
    final calmSpan = findTextSpan(selectable.textSpan!, 'calm');
    expect(calmSpan?.recognizer, isA<TapGestureRecognizer>());
    expect(find.byIcon(Icons.volume_up), findsNothing);

    (calmSpan!.recognizer! as TapGestureRecognizer).onTap!();
    await tester.pump();
    expect(lookedUp, ['calm']);
  });

  testWidgets('skips inline phonetics but speaks each standalone bold term', (
    tester,
  ) async {
    const ipa = '/ˈkriːəsoʊt bʊʃ/';
    const phrases = [
      'robotic voice',
      'mechanical voice',
      'computerized voice',
      'monotone voice',
    ];
    final spoken = <String>[];
    await tester.pumpWidget(
      wrap(
        wordExplanation: explanation(
          [
            '**creosote bush** $ipa 指的是灌木。',
            '- desert plant/ˈdezərt plænt/ 沙漠植物',
            '## 细微区别',
            for (final phrase in phrases) '**$phrase**  \n中文说明。',
          ].join('\n\n'),
        ),
        onSpeak: (sentence) async => spoken.add(sentence),
        onWordTap: (_) async {},
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining(ipa, findRichText: true), findsOneWidget);
    final buttons = find.byIcon(Icons.volume_up);
    expect(buttons, findsNWidgets(6));
    for (var index = 0; index < 6; index++) {
      await tester.tap(buttons.at(index));
      await tester.pump();
    }
    expect(spoken, ['creosote bush', 'desert plant', ...phrases]);
  });

  testWidgets('keeps two speaker buttons and speaks their matching sentences', (
    tester,
  ) async {
    final spoken = <String>[];

    await tester.pumpWidget(
      wrap(
        wordExplanation: explanation(
          '- **First sentence.** — 第一句\n'
          '- **Second sentence.** — 第二句',
        ),
        onSpeak: (sentence) async => spoken.add(sentence),
      ),
    );

    expect(find.byIcon(Icons.volume_up), findsNWidgets(2));
    expect(
      find.textContaining('First sentence.', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('Second sentence.', findRichText: true),
      findsOneWidget,
    );

    await tester.tap(find.byIcon(Icons.volume_up).at(0));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.volume_up).at(1));
    await tester.pump();

    expect(spoken, ['First sentence.', 'Second sentence.']);
  });

  testWidgets('renders nested emphasis and speaks its plain bold run', (
    tester,
  ) async {
    final spoken = <String>[];

    await tester.pumpWidget(
      wrap(
        wordExplanation: explanation(
          'Meaning: **a *b* c** here.\n\n'
          '- **a *b* c with enough words** — nested emphasis',
        ),
        onSpeak: (sentence) async => spoken.add(sentence),
      ),
    );

    expect(find.textContaining('Meaning:', findRichText: true), findsOneWidget);
    expect(find.textContaining('a b c', findRichText: true), findsWidgets);
    expect(find.byIcon(Icons.volume_up), findsNWidgets(2));

    await tester.tap(find.byIcon(Icons.volume_up).first);
    await tester.pump();
    await tester.tap(find.byIcon(Icons.volume_up).last);
    await tester.pump();

    expect(spoken, ['a b c', 'a b c with enough words']);
  });

  testWidgets(
    'speaks mixed prose and list runs in source order on a narrow screen',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final spoken = <String>[];
      const expected = [
        'overestimate',
        'overvalue',
        'I really appreciate it.',
        'calm',
        'calm is useful.',
        'over appreciate',
      ];
      const markdown =
          '接近 **overestimate** 或 **overvalue**，更自然的是 '
          '**I really appreciate it.**\n'
          '- **calm**：平静\n'
          '  calm is useful. —— 平静很有用。\n'
          '注意，over appreciate 通常不写成两个词。';

      await tester.pumpWidget(
        wrap(
          wordExplanation: explanation(markdown),
          onSpeak: (sentence) async => spoken.add(sentence),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.volume_up), findsNWidgets(expected.length));
      await expectLater(
        find.byType(TtsMarkdownWidget),
        matchesGoldenFile('goldens/tts_markdown_overappreciate.png'),
      );

      for (var index = 0; index < expected.length; index++) {
        await tester.tap(find.byIcon(Icons.volume_up).at(index));
        await tester.pump();
      }
      expect(spoken, expected);
    },
  );

  testWidgets('keeps prose lookup links when TTS is unavailable', (
    tester,
  ) async {
    final lookedUp = <String>[];

    await tester.pumpWidget(
      wrap(
        wordExplanation: explanation(
          '接近 **overestimate** 或 **overvalue**，更自然的是 '
          '**I really appreciate it.**',
        ),
        onSpeak: (_) async {},
        onWordTap: (word) async => lookedUp.add(word),
        showTts: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.volume_up), findsNothing);
    final selectable = tester.widget<SelectableText>(
      find.byType(SelectableText).first,
    );
    final overestimate = findTextSpan(selectable.textSpan!, 'overestimate');
    expect(overestimate?.recognizer, isA<TapGestureRecognizer>());
    (overestimate!.recognizer! as TapGestureRecognizer).onTap!();
    await tester.pump();
    expect(lookedUp, ['overestimate']);
  });

  testWidgets('does not infer runs when language metadata is empty', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        wordExplanation: explanation(
          '接近 **overestimate**。',
          explanationLanguage: '',
        ),
        onSpeak: (_) async {},
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.volume_up), findsNothing);
  });

  testWidgets('does not speak a mid-line www URL', (tester) async {
    await tester.pumpWidget(
      wrap(
        wordExplanation: explanation('详见 www.example.com 文档。'),
        onSpeak: (_) async {},
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.volume_up), findsNothing);
  });

  testWidgets('speaks Cyrillic and CJK targets in English prose', (
    tester,
  ) async {
    final spoken = <String>[];

    await tester.pumpWidget(
      wrap(
        wordExplanation: explanation(
          'Say **Спасибо** to thank someone.',
          learningLanguage: 'ru',
          explanationLanguage: 'en',
        ),
        onSpeak: (sentence) async => spoken.add(sentence),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.volume_up), findsOneWidget);
    await tester.tap(find.byIcon(Icons.volume_up));
    await tester.pump();

    await tester.pumpWidget(
      wrap(
        wordExplanation: explanation(
          'Use 你好 to greet someone.',
          learningLanguage: 'zh-CN',
          explanationLanguage: 'en',
        ),
        onSpeak: (sentence) async => spoken.add(sentence),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.volume_up), findsOneWidget);
    await tester.tap(find.byIcon(Icons.volume_up));
    await tester.pump();

    expect(spoken, ['Спасибо', '你好']);
  });

  testWidgets('keeps Montreal term and example buttons inline and mapped', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final spoken = <String>[];
    const expected = [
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
    ];

    await tester.pumpWidget(
      wrap(
        wordExplanation: explanation(
          '- **Quebec**：魁北克\n'
          '  Quebec is a province in Canada. —— 魁北克是加拿大的一个省。\n'
          '- **Quebec City**：魁北克市\n'
          '  Quebec City is the capital of Quebec. —— 魁北克市是魁北克的首府。\n'
          '- **French-speaking**：讲法语的\n'
          '  French-speaking communities are common in Quebec. —— 魁北克有很多讲法语的社区。\n'
          '- **bilingual**：双语的\n'
          '  Bilingual services are common in Greater Montreal. —— 大蒙特利尔地区常见双语服务。\n'
          '- **Greater Montreal**：大蒙特利尔地区\n'
          '  Greater Montreal has a large bilingual population. —— 大蒙特利尔地区有大量双语人口。',
        ),
        onSpeak: (sentence) async => spoken.add(sentence),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.volume_up), findsNWidgets(expected.length));

    final inlineParagraphs = tester
        .widgetList<SelectableText>(find.byType(SelectableText))
        .where((text) => containsWidgetSpan(text.textSpan))
        .toList();
    expect(inlineParagraphs, isNotEmpty);
    final leaves = flattenSpans(inlineParagraphs.first.textSpan!);
    final widgetIndexes = [
      for (var index = 0; index < leaves.length; index++)
        if (leaves[index] is WidgetSpan) index,
    ];
    expect(widgetIndexes, isNotEmpty);
    for (final index in widgetIndexes) {
      var previousTextIndex = index - 1;
      while (previousTextIndex >= 0 &&
          leaves[previousTextIndex].toPlainText().trim().isEmpty) {
        previousTextIndex--;
      }
      expect(previousTextIndex, greaterThanOrEqualTo(0));
      expect(leaves[previousTextIndex], isA<TextSpan>());
      expect(leaves[previousTextIndex].toPlainText().trim(), isNotEmpty);
      expect(
        leaves.sublist(previousTextIndex + 1, index).whereType<WidgetSpan>(),
        isEmpty,
      );
    }

    await expectLater(
      find.byType(TtsMarkdownWidget),
      matchesGoldenFile('goldens/tts_markdown_montreal.png'),
    );

    for (var index = 0; index < expected.length; index++) {
      await tester.tap(find.byIcon(Icons.volume_up).at(index));
      await tester.pump();
    }

    expect(spoken, expected);
  });

  testWidgets('uses only explicit ranges for ambiguous duplicate words', (
    tester,
  ) async {
    const markdown = 'French pain means bread. English pain means suffering.';
    final spoken = <String>[];

    await tester.pumpWidget(
      wrap(
        wordExplanation: explanation(
          markdown,
          speechRanges: const [SpeechRange(start: 7, end: 11)],
        ),
        onSpeak: (sentence) async => spoken.add(sentence),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.volume_up), findsOneWidget);
    expect(find.textContaining('🔊', findRichText: true), findsNothing);
    await tester.tap(find.byIcon(Icons.volume_up));
    await tester.pump();
    expect(spoken, ['pain']);
  });

  testWidgets('honors UTF-16 ranges and strips emphasis from speech text', (
    tester,
  ) async {
    const markdown = '**pain**';
    final spoken = <String>[];

    await tester.pumpWidget(
      wrap(
        wordExplanation: explanation(
          markdown,
          speechRanges: const [SpeechRange(start: 2, end: 6)],
        ),
        onSpeak: (sentence) async => spoken.add(sentence),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.volume_up), findsOneWidget);
    final selectable = tester.widget<SelectableText>(
      find.byType(SelectableText).first,
    );
    expect(selectable.textSpan!.toPlainText(), isNot(contains('🔊')));
    await tester.tap(find.byIcon(Icons.volume_up));
    await tester.pump();
    expect(spoken, ['pain']);
  });

  testWidgets(
    'speaks accented, multiword, multiline and full-sentence ranges',
    (tester) async {
      const markdown =
          '😀 **élève modèle** /elev/\n'
          'Bonjour, Montréal.\n'
          'Je **mange** du pain.';
      final ranges = [
        SpeechRange(
          start: markdown.indexOf('élève'),
          end: markdown.indexOf('élève') + 'élève modèle'.length,
        ),
        SpeechRange(
          start: markdown.indexOf('Bonjour'),
          end: markdown.indexOf('Bonjour') + 'Bonjour, Montréal.'.length,
        ),
        SpeechRange(start: markdown.indexOf('Je'), end: markdown.length),
      ];
      final spoken = <String>[];

      await tester.pumpWidget(
        wrap(
          wordExplanation: explanation(markdown, speechRanges: ranges),
          onSpeak: (sentence) async => spoken.add(sentence),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.volume_up), findsNWidgets(3));
      for (var index = 0; index < 3; index++) {
        await tester.tap(find.byIcon(Icons.volume_up).at(index));
        await tester.pump();
      }
      expect(spoken, [
        'élève modèle',
        'Bonjour, Montréal.',
        'Je mange du pain.',
      ]);
    },
  );

  testWidgets('does not inject markers into code or existing links', (
    tester,
  ) async {
    const markdown =
        '`pain` [pain](https://example.com)\n'
        '```\n'
        'pain\n'
        '```\n'
        'visible pain';
    final firstPain = markdown.indexOf('pain');
    final linkedPain = markdown.indexOf('pain', firstPain + 1);
    final fencedPain = markdown.indexOf('pain', linkedPain + 1);
    final visiblePain = markdown.lastIndexOf('pain');
    final spoken = <String>[];

    await tester.pumpWidget(
      wrap(
        wordExplanation: explanation(
          markdown,
          speechRanges: [
            SpeechRange(start: firstPain, end: firstPain + 4),
            SpeechRange(start: linkedPain, end: linkedPain + 4),
            SpeechRange(start: fencedPain, end: fencedPain + 4),
            SpeechRange(start: visiblePain, end: visiblePain + 4),
          ],
        ),
        onSpeak: (sentence) async => spoken.add(sentence),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.volume_up), findsOneWidget);
    await tester.tap(find.byIcon(Icons.volume_up));
    await tester.pump();
    expect(spoken, ['pain']);
    for (final selectable in tester.widgetList<SelectableText>(
      find.byType(SelectableText),
    )) {
      expect(selectable.textSpan?.toPlainText(), isNot(contains('🔊')));
    }
  });

  testWidgets('scopes explicit word taps to the explicit ranges', (
    tester,
  ) async {
    const markdown = 'French pain means bread. English pain means suffering.';
    final lookedUp = <String>[];

    await tester.pumpWidget(
      wrap(
        wordExplanation: explanation(
          markdown,
          speechRanges: const [SpeechRange(start: 7, end: 11)],
        ),
        onSpeak: (_) async {},
        onWordTap: (word) async => lookedUp.add(word),
        showTts: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.volume_up), findsNothing);
    final selectable = tester.widget<SelectableText>(
      find.byType(SelectableText).first,
    );
    final firstPain = findTextSpan(selectable.textSpan!, 'pain');
    expect(firstPain?.recognizer, isA<TapGestureRecognizer>());
    (firstPain!.recognizer! as TapGestureRecognizer).onTap!();
    await tester.pump();
    expect(lookedUp, ['pain']);
  });

  testWidgets(
    'empty explicit ranges disable speakers and heuristic word taps',
    (tester) async {
      final lookedUp = <String>[];

      await tester.pumpWidget(
        wrap(
          wordExplanation: explanation(
            'French pain means bread.',
            speechRanges: const [],
          ),
          onSpeak: (_) async {},
          onWordTap: (word) async => lookedUp.add(word),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.volume_up), findsNothing);
      final selectable = tester.widget<SelectableText>(
        find.byType(SelectableText).first,
      );
      expect(findTextSpan(selectable.textSpan!, 'pain')?.recognizer, isNull);
      expect(lookedUp, isEmpty);
    },
  );

  testWidgets('rebuilds the range queue when only the ranges change', (
    tester,
  ) async {
    const markdown = 'French pain means bread. English pain means suffering.';
    final spoken = <String>[];
    final first = explanation(
      markdown,
      learningLanguage: 'fr',
      speechRanges: const [SpeechRange(start: 7, end: 11)],
    );
    final second = explanation(
      markdown,
      learningLanguage: 'fr',
      speechRanges: const [SpeechRange(start: 33, end: 37)],
    );

    await tester.pumpWidget(
      wrap(
        wordExplanation: first,
        onSpeak: (sentence) async => spoken.add(sentence),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.volume_up));
    await tester.pump();

    await tester.pumpWidget(
      wrap(
        wordExplanation: second,
        onSpeak: (sentence) async => spoken.add(sentence),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.volume_up), findsOneWidget);
    final withSpeaker = tester
        .widgetList<SelectableText>(find.byType(SelectableText))
        .firstWhere((text) => containsWidgetSpan(text.textSpan));
    final leaves = flattenSpans(withSpeaker.textSpan!);
    final speakerIndex = leaves.indexWhere((span) => span is WidgetSpan);
    expect(speakerIndex, greaterThanOrEqualTo(0));
    expect(
      leaves
          .take(speakerIndex)
          .map((span) => span.toPlainText())
          .join(),
      contains('English pain'),
    );
    await tester.tap(find.byIcon(Icons.volume_up));
    await tester.pump();

    expect(spoken, ['pain', 'pain']);
  });
}
