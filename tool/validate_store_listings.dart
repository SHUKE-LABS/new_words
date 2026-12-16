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

const _playPhoneScreenshotNames = [
  'play-phone-stories.png',
  'play-phone-vocabulary.png',
  'play-phone-word-detail.png',
];
const _playPhoneWidth = 1080;
const _playPhoneHeight = 1920;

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

  _validatePlayPhoneScreenshots(errors);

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

void _validatePlayPhoneScreenshots(List<String> errors) {
  for (final name in _playPhoneScreenshotNames) {
    final file = File('listings/screenshots/$name');
    if (!file.existsSync()) {
      errors.add('Play screenshot: missing ${file.path}');
      continue;
    }

    final dimensions = _readPngDimensions(file);
    if (dimensions == null) {
      errors.add('Play screenshot: ${file.path} is not a readable PNG');
      continue;
    }

    final width = dimensions.$1;
    final height = dimensions.$2;
    stdout.writeln('Play screenshot ${file.path}: ${width}x$height');
    if (width != _playPhoneWidth || height != _playPhoneHeight) {
      errors.add(
        'Play screenshot: ${file.path} is ${width}x$height; '
        'expected ${_playPhoneWidth}x$_playPhoneHeight',
      );
    }

    final longSide = width > height ? width : height;
    final shortSide = width > height ? height : width;
    if (longSide > shortSide * 2) {
      errors.add(
        'Play screenshot: ${file.path} ratio exceeds 2:1 '
        '(${longSide}/${shortSide})',
      );
    }
  }
}

(int, int)? _readPngDimensions(File file) {
  try {
    final bytes = file.readAsBytesSync();
    const signature = [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a];
    if (bytes.length < 24) return null;
    for (var index = 0; index < signature.length; index++) {
      if (bytes[index] != signature[index]) return null;
    }
    if (bytes[12] != 0x49 ||
        bytes[13] != 0x48 ||
        bytes[14] != 0x44 ||
        bytes[15] != 0x52) {
      return null;
    }

    final width = _readUint32(bytes, 16);
    final height = _readUint32(bytes, 20);
    if (width == 0 || height == 0) return null;
    return (width, height);
  } on FileSystemException {
    return null;
  }
}

int _readUint32(List<int> bytes, int offset) {
  return (bytes[offset] << 24) |
      (bytes[offset + 1] << 16) |
      (bytes[offset + 2] << 8) |
      bytes[offset + 3];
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
