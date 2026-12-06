import 'dart:io';

import 'package:image/image.dart' as image;

const _sourcePath = 'assets/icon/1024.png';
const _favicon16Path = 'web/icons/favicon-16x16.png';
const _favicon32Path = 'web/icons/favicon-32x32.png';
const _faviconIcoPath = 'web/icons/favicon.ico';
const _windowsIcoPath = 'windows/runner/resources/app_icon.ico';
const _icoSizes = <int>[16, 24, 32, 48, 64, 96, 128, 256];

Future<void> main() async {
  final source = image.decodeImage(await File(_sourcePath).readAsBytes());
  if (source == null) {
    throw StateError('Unable to decode $_sourcePath');
  }

  await _writePng(_favicon16Path, _resize(source, 16));
  await _writePng(_favicon32Path, _resize(source, 32));

  final frames = _icoSizes.map((size) => _resize(source, size)).toList();
  final encodedIco = image.IcoEncoder().encodeImages(frames);
  await File(_faviconIcoPath).writeAsBytes(encodedIco, flush: true);
  await File(_windowsIcoPath).writeAsBytes(encodedIco, flush: true);
}

image.Image _resize(image.Image source, int size) {
  return image.copyResize(
    source,
    width: size,
    height: size,
    interpolation: image.Interpolation.average,
  );
}

Future<void> _writePng(String path, image.Image output) async {
  await File(path).writeAsBytes(image.encodePng(output), flush: true);
}
