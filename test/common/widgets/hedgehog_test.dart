import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/common/widgets/hedgehog.dart';
import 'package:new_words/theme/new_words_theme.dart';

void main() {
  test(
    'mascot assets contain no CSS variables and keep unique clip paths',
    () async {
      for (final entry
          in const {
            'assets/mascot/hedgehog_idle.svg': 'hh4-g1-idle',
            'assets/mascot/hedgehog_saying.svg': 'hh4-g2-saying',
            'assets/mascot/hedgehog_happy.svg': 'hh4-g3-happy',
          }.entries) {
        final svg = await rootBundle.loadString(entry.key);
        expect(svg, isNot(contains('var(')));
        expect(svg, contains('viewBox="0 0 120 100"'));
        expect(svg, contains('clipPath id="${entry.value}"'));
      }

      final saying = await rootBundle.loadString(
        'assets/mascot/hedgehog_saying.svg',
      );
      expect(saying, contains('>Aa</text>'));
    },
  );

  testWidgets('renders every pose and excludes the mascot from semantics', (
    tester,
  ) async {
    final semanticsHandle = tester.ensureSemantics();

    await tester.pumpWidget(
      MaterialApp(
        theme: newWordsTheme(),
        home: const Scaffold(
          body: Row(
            children: [
              Hedgehog(pose: HedgehogPose.idle, size: 96),
              Hedgehog(pose: HedgehogPose.saying, size: 96),
              Hedgehog(pose: HedgehogPose.happy, size: 96),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Hedgehog), findsNWidgets(3));
    expect(find.byType(SvgPicture), findsNWidgets(3));
    expect(
      find.descendant(
        of: find.byType(Hedgehog),
        matching: find.byType(ExcludeSemantics),
      ),
      findsNWidgets(3),
    );
    expect(find.bySemanticsLabel('Hedgehog'), findsNothing);
    semanticsHandle.dispose();
  });
}
