import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/word_detail/widgets/tts_markdown_builder.dart';
import 'package:new_words/theme/new_words_theme.dart';

void main() {
  setUpAll(() async {
    final nunito =
        FontLoader('Nunito')
          ..addFont(rootBundle.load('assets/fonts/Nunito-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Nunito-Bold.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Nunito-ExtraBold.ttf'));
    await nunito.load();
  });

  WordExplanation explanation(String markdown) {
    return WordExplanation(
      id: 1,
      wordCollectionId: 1,
      wordText: 'test',
      learningLanguage: 'en',
      explanationLanguage: 'zh',
      markdownExplanation: markdown,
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

  TextSpan? findTextSpan(InlineSpan span, String text) {
    if (span is! TextSpan) return null;
    if (span.text == text) return span;

    for (final child in span.children ?? const <InlineSpan>[]) {
      final match = findTextSpan(child, text);
      if (match != null) return match;
    }
    return null;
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
    expect(find.byIcon(Icons.volume_up), findsOneWidget);

    await tester.tap(find.byIcon(Icons.volume_up));
    await tester.pump();

    expect(spoken, ['a b c with enough words']);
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

    final inlineParagraphs =
        tester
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
}
