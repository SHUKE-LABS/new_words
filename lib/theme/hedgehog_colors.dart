import 'package:flutter/material.dart';

/// Stable colors embedded in or used behind the hedgehog SVG assets.
///
/// The widget maps the palette colors at runtime, while these values keep the
/// asset source colors out of the widget layer.
class HedgehogSourceColors {
  HedgehogSourceColors._();

  static const surface = Color(0xFFFFFFFF);
  static const accent = Color(0xFF1FAF6E);
  static const accentSoft = Color(0xFFDDF5E9);
  static const back = Color(0xFFEADCC8);
  static const moon = Color(0xFFF4F1EA);
}
