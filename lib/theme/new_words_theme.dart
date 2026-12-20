import 'package:flutter/material.dart';

/// The semantic palette used by New Words.
@immutable
class NewWordsColors extends ThemeExtension<NewWordsColors> {
  const NewWordsColors({
    required this.background,
    required this.surface,
    required this.card,
    required this.ink,
    required this.muted,
    required this.line,
    required this.tagBackground,
    required this.accent,
    required this.accentSoft,
    required this.warn,
    required this.warnBackground,
    required this.danger,
    required this.successBackground,
    required this.cardShadow,
  });

  static const light = NewWordsColors(
    background: Color(0xFFF6F7FB),
    surface: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF2A2D3A),
    muted: Color(0xFF8B90A0),
    line: Color(0xFFE7E9F0),
    tagBackground: Color(0xFFF1F2F7),
    accent: Color(0xFF1FAF6E),
    accentSoft: Color(0xFFDDF5E9),
    warn: Color(0xFFC2610C),
    warnBackground: Color(0xFFFFF4E5),
    danger: Color(0xFFB42318),
    successBackground: Color(0xFFC9F0DA),
    cardShadow: Color(0x0D2A2D3A),
  );

  static const dark = NewWordsColors(
    background: Color(0xFF15171E),
    surface: Color(0xFF1D2029),
    card: Color(0xFF222632),
    ink: Color(0xFFE9EAF0),
    muted: Color(0xFFA0A5B5),
    line: Color(0xFF323644),
    tagBackground: Color(0xFF292D38),
    accent: Color(0xFF3DD68C),
    accentSoft: Color(0xFF1C3A2C),
    warn: Color(0xFFF0A050),
    warnBackground: Color(0xFF3A2D1B),
    danger: Color(0xFFFF8073),
    successBackground: Color(0xFF22482F),
    cardShadow: Color(0x33000000),
  );

  final Color background;
  final Color surface;
  final Color card;
  final Color ink;
  final Color muted;
  final Color line;
  final Color tagBackground;
  final Color accent;
  final Color accentSoft;
  final Color warn;
  final Color warnBackground;
  final Color danger;
  final Color successBackground;
  final Color cardShadow;

  @override
  NewWordsColors copyWith({
    Color? background,
    Color? surface,
    Color? card,
    Color? ink,
    Color? muted,
    Color? line,
    Color? tagBackground,
    Color? accent,
    Color? accentSoft,
    Color? warn,
    Color? warnBackground,
    Color? danger,
    Color? successBackground,
    Color? cardShadow,
  }) {
    return NewWordsColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      card: card ?? this.card,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      line: line ?? this.line,
      tagBackground: tagBackground ?? this.tagBackground,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      warn: warn ?? this.warn,
      warnBackground: warnBackground ?? this.warnBackground,
      danger: danger ?? this.danger,
      successBackground: successBackground ?? this.successBackground,
      cardShadow: cardShadow ?? this.cardShadow,
    );
  }

  @override
  NewWordsColors lerp(covariant NewWordsColors? other, double t) {
    if (other == null) return this;
    return NewWordsColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      card: Color.lerp(card, other.card, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      line: Color.lerp(line, other.line, t)!,
      tagBackground: Color.lerp(tagBackground, other.tagBackground, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      warn: Color.lerp(warn, other.warn, t)!,
      warnBackground: Color.lerp(warnBackground, other.warnBackground, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      successBackground:
          Color.lerp(successBackground, other.successBackground, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
    );
  }
}

/// Named radii keep widget-level shapes aligned with the theme.
@immutable
class NewWordsRadii extends ThemeExtension<NewWordsRadii> {
  const NewWordsRadii({
    required this.card,
    required this.dialog,
    required this.input,
    required this.pill,
    required this.bottomSheet,
  });

  static const light = NewWordsRadii(
    card: BorderRadius.all(Radius.circular(18)),
    dialog: BorderRadius.all(Radius.circular(24)),
    input: BorderRadius.all(Radius.circular(16)),
    pill: BorderRadius.all(Radius.circular(999)),
    bottomSheet: BorderRadius.only(
      bottomLeft: Radius.circular(16),
      bottomRight: Radius.circular(16),
    ),
  );

  final BorderRadius card;
  final BorderRadius dialog;
  final BorderRadius input;
  final BorderRadius pill;
  final BorderRadius bottomSheet;

  @override
  NewWordsRadii copyWith({
    BorderRadius? card,
    BorderRadius? dialog,
    BorderRadius? input,
    BorderRadius? pill,
    BorderRadius? bottomSheet,
  }) {
    return NewWordsRadii(
      card: card ?? this.card,
      dialog: dialog ?? this.dialog,
      input: input ?? this.input,
      pill: pill ?? this.pill,
      bottomSheet: bottomSheet ?? this.bottomSheet,
    );
  }

  @override
  NewWordsRadii lerp(covariant NewWordsRadii? other, double t) {
    if (other == null) return this;
    return NewWordsRadii(
      card: BorderRadius.lerp(card, other.card, t)!,
      dialog: BorderRadius.lerp(dialog, other.dialog, t)!,
      input: BorderRadius.lerp(input, other.input, t)!,
      pill: BorderRadius.lerp(pill, other.pill, t)!,
      bottomSheet: BorderRadius.lerp(bottomSheet, other.bottomSheet, t)!,
    );
  }
}

extension NewWordsThemeData on ThemeData {
  NewWordsColors get newWordsPalette =>
      extension<NewWordsColors>() ?? NewWordsColors.light;

  NewWordsRadii get newWordsRadii =>
      extension<NewWordsRadii>() ?? NewWordsRadii.light;
}

extension NewWordsThemeContext on BuildContext {
  NewWordsColors get newWordsPalette => Theme.of(this).newWordsPalette;

  NewWordsRadii get newWordsRadii => Theme.of(this).newWordsRadii;
}

ThemeData newWordsTheme({
  NewWordsColors colors = NewWordsColors.light,
  Brightness brightness = Brightness.light,
}) {
  final radii = NewWordsRadii.light;
  final textTheme = TextTheme(
    headlineLarge: TextStyle(
      color: colors.ink,
      fontFamily: 'Baloo 2',
      fontSize: 32,
      fontWeight: FontWeight.w800,
      height: 1.1,
    ),
    headlineSmall: TextStyle(
      color: colors.ink,
      fontFamily: 'Baloo 2',
      fontSize: 24,
      fontWeight: FontWeight.w800,
      height: 1.2,
    ),
    titleLarge: TextStyle(
      color: colors.ink,
      fontFamily: 'Baloo 2',
      fontSize: 24,
      fontWeight: FontWeight.w800,
      height: 1.1,
    ),
    titleMedium: TextStyle(
      color: colors.ink,
      fontFamily: 'Baloo 2',
      fontSize: 17,
      fontWeight: FontWeight.w800,
      height: 1.3,
    ),
    titleSmall: TextStyle(
      color: colors.ink,
      fontFamily: 'Baloo 2',
      fontSize: 15,
      fontWeight: FontWeight.w800,
      height: 1.3,
    ),
    bodyLarge: TextStyle(
      color: colors.ink,
      fontFamily: 'Nunito',
      fontSize: 16,
      height: 1.55,
    ),
    bodyMedium: TextStyle(
      color: colors.ink,
      fontFamily: 'Nunito',
      fontSize: 14,
      height: 1.55,
    ),
    bodySmall: TextStyle(
      color: colors.muted,
      fontFamily: 'Nunito',
      fontSize: 12,
      height: 1.4,
    ),
    labelLarge: TextStyle(
      color: colors.ink,
      fontFamily: 'Nunito',
      fontSize: 14,
      fontWeight: FontWeight.w700,
      height: 1.3,
    ),
    labelMedium: TextStyle(
      color: colors.ink,
      fontFamily: 'Space Mono',
      fontSize: 11,
      fontWeight: FontWeight.w400,
      height: 1.3,
    ),
    labelSmall: TextStyle(
      color: colors.muted,
      fontFamily: 'Space Mono',
      fontSize: 10.5,
      fontWeight: FontWeight.w700,
      height: 1.3,
    ),
  );

  final colorScheme =
      brightness == Brightness.dark
          ? ColorScheme.dark(
            primary: colors.accent,
            onPrimary: colors.surface,
            primaryContainer: colors.accentSoft,
            onPrimaryContainer: colors.ink,
            secondary: colors.accent,
            onSecondary: colors.surface,
            secondaryContainer: colors.tagBackground,
            onSecondaryContainer: colors.ink,
            surface: colors.surface,
            onSurface: colors.ink,
            surfaceContainerHighest: colors.tagBackground,
            onSurfaceVariant: colors.muted,
            outline: colors.muted,
            outlineVariant: colors.line,
            error: colors.danger,
            onError: colors.surface,
            errorContainer: colors.danger.withValues(alpha: 0.1),
            onErrorContainer: colors.danger,
          )
          : ColorScheme.light(
            primary: colors.accent,
            onPrimary: colors.surface,
            primaryContainer: colors.accentSoft,
            onPrimaryContainer: colors.ink,
            secondary: colors.accent,
            onSecondary: colors.surface,
            secondaryContainer: colors.tagBackground,
            onSecondaryContainer: colors.ink,
            surface: colors.surface,
            onSurface: colors.ink,
            surfaceContainerHighest: colors.tagBackground,
            onSurfaceVariant: colors.muted,
            outline: colors.muted,
            outlineVariant: colors.line,
            error: colors.danger,
            onError: colors.surface,
            errorContainer: colors.danger.withValues(alpha: 0.1),
            onErrorContainer: colors.danger,
          );

  final roundedButtonShape = RoundedRectangleBorder(borderRadius: radii.pill);

  return ThemeData(
    brightness: brightness,
    colorScheme: colorScheme,
    primaryColor: colors.accent,
    useMaterial3: true,
    scaffoldBackgroundColor: colors.background,
    canvasColor: colors.background,
    fontFamily: 'Nunito',
    textTheme: textTheme,
    extensions: [colors, radii],
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surface,
      foregroundColor: colors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: textTheme.titleLarge,
      iconTheme: IconThemeData(color: colors.ink),
    ),
    cardTheme: CardThemeData(
      color: colors.card,
      shadowColor: colors.cardShadow,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: radii.card,
        side: BorderSide(color: colors.line),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(borderRadius: radii.dialog),
      titleTextStyle: textTheme.titleMedium,
      contentTextStyle: textTheme.bodyMedium,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: colors.tagBackground,
      selectedColor: colors.accentSoft,
      labelStyle: textTheme.bodySmall,
      secondaryLabelStyle: textTheme.bodySmall,
      shape: RoundedRectangleBorder(borderRadius: radii.pill),
      side: BorderSide(color: colors.line),
    ),
    dividerTheme: DividerThemeData(color: colors.line, thickness: 1),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colors.accent,
      foregroundColor: colors.surface,
      shape: roundedButtonShape,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: colors.ink,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: colors.surface),
      shape: RoundedRectangleBorder(borderRadius: radii.input),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: colors.surface,
      labelStyle: textTheme.bodyMedium?.copyWith(color: colors.muted),
      hintStyle: textTheme.bodyMedium?.copyWith(color: colors.muted),
      errorStyle: textTheme.bodySmall?.copyWith(color: colors.danger),
      border: OutlineInputBorder(
        borderRadius: radii.input,
        borderSide: BorderSide(color: colors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radii.input,
        borderSide: BorderSide(color: colors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radii.input,
        borderSide: BorderSide(color: colors.accent, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radii.input,
        borderSide: BorderSide(color: colors.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radii.input,
        borderSide: BorderSide(color: colors.danger, width: 2),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colors.accent,
        foregroundColor: colors.surface,
        shape: roundedButtonShape,
        textStyle: textTheme.labelLarge,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: colors.accent,
        foregroundColor: colors.surface,
        shape: roundedButtonShape,
        textStyle: textTheme.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.accent,
        side: BorderSide(color: colors.accent),
        shape: roundedButtonShape,
        textStyle: textTheme.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colors.accent,
        shape: roundedButtonShape,
        textStyle: textTheme.labelLarge,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStatePropertyAll(colors.ink),
        side: WidgetStatePropertyAll(BorderSide(color: colors.line)),
        shape: WidgetStatePropertyAll(roundedButtonShape),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.surface,
      indicatorColor: colors.accentSoft,
      surfaceTintColor: colors.surface,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color:
              states.contains(WidgetState.selected)
                  ? colors.accent
                  : colors.muted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => textTheme.labelSmall?.copyWith(
          color:
              states.contains(WidgetState.selected)
                  ? colors.accent
                  : colors.muted,
        ),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: colors.surface,
      indicatorColor: colors.accentSoft,
      selectedIconTheme: IconThemeData(color: colors.accent),
      unselectedIconTheme: IconThemeData(color: colors.muted),
      selectedLabelTextStyle: textTheme.labelSmall?.copyWith(
        color: colors.accent,
      ),
      unselectedLabelTextStyle: textTheme.labelSmall,
    ),
  );
}

ThemeData newWordsLightTheme() => newWordsTheme();

ThemeData newWordsDarkTheme() =>
    newWordsTheme(colors: NewWordsColors.dark, brightness: Brightness.dark);
