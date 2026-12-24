import 'package:flutter/material.dart';
import 'package:lazy_load_indexed_stack/lazy_load_indexed_stack.dart';
import 'package:new_words/features/main_menu/utils/navigation_constants.dart';
import 'package:new_words/features/main_menu/widgets/app_bottom_navigation.dart';
import 'package:new_words/features/main_menu/widgets/app_rail_navigation.dart';
import 'package:new_words/features/new_words_list/presentation/new_words_list_screen.dart';
import 'package:new_words/features/memories/presentation/memories_screen.dart';
import 'package:new_words/features/stories/presentation/stories_screen.dart';
import 'package:new_words/features/settings/presentation/settings_screen.dart';
import 'package:new_words/features/add_word/widgets/add_word_fab.dart';
import 'package:new_words/features/add_word/presentation/add_word_dialog.dart';
import 'package:new_words/services/quick_action_coordinator.dart';
import 'package:new_words/theme/new_words_theme.dart';
import 'package:new_words/user_session.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key, this.quickActionCoordinator});

  static const routeName = '/main-menu'; // Added routeName

  final QuickActionCoordinator? quickActionCoordinator;

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  int _selectedIndex = indexNewWords;
  late final Future<void> Function() _openQuickAddWord;

  @override
  void initState() {
    super.initState();
    _openQuickAddWord = _showQuickAddWord;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.quickActionCoordinator?.registerMainMenu(_openQuickAddWord);
    });
  }

  Future<void> _showQuickAddWord() async {
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
    await AddWordDialog.show(context);
  }

  @override
  void dispose() {
    widget.quickActionCoordinator?.unregisterMainMenu(_openQuickAddWord);
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant MainMenuScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.quickActionCoordinator == widget.quickActionCoordinator) {
      return;
    }

    oldWidget.quickActionCoordinator?.unregisterMainMenu(_openQuickAddWord);
    if (widget.quickActionCoordinator != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.quickActionCoordinator?.registerMainMenu(_openQuickAddWord);
        }
      });
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _buildPageContent(int index) {
    return LazyLoadIndexedStack(
      index: index,
      preloadIndexes: const [indexNewWords], // Only preload first page
      children: [
        NewWordsListScreen(onOpenMemories: () => _onItemTapped(indexMemories)),
        const MemoriesScreen(),
        StoriesScreen(learningLanguage: UserSession().currentLearningLanguage),
        const SettingsScreen(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 600;
    final colors = context.newWordsPalette;

    return Scaffold(
      body: Row(
        children: [
          if (isDesktop)
            AppRailNavigation(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _onItemTapped,
            ),
          Expanded(child: _buildPageContent(_selectedIndex)),
        ],
      ),
      floatingActionButton: const AddWordFab(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: !isDesktop
          ? AppBottomNavigation(
              currentIndex: _selectedIndex,
              onTap: _onItemTapped,
            )
          : DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(top: BorderSide(color: colors.line)),
              ),
              child: const SizedBox(height: kBottomNavigationBarHeight),
            ),
    );
  }
}
