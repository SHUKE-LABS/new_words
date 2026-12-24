import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/utils/timezone_helper.dart';
import 'package:timezone/timezone.dart' as tz;

import '../helpers/device_timezone.dart';

int _timestamp(DateTime dateTime) =>
    dateTime.millisecondsSinceEpoch ~/ Duration.millisecondsPerSecond;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await TimezoneHelper.initialize();
  });

  tearDownAll(TimezoneHelper.resetForTesting);

  test('converts fixed timestamps into the configured +13 calendar date', () {
    final beforeMidnight = _timestamp(DateTime.utc(2024, 1, 1, 10, 59));
    final atMidnight = _timestamp(DateTime.utc(2024, 1, 1, 11));

    expect(
      TimezoneHelper.dateKeyFromUnixTimestamp(
        beforeMidnight,
        timezone: 'Pacific/Auckland',
      ),
      '2024-01-01',
    );
    expect(
      TimezoneHelper.dateKeyFromUnixTimestamp(
        atMidnight,
        timezone: 'Pacific/Auckland',
      ),
      '2024-01-02',
    );
  });

  test('converts dates for old zone names', () {
    // 18:30 UTC is midnight in India, 22:00 UTC is midnight in Kyiv in winter.
    for (final (timezone, midnight) in [
      ('Asia/Calcutta', DateTime.utc(2024, 1, 1, 18, 30)),
      ('Europe/Kiev', DateTime.utc(2024, 1, 1, 22)),
    ]) {
      String dateKey(DateTime dateTime) =>
          TimezoneHelper.formatDateTime(dateTime, timezone, 'yyyy-MM-dd');

      expect(
        dateKey(midnight.subtract(const Duration(minutes: 1))),
        '2024-01-01',
        reason: timezone,
      );
      expect(dateKey(midnight), '2024-01-02', reason: timezone);
    }
  });

  test('switches units at 1, 7, 30 and 365 calendar days', () {
    final now = DateTime.utc(2025, 1, 15, 12);

    for (final (days, count, unit) in [
      (-1, 0, RelativeAgeUnit.day),
      (0, 0, RelativeAgeUnit.day),
      (1, 1, RelativeAgeUnit.day),
      (6, 6, RelativeAgeUnit.day),
      (7, 1, RelativeAgeUnit.week),
      (29, 4, RelativeAgeUnit.week),
      (30, 1, RelativeAgeUnit.month),
      (60, 2, RelativeAgeUnit.month),
      (364, 12, RelativeAgeUnit.month),
      (365, 1, RelativeAgeUnit.year),
      (1095, 3, RelativeAgeUnit.year),
    ]) {
      expect(
        TimezoneHelper.relativeAge(
          _timestamp(now.subtract(Duration(days: days))),
          timezone: 'UTC',
          now: now,
        ),
        (count: count, unit: unit),
        reason: '$days days',
      );
    }
  });

  test('does not drift across the New Zealand DST transition', () {
    // Apr 1 00:00 NZDT to Apr 8 00:00 NZST is seven calendar days, although
    // the elapsed duration is one hour longer than seven 24-hour periods.
    final createdAt = _timestamp(DateTime.utc(2024, 3, 31, 11));
    final now = DateTime.utc(2024, 4, 7, 12);

    expect(
      TimezoneHelper.relativeAge(
        createdAt,
        timezone: 'Pacific/Auckland',
        now: now,
      ),
      (count: 1, unit: RelativeAgeUnit.week),
    );
  });

  group('refreshDeviceTimezone', () {
    setUp(() async {
      TimezoneHelper.resetForTesting();
      await TimezoneHelper.initialize();
    });

    Future<void> refresh(Future<Object?> Function() read) {
      mockDeviceTimezone(read);
      return TimezoneHelper.refreshDeviceTimezone();
    }

    test('loads the database it checks the name against', () async {
      TimezoneHelper.resetForTesting();

      await refresh(() async => 'Europe/Berlin');

      expect(TimezoneHelper.deviceTimezone, 'Europe/Berlin');
    });

    test('follows the device to another zone', () async {
      await refresh(() async => 'Europe/Berlin');
      await refresh(() async => 'America/New_York');

      expect(TimezoneHelper.deviceTimezone, 'America/New_York');
    });

    test('reports the current name for an old one', () async {
      await refresh(() async => 'Asia/Calcutta');

      expect(TimezoneHelper.deviceTimezone, 'Asia/Kolkata');
    });

    test('renames only to a zone with the same rules', () {
      for (final MapEntry(key: old, value: current)
          in TimezoneHelper.renamedTimezones.entries) {
        final oldZone = tz.getLocation(old);
        final currentZone = tz.getLocation(current);
        expect(currentZone.transitionAt, oldZone.transitionAt, reason: old);
        expect(currentZone.zones, oldZone.zones, reason: old);
      }
    });

    final failures = <String, Future<Object?> Function()>{
      'an error': () async => throw PlatformException(code: 'failed'),
      'no value': () async => null,
      'an empty name': () async => '',
      'an unknown name': () async => 'Mars/Olympus',
    };
    failures.forEach((description, read) {
      test('has no zone after $description', () async {
        await refresh(read);

        expect(TimezoneHelper.deviceTimezone, isNull);
      });

      test('keeps the last zone after $description', () async {
        await refresh(() async => 'Europe/Berlin');
        await refresh(read);

        expect(TimezoneHelper.deviceTimezone, 'Europe/Berlin');
      });
    });

    testWidgets('gives up on a platform that never answers', (tester) async {
      var finished = false;
      unawaited(
        refresh(() => Completer<Object?>().future).then((_) => finished = true),
      );

      await tester.pump(const Duration(seconds: 1));
      expect(finished, isFalse);
      await tester.pump(const Duration(seconds: 1));
      expect(finished, isTrue);
      expect(TimezoneHelper.deviceTimezone, isNull);
    });
  });
}
