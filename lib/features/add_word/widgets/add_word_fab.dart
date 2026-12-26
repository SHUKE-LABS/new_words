import 'package:flutter/material.dart';
import 'package:new_words/features/add_word/presentation/add_word_dialog.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/theme/new_words_theme.dart';

/// Shared floating action button for adding new words
///
/// This widget provides a consistent accent FAB across the app that opens the
/// AddWordDialog when tapped.
class AddWordFab extends StatelessWidget {
  /// Diameter of the button.
  static const double size = 50;

  final bool replacePage;

  const AddWordFab({super.key, this.replacePage = false});

  @override
  Widget build(BuildContext context) {
    final colors = context.newWordsPalette;

    return Material(
      color: Colors.transparent,
      elevation: 6,
      shadowColor: colors.accent.withValues(alpha: 0.45),
      shape: const CircleBorder(),
      child: SizedBox(
        width: size,
        height: size,
        child: FloatingActionButton(
          onPressed:
              () => AddWordDialog.show(context, replacePage: replacePage),
          tooltip: AppLocalizations.of(context)!.addNewWordTooltip,
          backgroundColor: colors.accent,
          foregroundColor: colors.surface,
          elevation: 0,
          highlightElevation: 0,
          shape: const CircleBorder(),
          child: const Icon(Icons.add, size: 24),
        ),
      ),
    );
  }
}
