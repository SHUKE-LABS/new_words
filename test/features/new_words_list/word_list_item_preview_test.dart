import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/new_words_list/presentation/widgets/word_list_item.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/theme/new_words_theme.dart';

void main() {
  Future<void> pumpCard(
    WidgetTester tester, {
    required String word,
    required String markdown,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: newWordsTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: WordListItem(
            word: WordExplanation(
              id: 1,
              wordCollectionId: 1,
              wordText: word,
              learningLanguage: 'en',
              explanationLanguage: 'zh',
              markdownExplanation: markdown,
              createdAt: 1717407660,
              updatedAt: 1717407660,
            ),
            onTap: () {},
          ),
        ),
      ),
    );
  }

  /// Checks the preview's text and that only [title] is bold, all at body size.
  void expectPreview(WidgetTester tester, String title, String rest) {
    final finder = find.text('$title$rest', findRichText: true);
    expect(finder, findsOneWidget);
    expect(find.byType(MarkdownBody), findsNothing);

    final bodySize = newWordsTheme().textTheme.bodyMedium!.fontSize;
    final bold = StringBuffer();
    final regular = StringBuffer();
    void visit(InlineSpan span, TextStyle inherited) {
      final style = inherited.merge(span.style);
      final text = (span as TextSpan).text;
      if (text != null) {
        expect(style.fontSize, bodySize);
        (style.fontWeight == FontWeight.bold ? bold : regular).write(text);
      }
      for (final child in span.children ?? const <InlineSpan>[]) {
        visit(child, style);
      }
    }

    visit(tester.widget<RichText>(finder).text, const TextStyle());
    expect(bold.toString(), title);
    expect(regular.toString(), rest);
  }

  testWidgets('previews the first meaning of an English explanation', (
    tester,
  ) async {
    await pumpCard(
      tester,
      word: 'sobremesa',
      markdown:
          '**sobremesa**\n\n/so.βɾeˈme.sa/\n\n## Meanings\n'
          '### Talking after a meal\n'
          'The time you stay at the table after eating, chatting with family '
          'or friends.\n\n'
          '### Early afternoon\nThe slot right after lunch.\n\n'
          '## Examples\n1. La sobremesa duró hasta las seis.',
    );

    const title = 'Talking after a meal';
    const rest = ' The time you stay at the table after eating, chatting with ';
    expect('$title$rest'.length, 80);
    expectPreview(tester, title, '$rest...');
    expect(find.textContaining('sobremesa', findRichText: true), findsOne);
  });

  testWidgets('previews the first meaning of a Chinese explanation', (
    tester,
  ) async {
    await pumpCard(
      tester,
      word: 'linger',
      markdown:
          '**linger**\r\n\r\n/ˈlɪŋ.ɡər/\r\n\r\n## 释义\r\n'
          '### 逗留，迟迟不走\r\n该走了却还待着，舍不得离开。\r\n\r\n'
          '### 久久不散\r\n气味、感觉、回忆在事情过去后还留着。\r\n\r\n'
          '## 例句\r\n1. The smell of coffee lingered.',
    );

    expectPreview(tester, '逗留，迟迟不走', ' 该走了却还待着，舍不得离开。');
    expect(find.textContaining('linger', findRichText: true), findsOne);
  });

  testWidgets('cuts a title longer than the preview without splitting emoji', (
    tester,
  ) async {
    await pumpCard(
      tester,
      word: 'long',
      markdown: '### ${'a' * 79}👩‍👩‍👧tail\nText',
    );

    expectPreview(tester, '${'a' * 79}👩‍👩‍👧', '...');
  });

  for (final (name, markdown, preview) in [
    ('short unstructured', '**linger**：逗留。', '**linger**：逗留。'),
    (
      'long unstructured',
      '**linger**\n\n## Meaning\n${'a' * 80}',
      '**linger**\n\n## Meaning\n${'a' * 57}...',
    ),
    ('meaning without text', '### Title\n\n## Next', '### Title\n\n## Next'),
  ]) {
    testWidgets('keeps the Markdown preview: $name', (tester) async {
      await pumpCard(tester, word: 'linger', markdown: markdown);

      expect(
        tester.widget<MarkdownBody>(find.byType(MarkdownBody)).data,
        preview,
      );
    });
  }
}
