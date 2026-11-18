import 'dart:math' as math;

/// Supported Indonesian IANA timezones.
const kIndonesianTimezones = [
  'Asia/Jakarta',
  'Asia/Makassar',
  'Asia/Jayapura',
];

/// Fixed offset in minutes for Indonesian timezones (WIB +7h, WITA +8h, WIT +9h).
const Map<String, int> kTimezoneOffsetsMinutes = {
  'Asia/Jakarta': 420,
  'Asia/Makassar': 480,
  'Asia/Jayapura': 540,
};

/// Returns short Indonesian zone label (`WIB`, `WITA`, or `WIT`) for a timezone.
String timezoneShortLabel([String? timezone = 'Asia/Jakarta']) {
  switch (timezone) {
    case 'Asia/Makassar':
      return 'WITA';
    case 'Asia/Jayapura':
      return 'WIT';
    case 'Asia/Jakarta':
    default:
      return 'WIB';
  }
}

/// Returns offset in minutes for given timezone, defaulting to 420 (WIB).
int getOffsetMinutes([String? timezone = 'Asia/Jakarta']) {
  if (timezone == null) return 420;
  return kTimezoneOffsetsMinutes[timezone] ?? 420;
}

/// Shifts UTC DateTime into a local-representation UTC DateTime using store offset.
DateTime toStoreLocalDate(DateTime dateUtc, [String timezone = 'Asia/Jakarta']) {
  final offsetMs = getOffsetMinutes(timezone) * 60 * 1000;
  return DateTime.fromMillisecondsSinceEpoch(
    dateUtc.toUtc().millisecondsSinceEpoch + offsetMs,
    isUtc: true,
  );
}

/// Converts local calendar parts in store timezone back to a UTC DateTime.
DateTime fromStoreLocalParts(
  int year,
  int month,
  int day, [
  int hour = 0,
  int minute = 0,
  int second = 0,
  int ms = 0,
  String timezone = 'Asia/Jakarta',
]) {
  final offsetMs = getOffsetMinutes(timezone) * 60 * 1000;
  final localUtc = DateTime.utc(year, month, day, hour, minute, second, ms);
  return DateTime.fromMillisecondsSinceEpoch(
    localUtc.millisecondsSinceEpoch - offsetMs,
    isUtc: true,
  );
}

/// Formats store local date key as 'YYYY-MM-DD'.
String formatStoreDateKey(DateTime dtUtc, [String timezone = 'Asia/Jakarta']) {
  final local = toStoreLocalDate(dtUtc, timezone);
  final y = local.year.toString().padLeft(4, '0');
  final m = local.month.toString().padLeft(2, '0');
  final d = local.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Returns store local hour bucket (0..23).
int toStoreHourBucket(DateTime dtUtc, [String timezone = 'Asia/Jakarta']) {
  return toStoreLocalDate(dtUtc, timezone).hour;
}

/// Period type for reporting ranges.
enum ReportPeriod {
  daily,
  weekly,
  monthly,
  yearly,
}

/// Typed record containing UTC bounds for current and previous reporting periods.
typedef PeriodRanges = ({
  DateTime startUtc,
  DateTime endUtc,
  DateTime prevStartUtc,
  DateTime prevEndUtc,
});

/// Returns start/end UTC bounds for current period and comparison previous period.
PeriodRanges getPeriodRanges(
  ReportPeriod period,
  DateTime referenceDateUtc, {
  String timezone = 'Asia/Jakarta',
}) {
  final local = toStoreLocalDate(referenceDateUtc, timezone);
  final year = local.year;
  final month = local.month;
  final day = local.day;
  final hour = local.hour;
  final minute = local.minute;
  final second = local.second;
  final ms = local.millisecond;

  if (period == ReportPeriod.daily) {
    final startUtc = fromStoreLocalParts(year, month, day, 0, 0, 0, 0, timezone);
    final endUtc = referenceDateUtc.toUtc();
    final prevStartUtc = DateTime.fromMillisecondsSinceEpoch(
      startUtc.millisecondsSinceEpoch - 24 * 60 * 60 * 1000,
      isUtc: true,
    );
    // Daily comparison stops at the exact same time-of-day yesterday per PRD 8.
    final prevEndUtc = fromStoreLocalParts(year, month, day - 1, hour, minute, second, ms, timezone);
    return (
      startUtc: startUtc,
      endUtc: endUtc,
      prevStartUtc: prevStartUtc,
      prevEndUtc: prevEndUtc,
    );
  }

  if (period == ReportPeriod.weekly) {
    final mondayOffset = local.weekday - 1;
    final startUtc = fromStoreLocalParts(year, month, day - mondayOffset, 0, 0, 0, 0, timezone);
    final endUtc = referenceDateUtc.toUtc();
    final elapsedMs = endUtc.millisecondsSinceEpoch - startUtc.millisecondsSinceEpoch;
    final prevStartUtc = DateTime.fromMillisecondsSinceEpoch(
      startUtc.millisecondsSinceEpoch - 7 * 24 * 60 * 60 * 1000,
      isUtc: true,
    );
    final prevEndUtc = DateTime.fromMillisecondsSinceEpoch(
      prevStartUtc.millisecondsSinceEpoch + elapsedMs,
      isUtc: true,
    );
    return (
      startUtc: startUtc,
      endUtc: endUtc,
      prevStartUtc: prevStartUtc,
      prevEndUtc: prevEndUtc,
    );
  }

  if (period == ReportPeriod.monthly) {
    final startUtc = fromStoreLocalParts(year, month, 1, 0, 0, 0, 0, timezone);
    final endUtc = referenceDateUtc.toUtc();
    final prevStartUtc = fromStoreLocalParts(year, month - 1, 1, 0, 0, 0, 0, timezone);
    final elapsedMs = endUtc.millisecondsSinceEpoch - startUtc.millisecondsSinceEpoch;
    final prevEndUtc = DateTime.fromMillisecondsSinceEpoch(
      math.min(startUtc.millisecondsSinceEpoch, prevStartUtc.millisecondsSinceEpoch + elapsedMs),
      isUtc: true,
    );
    return (
      startUtc: startUtc,
      endUtc: endUtc,
      prevStartUtc: prevStartUtc,
      prevEndUtc: prevEndUtc,
    );
  }

  // ReportPeriod.yearly
  final startUtc = fromStoreLocalParts(year, 1, 1, 0, 0, 0, 0, timezone);
  final endUtc = referenceDateUtc.toUtc();
  final prevStartUtc = fromStoreLocalParts(year - 1, 1, 1, 0, 0, 0, 0, timezone);
  final elapsedMs = endUtc.millisecondsSinceEpoch - startUtc.millisecondsSinceEpoch;
  final prevEndUtc = DateTime.fromMillisecondsSinceEpoch(
    math.min(startUtc.millisecondsSinceEpoch, prevStartUtc.millisecondsSinceEpoch + elapsedMs),
    isUtc: true,
  );
  return (
    startUtc: startUtc,
    endUtc: endUtc,
    prevStartUtc: prevStartUtc,
    prevEndUtc: prevEndUtc,
  );
}

/// Builds deterministic POS receipt number: `POS-DDMMYY-<deviceCode>-<seq4>`.
/// Example: `buildReceiptNumber(nowUtc, 'Asia/Jakarta', 'A', 1)` -> `'POS-141126-A-0001'`.
String buildReceiptNumber(
  DateTime nowUtc, [
  String timezone = 'Asia/Jakarta',
  String deviceCode = 'A',
  int sequence = 1,
]) {
  final ymd = formatStoreDateKey(nowUtc, timezone);
  final ddmmyy = '${ymd.substring(8, 10)}${ymd.substring(5, 7)}${ymd.substring(2, 4)}';
  final code = deviceCode.trim().isEmpty ? 'A' : deviceCode.trim();
  final seqStr = sequence.toString().padLeft(4, '0');
  return 'POS-$ddmmyy-$code-$seqStr';
}
