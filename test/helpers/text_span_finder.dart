import 'package:flutter/widgets.dart';

TextSpan? findTextSpan(InlineSpan span, String text) {
  if (span is! TextSpan) return null;
  if (span.text == text) return span;

  for (final child in span.children ?? const <InlineSpan>[]) {
    final match = findTextSpan(child, text);
    if (match != null) return match;
  }
  return null;
}
