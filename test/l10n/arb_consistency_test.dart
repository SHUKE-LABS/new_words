import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _locales = <String>['de', 'es', 'fr', 'ja', 'ko', 'zh'];

Map<String, dynamic> _loadArb(String locale) {
  final path = 'lib/l10n/app_$locale.arb';
  return Map<String, dynamic>.from(
    jsonDecode(File(path).readAsStringSync()) as Map,
  );
}

String _loadArbSource(String locale) {
  return File('lib/l10n/app_$locale.arb').readAsStringSync();
}

final _topLevelKey = RegExp(r'^  "([^"]+)"[ \t]*:', multiLine: true);

Set<String> _duplicateTopLevelKeys(String source) {
  final seen = <String>{};
  final duplicates = <String>{};
  for (final match in _topLevelKey.allMatches(source)) {
    final key = match.group(1)!;
    if (!seen.add(key)) {
      duplicates.add(key);
    }
  }
  return duplicates;
}

Set<String> _messageKeys(Map<String, dynamic> arb) {
  return arb.keys.where((key) => !key.startsWith('@')).toSet();
}

// Match simple placeholders and ICU argument names, but skip plural/select
// branch bodies such as `other{...}` and `=1{...}`.
final _placeholderStart = RegExp(
  r'\{([A-Za-z_][A-Za-z0-9_]*)(?=\s*(?:,|\}))',
);

bool _isIcuBranchBody(String message, int braceStart) {
  var nestedBraces = 0;
  var enclosingOpen = -1;
  for (var index = braceStart - 1; index >= 0; index--) {
    if (message[index] == '}') {
      nestedBraces++;
    } else if (message[index] == '{') {
      if (nestedBraces == 0) {
        enclosingOpen = index;
        break;
      }
      nestedBraces--;
    }
  }
  if (enclosingOpen == -1) {
    return false;
  }

  final header = message.substring(enclosingOpen + 1, braceStart);
  return RegExp(r',\s*(?:plural|select|selectordinal)\s*,').hasMatch(header);
}

Set<String> _placeholders(String message) {
  final names = <String>{};
  for (final match in _placeholderStart.allMatches(message)) {
    if (_isIcuBranchBody(message, match.start)) {
      continue;
    }
    names.add(match.group(1)!);
  }
  return names;
}

void main() {
  test('duplicate top-level ARB keys are detected without nested matches', () {
    const source = '''
{
  "refreshButton": "Refresh",
  "@refreshButton": {
    "description": "Refresh"
  },
  "refreshButton": "Refresh again",
  "nested": {
    "refreshButton": "Nested refresh"
  }
}
''';

    expect(_duplicateTopLevelKeys(source), {'refreshButton'});
  });

  test('ARB files do not contain duplicate top-level keys', () {
    for (final locale in ['en', ..._locales]) {
      expect(
        _duplicateTopLevelKeys(_loadArbSource(locale)),
        isEmpty,
        reason: '$locale must not contain duplicate top-level keys',
      );
    }
  });

  test('ARB source key matching covers every decoded top-level key', () {
    for (final locale in ['en', ..._locales]) {
      final arb = _loadArb(locale);
      expect(
        _topLevelKey.allMatches(_loadArbSource(locale)).length,
        arb.length,
        reason: '$locale source must match every decoded top-level key',
      );
    }
  });

  test('placeholder extraction ignores ICU branch wrappers', () {
    expect(
      _placeholders('{count, plural, =1{one word} other{{count} words}}'),
      {'count'},
    );
    expect(
      _placeholders('{gender, select, male{He} other{They}}'),
      {'gender'},
    );
  });

  test('non-English ARBs match the template keys and placeholders', () {
    final template = _loadArb('en');
    final templateKeys = _messageKeys(template);

    for (final locale in _locales) {
      final arb = _loadArb(locale);
      expect(
        _messageKeys(arb),
        templateKeys,
        reason: '$locale must contain exactly the template message keys',
      );

      for (final key in templateKeys) {
        final templateMessage = template[key];
        final translatedMessage = arb[key];
        expect(
          templateMessage,
          isA<String>(),
          reason: 'Template message $key must be a string',
        );
        expect(
          translatedMessage,
          isA<String>(),
          reason: '$locale message $key must be a string',
        );
        expect(
          _placeholders(translatedMessage as String),
          _placeholders(templateMessage as String),
          reason: '$locale message $key must preserve template placeholders',
        );
      }
    }
  });
}
