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
    final accent = context.newWordsPalette.accent;
    return NavigationRail(
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      labelType: NavigationRailLabelType.all,
      destinations: [
        NavigationRailDestination(
          icon: const Icon(Icons.list_alt_outlined),
          selectedIcon: Icon(Icons.list_alt_outlined, color: accent),
          label: Text(localizations.newWordsTab),
        ),
        NavigationRailDestination(
          icon: const Icon(Icons.memory_outlined),
          selectedIcon: Icon(Icons.memory_outlined, color: accent),
          label: Text(localizations.memoriesTab),
        ),
        NavigationRailDestination(
          icon: const Icon(Icons.auto_stories_outlined),
          selectedIcon: Icon(Icons.auto_stories_outlined, color: accent),
          label: Text(localizations.storiesTab),
        ),
        NavigationRailDestination(
          icon: const Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings_outlined, color: accent),
          label: Text(localizations.settingsTab),
        ),
      ],
    );
  }
}
