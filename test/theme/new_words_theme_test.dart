import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/theme/new_words_theme.dart';

void main() {
  test('dark palette matches the settled design roles', () {
    final colors = NewWordsColors.dark;

    expect(colors.background, const Color(0xFF15171E));
    expect(colors.surface, const Color(0xFF1D2029));
    expect(colors.card, const Color(0xFF222632));
    expect(colors.ink, const Color(0xFFE9EAF0));
    expect(colors.muted, const Color(0xFFA0A5B5));
    expect(colors.line, const Color(0xFF323644));
    expect(colors.tagBackground, const Color(0xFF292D38));
    expect(colors.accent, const Color(0xFF3DD68C));
    expect(colors.accentSoft, const Color(0xFF1C3A2C));
    expect(colors.warn, const Color(0xFFF0A050));
    expect(colors.warnBackground, const Color(0xFF3A2D1B));
    expect(colors.danger, const Color(0xFFFF8073));
    expect(colors.successBackground, const Color(0xFF22482F));
    expect(colors.cardShadow, const Color(0x33000000));
  });

  test('light and dark themes register their own semantic extensions', () {
    final light = newWordsLightTheme();
    final dark = newWordsDarkTheme();

    expect(light.brightness, Brightness.light);
    expect(light.newWordsPalette, same(NewWordsColors.light));
    expect(light.newWordsRadii, same(NewWordsRadii.light));
    expect(dark.brightness, Brightness.dark);
    expect(dark.newWordsPalette, same(NewWordsColors.dark));
    expect(dark.newWordsRadii, same(NewWordsRadii.light));
    expect(dark.textTheme.bodyMedium?.color, NewWordsColors.dark.ink);
    expect(dark.colorScheme.primary, NewWordsColors.dark.accent);
    expect(dark.primaryColor, NewWordsColors.dark.accent);
  });
}
