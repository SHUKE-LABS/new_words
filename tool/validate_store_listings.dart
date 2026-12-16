import 'dart:io';

const _limits = <String, Map<String, int>>{
  'iOS': {
    'App name': 30,
    'Subtitle': 30,
    'Promotional text': 170,
    'Description': 4000,
    'Keywords': 100,
  },
  'Play': {'App name': 30, 'Short description': 80, 'Full description': 4000},
};

void main() {
  final errors = <String>[];
  final files = <String, File>{
    'iOS': File('listings/ios.md'),
    'Play': File('listings/play.md'),
  };

  for (final entry in files.entries) {
    final platform = entry.key;
    final file = entry.value;
    if (!file.existsSync()) {
      errors.add('$platform: missing ${file.path}');
      continue;
    }

    final source = file.readAsStringSync();
    for (final limit in _limits[platform]!.entries) {
      final value =
          limit.key == 'Description' || limit.key == 'Full description'
              ? _section(source, limit.key)
              : _field(source, limit.key);
      if (value == null || value.trim().isEmpty) {
        errors.add('$platform: missing ${limit.key}');
        continue;
      }

      final count = value.runes.length;
      stdout.writeln('$platform ${limit.key}: $count/${limit.value}');
      if (count > limit.value) {
        errors.add(
          '$platform: ${limit.key} is $count characters; maximum is ${limit.value}',
        );
      }
    }
  }

  if (errors.isNotEmpty) {
    stderr.writeln('Store listing validation failed:');
    for (final error in errors) {
      stderr.writeln('- $error');
    }
    exitCode = 1;
  } else {
    stdout.writeln('Store listing character limits passed.');
  }
}

String? _field(String source, String label) {
  final pattern = RegExp(
    r'^\- ' + RegExp.escape(label) + r':\s*(.+?)\s*$',
    multiLine: true,
  );
  return pattern.firstMatch(source)?.group(1);
}

String? _section(String source, String heading) {
  final marker = '### $heading';
  final start = source.indexOf(marker);
  if (start < 0) return null;

  final contentStart = source.indexOf('\n', start);
  if (contentStart < 0) return null;

  var end = source.length;
  for (final nextMarker in ['\n### ', '\n## ']) {
    final candidate = source.indexOf(nextMarker, contentStart + 1);
    if (candidate >= 0 && candidate < end) end = candidate;
  }
  return source.substring(contentStart + 1, end).trim();
}
