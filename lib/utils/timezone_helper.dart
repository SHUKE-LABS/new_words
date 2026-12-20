import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

/// Provides configured IANA timezone conversion for date-only UI and API keys.
///
/// The timezone database is loaded lazily from the packaged asset. Until it is
/// ready, formatting falls back to the device-local timezone so the first
/// frame remains usable.
class TimezoneHelper {
  static const String assetPath = 'packages/timezone/data/latest.tzf';

  static bool _isInitialized = false;
  static Future<void>? _initialization;
  static final ValueNotifier<bool> _readiness = ValueNotifier<bool>(false);
  static final Map<String, tz.Location?> _locations = {};

  static ValueListenable<bool> get readiness => _readiness;

  /// Initializes the IANA timezone database once and shares in-flight loads.
  static Future<void> initialize({AssetBundle? assetBundle}) {
    if (_isInitialized) return Future<void>.value();
    return _initialization ??= _loadDatabase(assetBundle ?? rootBundle);
  }

  static Future<void> _loadDatabase(AssetBundle assetBundle) async {
    try {
      final data = await assetBundle.load(assetPath);
      tz.initializeDatabase(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
      _locations.clear();
      _isInitialized = true;
      _readiness.value = true;
    } catch (error) {
      debugPrint('Failed to load timezone database asset: $error');
    } finally {
      _initialization = null;
    }
  }

  /// Resets the helper so tests can control initialization deterministically.
  @visibleForTesting
  static void resetForTesting() {
    _initialization = null;
    _isInitialized = false;
    _locations.clear();
    _readiness.value = false;
    tz.timeZoneDatabase.clear();
  }

  static tz.Location? _locationFor(String timezone) {
    // A lookup before initialization is a normal first-frame fallback. Do not
    // cache it as an unknown timezone because the database may still load.
    if (!_isInitialized) return null;
    if (_locations.containsKey(timezone)) return _locations[timezone];

    try {
      final location = tz.getLocation(timezone);
      _locations[timezone] = location;
      return location;
    } catch (_) {
      // Preserve device-local behavior for an invalid or retired setting.
      _locations[timezone] = null;
      return null;
    }
  }

  /// Converts an instant to [timezone], falling back to device-local time.
  static DateTime toTimezone(DateTime dateTime, String timezone) {
    final location = _locationFor(timezone);
    if (location == null) return dateTime.toLocal();
    return tz.TZDateTime.from(dateTime.toUtc(), location);
  }

  /// Formats an instant in an IANA timezone.
  static String formatDateTime(
    DateTime dateTime,
    String timezone, [
    String format = 'yyyy-MM-dd HH:mm:ss',
  ]) {
    return DateFormat(format).format(toTimezone(dateTime, timezone));
  }

  /// Formats a Unix-seconds timestamp as a configured-zone calendar date key.
  static String formatUnixTimestampToLocalDate(
    int unixTimestamp,
    String format, {
    required String timezone,
  }) {
    final dateTime = DateTime.fromMillisecondsSinceEpoch(unixTimestamp * 1000);
    return formatDateTime(dateTime, timezone, format);
  }

  /// Returns a `yyyy-MM-dd` key for a Unix-seconds timestamp.
  static String dateKeyFromUnixTimestamp(
    int unixTimestamp, {
    required String timezone,
  }) {
    return formatUnixTimestampToLocalDate(
      unixTimestamp,
      'yyyy-MM-dd',
      timezone: timezone,
    );
  }

  /// Creates a UTC date-only value from a `yyyy-MM-dd` key.
  ///
  /// UTC midnight keeps calendar-day differences exact across DST changes.
  static DateTime dateOnlyFromKey(String dateKey) {
    final parts = dateKey.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid date key: $dateKey');
    }
    return DateTime.utc(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  /// Formats a date-only value as the API's `yyyyMMdd` key.
  static String formatDateForApi(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}'
        '${date.month.toString().padLeft(2, '0')}'
        '${date.day.toString().padLeft(2, '0')}';
  }

  /// Gets the relative calendar-day label used by Memories cards.
  static String getSpacedRepetitionText(
    int createdAt, {
    required String timezone,
    DateTime? now,
  }) {
    final createdDate = dateOnlyFromKey(
      dateKeyFromUnixTimestamp(createdAt, timezone: timezone),
    );
    final currentDate = dateOnlyFromKey(
      formatDateTime(now ?? DateTime.now(), timezone, 'yyyy-MM-dd'),
    );
    final difference = currentDate.difference(createdDate).inDays;

    if (difference >= 365) {
      final years = (difference / 365).round();
      return _pluralize(years, 'year');
    }
    if (difference >= 30) {
      final months = (difference / 30).round();
      return _pluralize(months, 'month');
    }
    if (difference >= 7) {
      final weeks = difference ~/ 7;
      return _pluralize(weeks, 'week');
    }
    if (difference >= 1) {
      return _pluralize(difference, 'day');
    }
    return 'Today';
  }

  static String _pluralize(int count, String unit) {
    return '$count $unit${count == 1 ? '' : 's'} ago';
  }
}
