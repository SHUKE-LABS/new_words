import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:new_words/common/widgets/hedgehog.dart';
import 'package:new_words/features/practice/utils/listening_scorer.dart';
import 'package:new_words/features/stories/controllers/story_audio_controller.dart';
import 'package:new_words/theme/new_words_theme.dart';

/// The shared progress treatment used by Listen and Speak.
class PracticeProgress extends StatelessWidget {
  const PracticeProgress({
    super.key,
    required this.position,
    required this.total,
  });

  final int position;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = context.newWordsPalette;
    final radii = context.newWordsRadii;
    final value = total == 0 ? 0.0 : position / total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.accentSoft,
            borderRadius: radii.pill,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            child: Text(
              '$position / $total',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: colors.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: radii.pill,
          child: LinearProgressIndicator(
            minHeight: 4,
            value: value,
            backgroundColor: colors.line,
            valueColor: AlwaysStoppedAnimation<Color>(colors.accent),
          ),
        ),
      ],
    );
  }
}

/// The accent-soft audio row shared by both practice modes.
class PracticePlayRow extends StatelessWidget {
  const PracticePlayRow({
    super.key,
    required this.label,
    required this.replay,
    required this.onPressed,
    required this.isPlaying,
    required this.rate,
    required this.onRateChanged,
    required this.speedTooltip,
  });

  final String label;
  final bool replay;
  final VoidCallback? onPressed;
  final bool isPlaying;
  final double rate;
  final ValueChanged<double> onRateChanged;
  final String speedTooltip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.newWordsPalette;
    final radii = context.newWordsRadii;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.accentSoft,
        borderRadius: radii.card,
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            Semantics(
              button: true,
              enabled: onPressed != null,
              label: label,
              child: IconButton(
                tooltip: label,
                onPressed: onPressed,
                style: IconButton.styleFrom(
                  backgroundColor: colors.accent,
                  foregroundColor: colors.surface,
                  disabledBackgroundColor: colors.accent.withValues(alpha: .4),
                  disabledForegroundColor: colors.surface.withValues(alpha: .7),
                  fixedSize: const Size(38, 38),
                  padding: EdgeInsets.zero,
                ),
                icon: Icon(replay ? Icons.replay : Icons.play_arrow, size: 19),
              ),
            ),
            const SizedBox(width: 4),
            // Keep the localized Play/Replay label visible for the existing
            // practice affordance while the circular icon remains the primary
            // control. Its semantics are supplied by the icon above.
            ExcludeSemantics(
              child: TextButton(
                onPressed: onPressed,
                style: TextButton.styleFrom(
                  foregroundColor: colors.accent,
                  minimumSize: Size.zero,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.accent,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            const Expanded(child: _PracticeWave()),
            const SizedBox(width: 8),
            PopupMenuButton<double>(
              tooltip: speedTooltip,
              initialValue: rate,
              onSelected: onRateChanged,
              itemBuilder:
                  (context) =>
                      StoryAudioController.rateOptions
                          .map(
                            (option) => PopupMenuItem<double>(
                              value: option,
                              child: Text(_formatPracticeRate(option)),
                            ),
                          )
                          .toList(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Text(
                  _formatPracticeRate(rate),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            if (isPlaying) ...[
              const SizedBox(width: 4),
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.accent,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PracticeWave extends StatelessWidget {
  const _PracticeWave();

  static const _heights = <double>[.30, .70, .45, .95, .60, .80, .35, .65, .25];

  @override
  Widget build(BuildContext context) {
    final color = context.newWordsPalette.accent;

    return SizedBox(
      height: 26,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          for (final height in _heights)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1.5),
                child: FractionallySizedBox(
                  heightFactor: height,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: .55),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A circular action with a localized label beside it.
class PracticeRoundAction extends StatelessWidget {
  const PracticeRoundAction({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          enabled: onPressed != null,
          label: label,
          child: FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: backgroundColor,
              foregroundColor: foregroundColor,
              disabledBackgroundColor: backgroundColor.withValues(alpha: .4),
              disabledForegroundColor: foregroundColor.withValues(alpha: .7),
              shape: const CircleBorder(),
              minimumSize: const Size(48, 48),
              fixedSize: const Size(48, 48),
              padding: EdgeInsets.zero,
            ),
            child: Icon(icon, size: 21),
          ),
        ),
        const SizedBox(width: 4),
        ExcludeSemantics(
          child: TextButton(
            onPressed: onPressed,
            style: TextButton.styleFrom(
              foregroundColor: backgroundColor,
              minimumSize: Size.zero,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: backgroundColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A themed result card with the optional one-hop success animation.
class PracticeFeedbackCard extends StatefulWidget {
  const PracticeFeedbackCard({
    super.key,
    required this.pose,
    required this.headline,
    required this.headlineColor,
    required this.backgroundColor,
    required this.details,
    this.celebrate = false,
  });

  final HedgehogPose pose;
  final String headline;
  final Color headlineColor;
  final Color backgroundColor;
  final Widget details;
  final bool celebrate;

  @override
  State<PracticeFeedbackCard> createState() => _PracticeFeedbackCardState();
}

class _PracticeFeedbackCardState extends State<PracticeFeedbackCard>
    with SingleTickerProviderStateMixin {
  AnimationController? _hop;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncHop();
  }

  @override
  void didUpdateWidget(PracticeFeedbackCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncHop();
  }

  void _syncHop() {
    final shouldAnimate =
        widget.celebrate && !MediaQuery.disableAnimationsOf(context);
    if (!shouldAnimate) {
      _hop?.dispose();
      _hop = null;
      return;
    }
    if (_hop != null) return;

    _hop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..forward();
  }

  @override
  void dispose() {
    _hop?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radii = context.newWordsRadii;
    final animation = _hop ?? const AlwaysStoppedAnimation<double>(0);

    return DecoratedBox(
      key: const ValueKey('practice_feedback_card'),
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        borderRadius: radii.card,
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: animation,
              builder: (context, child) {
                final offset = -8 * math.sin(math.pi * animation.value);
                return Transform.translate(
                  key: const ValueKey('practice_feedback_hop'),
                  offset: Offset(0, offset),
                  child: child,
                );
              },
              child: Hedgehog(pose: widget.pose, size: 48),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.headline,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: widget.headlineColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  widget.details,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The diff treatment shared by listening and speaking feedback.
class PracticeDiff extends StatelessWidget {
  const PracticeDiff({super.key, required this.diff, required this.metric});

  final List<DiffSegment> diff;
  final ScoringMetric metric;

  @override
  Widget build(BuildContext context) {
    final colors = context.newWordsPalette;
    final separator = metric == ScoringMetric.character ? '' : ' ';
    final base = Theme.of(context).textTheme.bodyMedium;

    return Text.rich(
      TextSpan(
        children: [
          for (final (index, segment) in diff.indexed) ...[
            if (index > 0 && separator.isNotEmpty) TextSpan(text: separator),
            TextSpan(
              text: segment.text,
              style: switch (segment.kind) {
                DiffKind.same => base,
                DiffKind.missing => base?.copyWith(
                  color: colors.ink,
                  backgroundColor: colors.successBackground,
                  decoration: TextDecoration.underline,
                  decorationColor: colors.ink,
                ),
                DiffKind.extra => base?.copyWith(
                  color: colors.danger,
                  decoration: TextDecoration.lineThrough,
                  decorationColor: colors.danger,
                ),
              },
            ),
          ],
        ],
      ),
    );
  }
}

class PracticeDiffLegend extends StatelessWidget {
  const PracticeDiffLegend({
    super.key,
    required this.missingLabel,
    required this.extraLabel,
  });

  final String missingLabel;
  final String extraLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.newWordsPalette;
    final small = Theme.of(context).textTheme.bodySmall;

    return Wrap(
      spacing: 16,
      children: [
        Text(
          missingLabel,
          style: small?.copyWith(
            color: colors.ink,
            backgroundColor: colors.successBackground,
            decoration: TextDecoration.underline,
            decorationColor: colors.ink,
          ),
        ),
        Text(
          extraLabel,
          style: small?.copyWith(
            color: colors.danger,
            decoration: TextDecoration.lineThrough,
            decorationColor: colors.danger,
          ),
        ),
      ],
    );
  }
}

class PracticeSummaryHeader extends StatelessWidget {
  const PracticeSummaryHeader({
    super.key,
    required this.pose,
    required this.title,
    required this.score,
  });

  final HedgehogPose pose;
  final String title;
  final String score;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Hedgehog(pose: pose, size: 64),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(score, style: theme.textTheme.titleMedium),
            ],
          ),
        ),
      ],
    );
  }
}

class PracticeSummaryItem extends StatelessWidget {
  const PracticeSummaryItem({
    super.key,
    required this.isPass,
    required this.text,
  });

  final bool isPass;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.newWordsPalette;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          isPass ? Icons.check_circle : Icons.cancel_outlined,
          size: 18,
          color: isPass ? colors.accent : colors.muted,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    );
  }
}

String _formatPracticeRate(double rate) =>
    '${rate.toStringAsFixed(rate == rate.roundToDouble() ? 1 : 2)}x';
