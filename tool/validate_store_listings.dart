import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Store limits in characters, except the App Store keywords: Apple counts
/// those in bytes.
const _limits = <String, Map<String, int>>{
  'listings/ios.md': {
    'App name': 30,
    'Subtitle': 30,
    'Promotional text': 170,
    'Keywords': 100,
    'Description': 4000,
  },
  'listings/play.md': {
    'App name': 30,
    'Short description': 80,
    'Full description': 4000,
  },
};
const _sections = {'Description', 'Full description'};
const _languages = {'en': 'English', 'zh': '简体中文'};

const _screenshotDir = 'listings/screenshots';

/// Google Play takes any 9:16 image from 1080x1920 up; Apple wants exact sizes.
const _screenshotSizes = {
  'iphone-6.9': (1320, 2868),
  'ipad-13': (2064, 2752),
  'play-phone': (1296, 2304),
};

void main() {
  final errors = <String>[];
  _validateTexts(errors);
  _validateScreenshots(errors);

  if (errors.isNotEmpty) {
    stderr.writeln('Store listing validation failed:');
    for (final error in errors) {
      stderr.writeln('- $error');
    }
    exitCode = 1;
  } else {
    stdout.writeln('Store listing texts and screenshots passed.');
  }
}

void _validateTexts(List<String> errors) {
  for (final MapEntry(key: path, value: limits) in _limits.entries) {
    final file = File(path);
    if (!file.existsSync()) {
      errors.add('missing $path');
      continue;
    }
    final source = file.readAsStringSync();

    for (final language in _languages.values) {
      final listing = _section(source, '## $language');
      for (final MapEntry(key: label, value: limit) in limits.entries) {
        final name = '$path $language $label';
        final value = listing == null
            ? null
            : _sections.contains(label)
            ? _section(listing, '### $label')
            : _field(listing, label);
        if (value == null || value.isEmpty) {
          errors.add('$name is missing');
          continue;
        }

        final inBytes = label == 'Keywords';
        final count = inBytes ? utf8.encode(value).length : value.runes.length;
        final unit = inBytes ? 'bytes' : 'characters';
        stdout.writeln('$name: $count/$limit $unit');
        if (count > limit) {
          errors.add('$name is $count $unit; maximum is $limit');
        }
      }
    }
  }
}

void _validateScreenshots(List<String> errors) {
  final captions =
      jsonDecode(File('tool/listings/captions.json').readAsStringSync())
          as Map<String, dynamic>;
  final expected = {
    for (final MapEntry(key: device, value: size) in _screenshotSizes.entries)
      for (final language in _languages.keys)
        for (final (index, scene) in (captions[language] as Map).keys.indexed)
          '$device-$language-${index + 1}-$scene.png': size,
  };
  final found = {
    for (final file in Directory(_screenshotDir).listSync())
      if (file.path.endsWith('.png')) file.uri.pathSegments.last,
  };

  for (final name in found.difference(expected.keys.toSet())) {
    errors.add('$_screenshotDir/$name does not belong to the listing');
  }
  for (final MapEntry(key: name, value: size) in expected.entries) {
    if (!found.contains(name)) {
      errors.add('$_screenshotDir/$name is missing');
      continue;
    }
    final png = _readPng(File('$_screenshotDir/$name'));
    if (png == null) {
      errors.add('$_screenshotDir/$name is not a readable PNG');
      continue;
    }
    if (png.size != size) {
      errors.add('$_screenshotDir/$name is ${png.size}; expected $size');
    }
    if (png.hasAlpha) {
      errors.add('$_screenshotDir/$name has an alpha channel');
    }
  }
  stdout.writeln(
    'Screenshots: ${found.length} found, ${expected.length} expected',
  );
}

/// Reads the size and transparency from the PNG's chunks.
({(int, int) size, bool hasAlpha})? _readPng(File file) {
  const signature = [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a];
  const headerEnd = 33;
  final bytes = file.readAsBytesSync();
  if (bytes.length < headerEnd) return null;
  for (var index = 0; index < signature.length; index++) {
    if (bytes[index] != signature[index]) return null;
  }
  final data = ByteData.sublistView(bytes);
  if (latin1.decode(bytes.sublist(12, 16)) != 'IHDR') return null;

  // Colour types 4 and 6 have an alpha channel. A tRNS chunk, which comes
  // before the first IDAT, makes the other types transparent.
  var hasAlpha = bytes[25] == 4 || bytes[25] == 6;
  for (var offset = headerEnd; offset + 8 <= bytes.length;) {
    final type = latin1.decode(bytes.sublist(offset + 4, offset + 8));
    if (type == 'IDAT') break;
    if (type == 'tRNS') hasAlpha = true;
    offset += data.getUint32(offset) + 12;
  }
  return (size: (data.getUint32(16), data.getUint32(20)), hasAlpha: hasAlpha);
}

String? _field(String source, String label) {
  final pattern = RegExp(
    r'^\- ' + RegExp.escape(label) + r':\s*(.+?)\s*$',
    multiLine: true,
  );
  return pattern.firstMatch(source)?.group(1);
}

/// The text under the first heading that starts with [heading], up to the next
/// heading of the same or a higher level.
String? _section(String source, String heading) {
  final level = heading.indexOf(' ');
  final match = RegExp(
    '^${RegExp.escape(heading)}.*\n((?:(?!#{1,$level} ).*\n?)*)',
    multiLine: true,
  ).firstMatch(source);
  return match?.group(1)!.trim();
}
