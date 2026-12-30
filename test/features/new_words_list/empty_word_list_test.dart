import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/entities/page_data.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/add_word/widgets/add_word_fab.dart';
import 'package:new_words/features/main_menu/presentation/main_menu_screen.dart';
import 'package:new_words/features/new_words_list/presentation/widgets/empty_word_list.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../providers/vocabulary_provider_test.mocks.dart';

void main() {
  late MockVocabularyServiceV2 service;

  setUpAll(() {
    dotenv.testLoad(fileInput: 'API_BASE_URL=https://test.example.com\n');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    service = MockVocabularyServiceV2();
    when(service.listWords(any, any)).thenAnswer(
      (_) async => PageData<WordExplanation>(
        dataList: [],
        totalCount: 0,
        pageIndex: 1,
        pageSize: 20,
      ),
    );
  });

  final arrow = find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter is AddWordArrowPainter,
  );

  Future<void> pumpEmptyList(
    WidgetTester tester, {
    Size size = const Size(360, 800),
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
    double textScale = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: VocabularyProvider(service),
        child: MaterialApp(
          theme: newWordsLightTheme(),
          darkTheme: newWordsDarkTheme(),
          themeMode: themeMode,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MainMenuScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Both ends of the shaft, in window coordinates.
  ({Offset start, Offset tip}) shaft(WidgetTester tester) {
    final painter =
        tester.widget<CustomPaint>(arrow).painter! as AddWordArrowPainter;
    final box = tester.renderObject<RenderBox>(arrow);
    final metric = painter.arrowFor(box.size)!.computeMetrics().first;
    return (
      start: box.localToGlobal(metric.getTangentForOffset(0)!.position),
      tip: box.localToGlobal(
        metric.getTangentForOffset(metric.length)!.position,
      ),
    );
  }

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('shows title, hint and arrow in ${locale.languageCode}', (
      tester,
    ) async {
      final localizations = lookupAppLocalizations(locale);
      await pumpEmptyList(tester, locale: locale);

      expect(find.text(localizations.noWordsYet), findsOneWidget);
      expect(find.text(localizations.noWordsYetHint), findsOneWidget);
      expect(arrow, paints..path(style: PaintingStyle.stroke));
      expect(find.text(localizations.refreshListButton), findsNothing);
    });
  }

  for (final size in const [Size(320, 568), Size(360, 800), Size(1024, 768)]) {
    testWidgets('the arrow runs from the hint to the + button at $size', (
      tester,
    ) async {
      await pumpEmptyList(tester, size: size);

      final button = tester.getRect(find.byType(AddWordFab));
      final hint = tester.getRect(find.text('Tap + to add your first word'));
      final (:start, :tip) = shaft(tester);

      expect(button.top - tip.dy, inInclusiveRange(8, 24));
      expect(tip.dx, inInclusiveRange(button.left, button.right));
      expect(start.dy, greaterThan(hint.bottom));
      expect(start.dy, lessThan(tip.dy));
    });

    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets(
        'nothing overflows at $size, 1.5 text, ${locale.languageCode}',
        (tester) async {
          await pumpEmptyList(
            tester,
            size: size,
            locale: locale,
            textScale: 1.5,
          );

          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('hides the arrow when less than 80 px is free', (tester) async {
    double freeHeight() =>
        tester.getRect(find.byType(AddWordFab)).top -
        tester.getRect(find.text('Tap + to add your first word')).bottom;

    // The message is centred, so 2 px of window height is 1 px below the hint.
    await pumpEmptyList(tester);
    final heightAt80 = 800 - 2 * (freeHeight() - 80);

    await pumpEmptyList(tester, size: Size(360, heightAt80 + 2));
    expect(freeHeight(), closeTo(81, 0.01));
    expect(arrow, paints..path());

    await pumpEmptyList(tester, size: Size(360, heightAt80 - 2));
    expect(freeHeight(), closeTo(79, 0.01));
    expect(arrow, paintsNothing);
  });

  testWidgets('scrolls instead of overflowing in a very short window', (
    tester,
  ) async {
    await pumpEmptyList(tester, size: const Size(320, 260), textScale: 1.5);

    expect(tester.takeException(), isNull);
    expect(arrow, paintsNothing);
  });

  for (final (mode, colors) in [
    (ThemeMode.light, NewWordsColors.light),
    (ThemeMode.dark, NewWordsColors.dark),
  ]) {
    testWidgets('draws the arrow in the ${mode.name} ink', (tester) async {
      await pumpEmptyList(tester, themeMode: mode);

      expect(arrow, paints..path(color: colors.ink, strokeWidth: 2));
    });
  }

  testWidgets('gives screen readers the message and no arrow', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpEmptyList(tester);

    final labels = <String>[];
    tester.getSemantics(find.text('No words added yet')).parent!.visitChildren((
      node,
    ) {
      labels.add(node.label);
      return true;
    });
    expect(labels, ['No words added yet', 'Tap + to add your first word']);
    semantics.dispose();
  });
}
