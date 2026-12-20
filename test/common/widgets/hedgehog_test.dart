import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/common/widgets/hedgehog.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:xml/xml.dart';

const _svgDirectories = <String>['assets/mascot', 'assets/icon/source'];

List<File> _svgFilesIn(String directoryPath) {
  final files =
      Directory(directoryPath)
          .listSync()
          .whereType<File>()
          .where((file) => file.path.endsWith('.svg'))
          .toList()
        ..sort((left, right) => left.path.compareTo(right.path));
  expect(files, isNotEmpty, reason: '$directoryPath must contain SVG assets');
  return files;
}

void main() {
  setUp(() {
    svg.cache.clear();
    svg.cache.maximumSize = 100;
  });

  test('SVG source assets keep valid rectangles and mascot viewBoxes', () {
    for (final directoryPath in _svgDirectories) {
      for (final file in _svgFilesIn(directoryPath)) {
        final document = XmlDocument.parse(file.readAsStringSync());
        final root = document.rootElement;
        expect(
          root.name.local,
          'svg',
          reason: '${file.path} must have an svg root element',
        );

        if (directoryPath == 'assets/mascot') {
          expect(
            root.getAttribute('viewBox'),
            '0 0 120 100',
            reason: '${file.path} must keep the mascot viewBox',
          );
          expect(
            root.getAttribute('width'),
            isNull,
            reason: '${file.path} must not add a root width',
          );
          expect(
            root.getAttribute('height'),
            isNull,
            reason: '${file.path} must not add a root height',
          );
        }

        for (final rect in document.findAllElements('rect')) {
          final rectDescription = '${file.path} <rect>';
          final width = double.tryParse(rect.getAttribute('width') ?? '');
          final height = double.tryParse(rect.getAttribute('height') ?? '');
          expect(
            width,
            greaterThan(0),
            reason: '$rectDescription must have a positive width',
          );
          expect(
            height,
            greaterThan(0),
            reason: '$rectDescription must have a positive height',
          );
        }
      }
    }
  });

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

  testWidgets('color mapper equality follows the substituted palette', (
    tester,
  ) async {
    final changedAccentTheme = newWordsTheme().copyWith(
      extensions: [
        NewWordsColors.light.copyWith(accent: const Color(0xFF1565C0)),
        NewWordsRadii.light,
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Column(
          children: [
            Theme(
              data: newWordsTheme(),
              child: Hedgehog(pose: HedgehogPose.idle, size: 96),
            ),
            Theme(
              data: newWordsTheme(),
              child: Hedgehog(pose: HedgehogPose.idle, size: 96),
            ),
            Theme(
              data: changedAccentTheme,
              child: Hedgehog(pose: HedgehogPose.idle, size: 96),
            ),
          ],
        ),
      ),
    );

    final mappers =
        tester
            .widgetList<SvgPicture>(find.byType(SvgPicture))
            .map(_mapperFromPicture)
            .toList();
    final firstMapper = mappers[0];
    final equalMapper = mappers[1];
    expect(equalMapper, equals(firstMapper));
    expect(equalMapper.hashCode, equals(firstMapper.hashCode));

    final differentMapper = mappers[2];
    expect(differentMapper, isNot(equals(firstMapper)));
  });

  testWidgets('dark hedgehog keeps its light palette on a circular moon', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: newWordsLightTheme(),
        darkTheme: newWordsDarkTheme(),
        themeMode: ThemeMode.dark,
        home: const Hedgehog(pose: HedgehogPose.idle, size: 96),
      ),
    );
    await _finishSvgLoad(tester);

    final disc = tester.widget<DecoratedBox>(
      find
          .ancestor(
            of: find.byType(SvgPicture),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    final decoration = disc.decoration as BoxDecoration;
    expect(decoration.shape, BoxShape.circle);
    expect(decoration.color, const Color(0xFFF4F1EA));

    final picture = tester.widget<SvgPicture>(find.byType(SvgPicture));
    final loader = picture.bytesLoader as SvgAssetLoader;
    expect(loader.theme?.currentColor, const Color(0xFF2A2D3A));
    final mapper = loader.colorMapper!;
    expect(
      mapper.substitute('', '', '', const Color(0xFFFFFFFF)),
      const Color(0xFFFFFFFF),
    );
    expect(
      mapper.substitute('', '', '', const Color(0xFF1FAF6E)),
      const Color(0xFF1FAF6E),
    );
    expect(
      mapper.substitute('', '', '', const Color(0xFFDDF5E9)),
      const Color(0xFFDDF5E9),
    );
  });

  testWidgets('light hedgehog has no moon and keeps the light mapping', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: newWordsLightTheme(),
        darkTheme: newWordsDarkTheme(),
        themeMode: ThemeMode.light,
        home: const Hedgehog(pose: HedgehogPose.idle, size: 96),
      ),
    );
    await _finishSvgLoad(tester);

    expect(
      find.ancestor(
        of: find.byType(SvgPicture),
        matching: find.byType(DecoratedBox),
      ),
      findsNothing,
    );
    final picture = tester.widget<SvgPicture>(find.byType(SvgPicture));
    final loader = picture.bytesLoader as SvgAssetLoader;
    expect(loader.theme?.currentColor, NewWordsColors.light.ink);
    final mapper = loader.colorMapper!;
    expect(
      mapper.substitute('', '', '', const Color(0xFFFFFFFF)),
      NewWordsColors.light.surface,
    );
    expect(
      mapper.substitute('', '', '', const Color(0xFF1FAF6E)),
      NewWordsColors.light.accent,
    );
    expect(
      mapper.substitute('', '', '', const Color(0xFFDDF5E9)),
      NewWordsColors.light.accentSoft,
    );
  });

  testWidgets('reuses the SVG cache when a parent rebuilds Hedgehog', (
    tester,
  ) async {
    late StateSetter rebuild;

    await tester.pumpWidget(
      MaterialApp(
        theme: newWordsTheme(),
        home: StatefulBuilder(
          builder: (context, setState) {
            rebuild = setState;
            return Hedgehog(pose: HedgehogPose.idle, size: 96);
          },
        ),
      ),
    );
    await _finishSvgLoad(tester);

    final initialCacheCount = svg.cache.count;
    expect(initialCacheCount, 1);

    for (var index = 0; index < 3; index++) {
      rebuild(() {});
      await tester.pump();
      await _finishSvgLoad(tester);
      expect(svg.cache.count, initialCacheCount);
    }
  });
}

ColorMapper _mapperFromPicture(SvgPicture picture) {
  final loader = picture.bytesLoader as SvgAssetLoader;
  return loader.colorMapper!;
}

Future<void> _finishSvgLoad(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await tester.pumpAndSettle();
}
