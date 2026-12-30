import 'package:flutter/material.dart';
import 'package:new_words/common/widgets/hedgehog.dart';
import 'package:new_words/theme/new_words_theme.dart';

enum StateMessageVariant { empty, error }

/// Centered empty/error/blocked content shared by the feature screens.
class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
    this.variant = StateMessageVariant.empty,
    this.pose = HedgehogPose.idle,
    this.mascotSize = 96,
  });

  /// Space kept below the content.
  static const double bottomPadding = 40;

  final String title;
  final String? subtitle;
  final Widget? action;
  final StateMessageVariant variant;
  final HedgehogPose pose;
  final double mascotSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.newWordsPalette;
    final titleStyle = theme.textTheme.titleSmall?.copyWith(
      color: variant == StateMessageVariant.error ? colors.warn : colors.ink,
      fontWeight: FontWeight.w800,
    );

    return Center(
      child: Padding(
        padding: const EdgeInsets.only(
          left: 24,
          right: 24,
          bottom: bottomPadding,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Hedgehog(pose: pose, size: mascotSize),
            const SizedBox(height: 6),
            Text(title, textAlign: TextAlign.center, style: titleStyle),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(color: colors.muted),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 8), action!],
          ],
        ),
      ),
    );
  }
}
