import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers the timezone plugin's platform call with [read] until the end of
/// the running test.
void mockDeviceTimezone(Future<Object?> Function() read) {
  const channel = MethodChannel('flutter_timezone');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(channel, (_) => read());
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
}
