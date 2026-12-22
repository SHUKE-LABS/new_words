import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lazy_load_indexed_stack/lazy_load_indexed_stack.dart';
import 'package:mockito/mockito.dart';
import 'package:new_words/common/constants/storage_keys.dart';
import 'package:new_words/entities/page_data.dart';
import 'package:new_words/entities/word_explanation.dart';
import 'package:new_words/common/widgets/common_input_dialog.dart';
import 'package:new_words/features/add_word/widgets/add_word_fab.dart';
import 'package:new_words/features/main_menu/presentation/main_menu_screen.dart';
import 'package:new_words/features/main_menu/utils/navigation_constants.dart';
import 'package:new_words/features/main_menu/widgets/app_bottom_navigation.dart';
import 'package:new_words/features/main_menu/widgets/app_rail_navigation.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/providers/vocabulary_provider.dart';
import 'package:new_words/services/quick_action_coordinator.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/utils/platform_info.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../providers/vocabulary_provider_test.mocks.dart';

void main() {
  setUpAll(() {
    dotenv.testLoad(fileInput: 'API_BASE_URL=https://test.example.com\n');
  });

  PageData<WordExplanation> emptyWordsPage() => PageData(
    dataList: <WordExplanation>[],
    totalCount: 0,
    pageIndex: 1,
    pageSize: 20,
  );

  Widget app(Widget child) {
    return MaterialApp(
      theme: newWordsTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );
  }

  Future<void> pumpMainMenu(
    WidgetTester tester, {
    required Size size,
    int? lastShown,
    QuickActionCoordinator? quickActionCoordinator,
  }) async {
    SharedPreferences.setMockInitialValues({
      if (lastShown != null) StorageKeys.lastAddWordShownTime: lastShown,
    });

    final service = MockVocabularyServiceV2();
    when(service.listWords(any, any)).thenAnswer((_) async => emptyWordsPage());

    await tester.binding.setSurfaceSize(size);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: VocabularyProvider(service),
        child: MaterialApp(
          theme: newWordsTheme(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: MediaQueryData(size: size),
            child: MainMenuScreen(
              quickActionCoordinator: quickActionCoordinator,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();
  }

  testWidgets('keeps the four destinations in order and starts on New Words', (
    tester,
  ) async {
    var tappedIndex = -1;

    await tester.pumpWidget(
      app(
        AppBottomNavigation(
          currentIndex: indexNewWords,
          onTap: (index) => tappedIndex = index,
        ),
      ),
    );

    final navigation = tester.widget<BottomNavigationBar>(
      find.byType(BottomNavigationBar),
    );
    expect(navigation.currentIndex, indexNewWords);
    expect(navigation.items.map((item) => item.label), [
      'New Words',
      'Memories',
      'Stories',
      'Settings',
    ]);

    await tester.tap(find.text('Settings'));
    expect(tappedIndex, indexSettings);
  });

  testWidgets('keeps rail destinations aligned with the bottom bar', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        AppRailNavigation(
          selectedIndex: indexNewWords,
          onDestinationSelected: (_) {},
        ),
      ),
    );

    final navigation = tester.widget<NavigationRail>(
      find.byType(NavigationRail),
    );
    expect(navigation.selectedIndex, indexNewWords);
    expect(
      navigation.destinations.map(
        (destination) => (destination.label as Text).data,
      ),
      ['New Words', 'Memories', 'Stories', 'Settings'],
    );
  });

  testWidgets('uses the bottom bar below 600px', (tester) async {
    await pumpMainMenu(
      tester,
      size: const Size(400, 800),
      lastShown: DateTime.now().millisecondsSinceEpoch,
    );
    addTearDown(() => tester.binding.setSurfaceSize(null));

    expect(find.byType(AppBottomNavigation), findsOneWidget);
    expect(find.byType(AppRailNavigation), findsNothing);
    expect(find.byType(AddWordFab), findsOneWidget);
  });

  testWidgets('uses a rail and keeps an empty FAB dock at 800px', (
    tester,
  ) async {
    await pumpMainMenu(
      tester,
      size: const Size(800, 800),
      lastShown: DateTime.now().millisecondsSinceEpoch,
    );
    addTearDown(() => tester.binding.setSurfaceSize(null));

    expect(find.byType(AppRailNavigation), findsOneWidget);
    expect(find.byType(AppBottomNavigation), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is SizedBox && widget.height == kBottomNavigationBarHeight,
      ),
      findsOneWidget,
    );
  });

  testWidgets('keeps New Words preloaded in the lazy shell', (tester) async {
    await pumpMainMenu(
      tester,
      size: const Size(400, 800),
      lastShown: DateTime.now().millisecondsSinceEpoch,
    );
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final stack = tester.widget<LazyLoadIndexedStack>(
      find.byType(LazyLoadIndexedStack),
    );
    expect(stack.index, indexNewWords);
    expect(stack.preloadIndexes, [indexNewWords]);
    expect(stack.children, hasLength(4));
  });

  testWidgets('does not auto-open for fresh preferences', (tester) async {
    await pumpMainMenu(tester, size: const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    expect(find.byType(CommonInputDialog), findsNothing);
  });

  testWidgets('does not auto-open for stale preferences', (tester) async {
    final tenMinutesAgo = DateTime.now()
        .subtract(const Duration(hours: 2))
        .millisecondsSinceEpoch;

    await pumpMainMenu(
      tester,
      size: const Size(400, 800),
      lastShown: tenMinutesAgo,
    );
    addTearDown(() => tester.binding.setSurfaceSize(null));

    expect(find.byType(CommonInputDialog), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt(StorageKeys.lastAddWordShownTime), tenMinutesAgo);
  });

  testWidgets('opens AddWordDialog only from the explicit FAB', (tester) async {
    await pumpMainMenu(tester, size: const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.byType(CommonInputDialog), findsOneWidget);
  });

  testWidgets('delivers a warm quick action to one focused dialog', (
    tester,
  ) async {
    final coordinator = QuickActionCoordinator(platform: PlatformInfo.android);
    coordinator.updateAuthState(initialized: true, authenticated: true);

    await pumpMainMenu(
      tester,
      size: const Size(400, 800),
      quickActionCoordinator: coordinator,
    );
    addTearDown(() => tester.binding.setSurfaceSize(null));

    coordinator.handleAction(addWordQuickActionType);
    await tester.pumpAndSettle();

    expect(find.byType(CommonInputDialog), findsOneWidget);
    final editable = tester.widget<EditableText>(find.byType(EditableText));
    expect(editable.focusNode.hasFocus, isTrue);
  });

  testWidgets(
    'delivers a cold quick action after auth and MainMenu are ready',
    (tester) async {
      final coordinator = QuickActionCoordinator(
        platform: PlatformInfo.android,
      );
      coordinator.updateAuthState(initialized: false, authenticated: false);
      coordinator.handleAction(addWordQuickActionType);

      await pumpMainMenu(
        tester,
        size: const Size(400, 800),
        quickActionCoordinator: coordinator,
      );
      addTearDown(() => tester.binding.setSurfaceSize(null));
      expect(find.byType(CommonInputDialog), findsNothing);

      coordinator.updateAuthState(initialized: true, authenticated: true);
      await tester.pumpAndSettle();

      expect(find.byType(CommonInputDialog), findsOneWidget);
      expect(find.byType(EditableText), findsOneWidget);
    },
  );

  testWidgets('keeps typed text when a second quick action arrives', (
    tester,
  ) async {
    final coordinator = QuickActionCoordinator(platform: PlatformInfo.android);
    coordinator.updateAuthState(initialized: true, authenticated: true);

    await pumpMainMenu(
      tester,
      size: const Size(400, 800),
      quickActionCoordinator: coordinator,
    );
    addTearDown(() => tester.binding.setSurfaceSize(null));

    coordinator.handleAction(addWordQuickActionType);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'typed word');

    coordinator.handleAction(addWordQuickActionType);
    await tester.pumpAndSettle();

    expect(find.byType(CommonInputDialog), findsOneWidget);
    final editable = tester.widget<EditableText>(find.byType(EditableText));
    expect(editable.controller.text, 'typed word');
  });

  testWidgets('does not stack a quick action over an open FAB dialog', (
    tester,
  ) async {
    final coordinator = QuickActionCoordinator(platform: PlatformInfo.android);
    coordinator.updateAuthState(initialized: true, authenticated: true);

    await pumpMainMenu(
      tester,
      size: const Size(400, 800),
      quickActionCoordinator: coordinator,
    );
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.byType(CommonInputDialog), findsOneWidget);

    coordinator.handleAction(addWordQuickActionType);
    await tester.pump();

    expect(find.byType(CommonInputDialog), findsOneWidget);
  });

  testWidgets('unregisters quick action delivery when MainMenu is removed', (
    tester,
  ) async {
    final coordinator = QuickActionCoordinator(platform: PlatformInfo.android);
    coordinator.updateAuthState(initialized: true, authenticated: true);

    await pumpMainMenu(
      tester,
      size: const Size(400, 800),
      quickActionCoordinator: coordinator,
    );
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: newWordsTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SizedBox.shrink(),
      ),
    );
    coordinator.handleAction(addWordQuickActionType);
    await tester.pump();

    expect(find.byType(CommonInputDialog), findsNothing);
  });
}
