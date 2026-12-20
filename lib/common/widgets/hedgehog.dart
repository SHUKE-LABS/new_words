import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:new_words/theme/hedgehog_colors.dart';
import 'package:new_words/theme/new_words_theme.dart';

enum HedgehogPose { idle, saying, happy }

/// The themed NewWords hedgehog mascot.
class Hedgehog extends StatelessWidget {
  const Hedgehog({super.key, required this.pose, required this.size});

  final HedgehogPose pose;
  final double size;

  static const _assetPaths = <HedgehogPose, String>{
    HedgehogPose.idle: 'assets/mascot/hedgehog_idle.svg',
    HedgehogPose.saying: 'assets/mascot/hedgehog_saying.svg',
    HedgehogPose.happy: 'assets/mascot/hedgehog_happy.svg',
  };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = isDark ? NewWordsColors.light : context.newWordsPalette;
    final picture = SvgPicture.asset(
      _assetPaths[pose]!,
      width: size,
      height: size,
      fit: BoxFit.contain,
      theme: SvgTheme(currentColor: colors.ink),
      colorMapper: _HedgehogColorMapper(colors),
    );
    final mascot =
        isDark
            ? SizedBox.square(
              dimension: size * 1.15,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: HedgehogSourceColors.moon,
                  shape: BoxShape.circle,
                ),
                child: Center(child: picture),
              ),
            )
            : picture;

    return ExcludeSemantics(child: mascot);
  }
}

class _HedgehogColorMapper extends ColorMapper {
  const _HedgehogColorMapper(this.colors);

  final NewWordsColors colors;

  @override
  bool operator ==(Object other) {
    return other is _HedgehogColorMapper &&
        other.colors.surface == colors.surface &&
        other.colors.accent == colors.accent &&
        other.colors.accentSoft == colors.accentSoft;
  }

  @override
  int get hashCode =>
      Object.hash(colors.surface, colors.accent, colors.accentSoft);

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) {
    if (color == HedgehogSourceColors.surface) return colors.surface;
    if (color == HedgehogSourceColors.accent) return colors.accent;
    if (color == HedgehogSourceColors.accentSoft) return colors.accentSoft;
    return color;
  }
}
