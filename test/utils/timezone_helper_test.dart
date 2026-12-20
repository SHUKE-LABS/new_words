import 'package:flutter_test/flutter_test.dart';
import 'package:new_words/utils/timezone_helper.dart';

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

  test('uses calendar-date boundaries for relative labels', () {
    final now = DateTime.utc(2025, 1, 15, 12);

    expect(
      TimezoneHelper.getSpacedRepetitionText(
        _timestamp(now.subtract(const Duration(days: 365))),
        timezone: 'UTC',
        now: now,
      ),
      '1 year ago',
    );
    expect(
      TimezoneHelper.getSpacedRepetitionText(
        _timestamp(now.subtract(const Duration(days: 60))),
        timezone: 'UTC',
        now: now,
      ),
      '2 months ago',
    );
    expect(
      TimezoneHelper.getSpacedRepetitionText(
        _timestamp(now.subtract(const Duration(days: 7))),
        timezone: 'UTC',
        now: now,
      ),
      '1 week ago',
    );
    expect(
      TimezoneHelper.getSpacedRepetitionText(
        _timestamp(now.subtract(const Duration(days: 1))),
        timezone: 'UTC',
        now: now,
      ),
      '1 day ago',
    );
  });

  test('does not drift across the New Zealand DST transition', () {
    // Apr 1 00:00 NZDT to Apr 8 00:00 NZST is seven calendar days, although
    // the elapsed duration is one hour longer than seven 24-hour periods.
    final createdAt = _timestamp(DateTime.utc(2024, 3, 31, 11));
    final now = DateTime.utc(2024, 4, 7, 12);

    expect(
      TimezoneHelper.getSpacedRepetitionText(
        createdAt,
        timezone: 'Pacific/Auckland',
        now: now,
      ),
      '1 week ago',
    );
  });
}
