import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/features/new_words_list/presentation/widgets/word_list_item.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/utils/util.dart';

void main() {
  final word = WordExplanation(
    id: 1,
    wordCollectionId: 1,
    wordText: 'hedgehog',
    learningLanguage: 'en',
    explanationLanguage: 'zh',
    markdownExplanation: 'A small spiny mammal.',
    createdAt: 1717407660,
    updatedAt: 1717407660,
  );

  Widget wrap({required Future<bool> Function(BuildContext) onDelete}) {
    var visible = true;
    return MaterialApp(
      theme: newWordsTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) {
            if (!visible) return const SizedBox.shrink();
            return WordListItem(
              key: const ValueKey('word-card'),
              word: word,
              onTap: () {},
              onDelete: (_) async {
                final result = await onDelete(context);
                if (result) setState(() => visible = false);
                return result;
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> swipeAndConfirm(
    WidgetTester tester, {
    required String button,
  }) async {
    await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delete Word'), findsOneWidget);
    await tester.tap(find.text(button));
    await tester.pumpAndSettle();
  }

  testWidgets('confirmed delete shows one success snackbar and removes row', (
    tester,
  ) async {
    var deleteCalls = 0;
    await tester.pumpWidget(
      wrap(
        onDelete: (context) async {
          deleteCalls++;
          Util.showInfo(
            ScaffoldMessenger.of(context),
            'Word deleted successfully',
          );
          return true;
        },
      ),
    );

    await swipeAndConfirm(tester, button: 'Delete');

    expect(deleteCalls, 1);
    expect(find.byType(WordListItem), findsNothing);
    expect(find.text('Word deleted successfully'), findsOneWidget);
  });

  testWidgets('failed delete keeps row and shows only failure snackbar', (
    tester,
  ) async {
    var deleteCalls = 0;
    await tester.pumpWidget(
      wrap(
        onDelete: (context) async {
          deleteCalls++;
          Util.showError(
            ScaffoldMessenger.of(context),
            AppLocalizations.of(context)!.failedToDeleteWord,
          );
          return false;
        },
      ),
    );

    await swipeAndConfirm(tester, button: 'Delete');

    expect(deleteCalls, 1);
    expect(find.byType(WordListItem), findsOneWidget);
    expect(find.text('Failed to delete word'), findsOneWidget);
    expect(find.text('Word deleted successfully'), findsNothing);
  });

  testWidgets('cancel does not call delete and keeps row', (tester) async {
    var deleteCalls = 0;
    await tester.pumpWidget(
      wrap(
        onDelete: (_) async {
          deleteCalls++;
          return true;
        },
      ),
    );

    await swipeAndConfirm(tester, button: 'Cancel');

    expect(deleteCalls, 0);
    expect(find.byType(WordListItem), findsOneWidget);
  });
}
