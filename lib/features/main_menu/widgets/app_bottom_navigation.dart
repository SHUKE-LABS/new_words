import 'package:flutter/material.dart';

import '../../../generated/app_localizations.dart';
import '../../../theme/new_words_theme.dart';

class AppBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = context.newWordsPalette;
    final labelStyle = theme.textTheme.labelSmall!.copyWith(
      color: colors.muted,
      fontFamily: 'Nunito',
      fontSize: 10,
      fontWeight: FontWeight.w700,
      height: 1,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.line)),
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap,
        elevation: 0,
        selectedItemColor: colors.accent,
        unselectedItemColor: colors.muted,
        backgroundColor: colors.surface,
        type: BottomNavigationBarType.fixed,
        selectedFontSize: 10,
        unselectedFontSize: 10,
        selectedLabelStyle: labelStyle.copyWith(color: colors.accent),
        unselectedLabelStyle: labelStyle,
        selectedIconTheme: IconThemeData(color: colors.accent),
        unselectedIconTheme: IconThemeData(color: colors.muted),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.list_alt_outlined),
            label: localizations.newWordsTab,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.memory_outlined),
            label: localizations.memoriesTab,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.auto_stories_outlined),
            label: localizations.storiesTab,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings_outlined),
            label: localizations.settingsTab,
          ),
        ],
      ),
    );
  }
}
