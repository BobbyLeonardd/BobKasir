import 'package:flutter_test/flutter_test.dart';
import 'package:bobkasir/core/utils/timezone.dart';

void main() {
  group('timezone constants and offsets', () {
    test('supports WIB, WITA, and WIT with 420 as default offset', () {
      expect(kIndonesianTimezones, containsAll(['Asia/Jakarta', 'Asia/Makassar', 'Asia/Jayapura']));
      expect(getOffsetMinutes('Asia/Jakarta'), 420);
      expect(getOffsetMinutes('Asia/Makassar'), 480);
      expect(getOffsetMinutes('Asia/Jayapura'), 540);
      expect(getOffsetMinutes('Unknown/Zone'), 420);
      expect(getOffsetMinutes(), 420);
    });
  });

  group('toStoreHourBucket and formatStoreDateKey', () {
    final ref = DateTime.parse('2026-11-14T06:30:15.000Z'); // 13:30:15 WIB

    test('calculates correct store hour bucket for all 3 Indonesian zones', () {
      expect(toStoreHourBucket(ref, 'Asia/Jakarta'), 13);
      expect(toStoreHourBucket(ref, 'Asia/Makassar'), 14);
      expect(toStoreHourBucket(ref, 'Asia/Jayapura'), 15);
    });

    test('formats store date key correctly', () {
      expect(formatStoreDateKey(ref), '2026-11-14');
      expect(formatStoreDateKey(ref, 'Asia/Jakarta'), '2026-11-14');
      expect(formatStoreDateKey(ref, 'Asia/Makassar'), '2026-11-14');
      expect(formatStoreDateKey(ref, 'Asia/Jayapura'), '2026-11-14');
    });

    test('handles WIT midnight boundary crossing UTC date', () {
      // 16:00:00 UTC on Nov 13 -> 01:00:00 WIT on Nov 14 (crosses date boundary)
      final witMidnightCross = DateTime.parse('2026-11-13T16:00:00.000Z');
      expect(formatStoreDateKey(witMidnightCross, 'Asia/Jayapura'), '2026-11-14');
      expect(toStoreHourBucket(witMidnightCross, 'Asia/Jayapura'), 1);

      // In Jakarta (+7h), 16:00 UTC is 23:00 on Nov 13
      expect(formatStoreDateKey(witMidnightCross, 'Asia/Jakarta'), '2026-11-13');
      expect(toStoreHourBucket(witMidnightCross, 'Asia/Jakarta'), 23);
    });
  });

  group('getPeriodRanges', () {
    final ref = DateTime.parse('2026-11-14T06:30:15.000Z'); // Saturday 13:30:15 WIB

    test('calculates daily period matching backend exactly', () {
      final ranges = getPeriodRanges(ReportPeriod.daily, ref, timezone: 'Asia/Jakarta');
      expect(ranges.startUtc.toIso8601String(), '2026-11-13T17:00:00.000Z');
      expect(ranges.endUtc.toIso8601String(), '2026-11-14T06:30:15.000Z');
      expect(ranges.prevStartUtc.toIso8601String(), '2026-11-12T17:00:00.000Z');
      expect(ranges.prevEndUtc.toIso8601String(), '2026-11-13T06:30:15.000Z');
    });

    test('calculates weekly period starting Monday 00:00 store local', () {
      // 2026-11-14 is Saturday. Monday of this week is 2026-11-09 00:00 WIB (2026-11-08T17:00:00.000Z)
      final ranges = getPeriodRanges(ReportPeriod.weekly, ref, timezone: 'Asia/Jakarta');
      expect(ranges.startUtc.toIso8601String(), '2026-11-08T17:00:00.000Z');
      expect(ranges.endUtc.toIso8601String(), '2026-11-14T06:30:15.000Z');
      expect(ranges.prevStartUtc.toIso8601String(), '2026-11-01T17:00:00.000Z');
      // elapsed is 5 days 13 hours 30 mins 15 secs
      final elapsed = ranges.endUtc.difference(ranges.startUtc);
      expect(ranges.prevEndUtc.difference(ranges.prevStartUtc), elapsed);
    });

    test('calculates monthly period starting 1st of month 00:00 store local', () {
      // Nov 1 00:00 WIB -> Oct 31 17:00:00 UTC
      final ranges = getPeriodRanges(ReportPeriod.monthly, ref, timezone: 'Asia/Jakarta');
      expect(ranges.startUtc.toIso8601String(), '2026-10-31T17:00:00.000Z');
      expect(ranges.endUtc.toIso8601String(), '2026-11-14T06:30:15.000Z');
      // Previous month is Oct 1 00:00 WIB -> Sep 30 17:00:00 UTC
      expect(ranges.prevStartUtc.toIso8601String(), '2026-09-30T17:00:00.000Z');
    });

    test('calculates yearly period starting Jan 1 00:00 store local', () {
      // Jan 1 2026 00:00 WIB -> Dec 31 2025 17:00:00 UTC
      final ranges = getPeriodRanges(ReportPeriod.yearly, ref, timezone: 'Asia/Jakarta');
      expect(ranges.startUtc.toIso8601String(), '2025-12-31T17:00:00.000Z');
      expect(ranges.endUtc.toIso8601String(), '2026-11-14T06:30:15.000Z');
      // Previous year is Jan 1 2025 00:00 WIB -> Dec 31 2024 17:00:00 UTC
      expect(ranges.prevStartUtc.toIso8601String(), '2024-12-31T17:00:00.000Z');
    });
  });

  group('buildReceiptNumber', () {
    test('builds receipt number in POS-DDMMYY-<deviceCode>-<seq4> format', () {
      final ref = DateTime.parse('2026-11-14T06:30:15.000Z');
      expect(buildReceiptNumber(ref, 'Asia/Jakarta', 'A', 1), 'POS-141126-A-0001');
      expect(buildReceiptNumber(ref, 'Asia/Jakarta', 'B', 42), 'POS-141126-B-0042');
      expect(buildReceiptNumber(ref, 'Asia/Jakarta', '', 9999), 'POS-141126-A-9999');
    });

    test('builds receipt number across midnight boundary for WIT', () {
      // 16:00 UTC on Nov 13 -> Nov 14 in Jayapura
      final witCross = DateTime.parse('2026-11-13T16:00:00.000Z');
      expect(buildReceiptNumber(witCross, 'Asia/Jayapura', 'A', 1), 'POS-141126-A-0001');
    });
  });
}
