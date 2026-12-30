import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:new_words/common/widgets/state_message.dart';
import 'package:new_words/features/add_word/widgets/add_word_fab.dart';
import 'package:new_words/generated/app_localizations.dart';
import 'package:new_words/theme/new_words_theme.dart';

/// The word list before the first word: a message, and an arrow to the main
/// menu's [AddWordFab].
class EmptyWordList extends StatelessWidget {
  const EmptyWordList({super.key, required this.onRefresh});

  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                StateMessage(
                  title: localizations.noWordsYet,
                  subtitle: localizations.noWordsYetHint,
                ),
                Expanded(
                  child: CustomPaint(
                    painter: AddWordArrowPainter(
                      color: context.newWordsPalette.ink,
                      windowWidth: MediaQuery.sizeOf(context).width,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Draws the arrow in the space between [StateMessage] and the bottom edge of
/// the list body, where the docked [AddWordFab] has its centre.
class AddWordArrowPainter extends CustomPainter {
  const AddWordArrowPainter({required this.color, required this.windowWidth});

  final Color color;

  /// The button is centred in the window, not in the list body, which the
  /// navigation rail pushes to the right on wide screens.
  final double windowWidth;

  static const double _minFreeHeight = 80;
  static const double _gapBelowText = 10;
  static const double _gapAboveButton = 16;

  /// The arrow for a canvas of [size], or null when there is no room for it.
  ///
  /// The shaft comes first and ends at the tip; the head is the second contour.
  Path? arrowFor(Size size) {
    const textBottom = -StateMessage.bottomPadding;
    final buttonTop = size.height - AddWordFab.size / 2;
    if (buttonTop - textBottom < _minFreeHeight) return null;

    final tip = Offset(
      size.width - windowWidth / 2,
      buttonTop - _gapAboveButton,
    );
    final height = tip.dy - (textBottom + _gapBelowText);
    Offset shaft(double dx, double dy) => tip + Offset(dx, dy) * height;
    final start = shaft(0.1, -1);
    final control1 = shaft(0.27, -0.75);
    final control2 = shaft(0.25, -0.3);

    final headScale = math.min(1.0, height / 120);
    Offset head(double dx, double dy) => tip + Offset(dx, dy) * headScale;
    final left = head(3, -20);
    final right = head(20, -7);

    return Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(
        control1.dx,
        control1.dy,
        control2.dx,
        control2.dy,
        tip.dx,
        tip.dy,
      )
      ..moveTo(left.dx, left.dy)
      ..lineTo(tip.dx, tip.dy)
      ..lineTo(right.dx, right.dy);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final arrow = arrowFor(size);
    if (arrow == null) return;
    canvas.drawPath(
      arrow,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(AddWordArrowPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.windowWidth != windowWidth;
}
