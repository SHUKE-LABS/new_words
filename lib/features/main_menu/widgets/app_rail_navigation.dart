import 'package:flutter/material.dart';

import '../../../generated/app_localizations.dart';
import '../../../theme/new_words_theme.dart';

class AppRailNavigation extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onDestinationSelected;

  const AppRailNavigation({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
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
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(right: BorderSide(color: colors.line)),
      ),
      child: NavigationRail(
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        backgroundColor: colors.surface,
        groupAlignment: -1,
        labelType: NavigationRailLabelType.all,
        useIndicator: false,
        selectedIconTheme: IconThemeData(color: colors.accent),
        unselectedIconTheme: IconThemeData(color: colors.muted),
        selectedLabelTextStyle: labelStyle.copyWith(color: colors.accent),
        unselectedLabelTextStyle: labelStyle,
        destinations: [
          NavigationRailDestination(
            icon: const Icon(Icons.list_alt_outlined),
            label: Text(localizations.newWordsTab),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.memory_outlined),
            label: Text(localizations.memoriesTab),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.auto_stories_outlined),
            label: Text(localizations.storiesTab),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.settings_outlined),
            label: Text(localizations.settingsTab),
          ),
        ],
      ),
    );
  }
}
