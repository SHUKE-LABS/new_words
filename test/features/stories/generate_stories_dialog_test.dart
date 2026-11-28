import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:new_words/apis/stories_api_v2.dart';
import 'package:new_words/features/stories/presentation/widgets/generate_stories_dialog.dart';
import 'package:new_words/providers/stories_provider.dart';
import 'package:new_words/services/stories_service_v2.dart';
import 'package:provider/provider.dart';

import '../../mocks/mock_app_logger.dart';

void main() {
  setUpAll(() {
    dotenv.testLoad(fileInput: 'API_BASE_URL=https://test.example.com\n');
  });

  testWidgets('story source radio reveals and hides custom words', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final provider = StoriesProvider(
      StoriesServiceV2(
        storiesApi: StoriesApiV2(Dio()),
        logger: MockAppLogger(),
      ),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: Scaffold(body: GenerateStoriesDialog())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Use Recent Vocabulary'), findsOneWidget);
    expect(find.text('Words (comma-separated)'), findsNothing);

    final customWordsRadio = find.byWidgetPredicate(
      (widget) => widget is Radio<bool> && widget.value == true,
    );
    await tester.tap(customWordsRadio);
    await tester.pump();

    expect(find.text('Words (comma-separated)'), findsOneWidget);

    final recentWordsRadio = find.byWidgetPredicate(
      (widget) => widget is Radio<bool> && widget.value == false,
    );
    await tester.tap(recentWordsRadio);
    await tester.pump();

    expect(find.text('Words (comma-separated)'), findsNothing);
  });
}
