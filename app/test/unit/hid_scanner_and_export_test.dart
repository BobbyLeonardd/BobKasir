import 'dart:convert';

import 'package:bobkasir/core/database/app_database.dart';
import 'package:bobkasir/core/database/session_secure_store.dart';
import 'package:bobkasir/core/platform/auth_google_port.dart';
import 'package:bobkasir/core/platform/barcode_service.dart';
import 'package:bobkasir/core/platform/device_info_port.dart';
import 'package:bobkasir/core/platform/export_service.dart';
import 'package:bobkasir/core/platform/push_notif_port.dart';
import 'package:drift/native.dart';
import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HidScannerBuffer', () {
    test('returns barcode when 8991234567890 arrives 15ms apart followed by Enter', () {
      final buffer = HidScannerBuffer();
      const barcode = '8991234567890';
      var ts = DateTime(2026, 11, 15, 10, 0, 0);

      for (var i = 0; i < barcode.length; i++) {
        final out = buffer.feedKey(barcode[i], ts);
        expect(out, isNull);
        ts = ts.add(const Duration(milliseconds: 15));
      }

      final completed = buffer.feedKey('Enter', ts);
      expect(completed, barcode);
    });

    test('ignores slow human typing arriving 250ms apart even when followed by Enter', () {
      final buffer = HidScannerBuffer();
      const typed = '8991234567890';
      var ts = DateTime(2026, 11, 15, 10, 0, 0);

      for (var i = 0; i < typed.length; i++) {
        final out = buffer.feedKey(typed[i], ts);
        expect(out, isNull);
        ts = ts.add(const Duration(milliseconds: 250));
      }

      expect(buffer.feedKey('Enter', ts), isNull);
    });

    test('discards preceding slow keystrokes and captures subsequent fast scan', () {
      final buffer = HidScannerBuffer();
      var ts = DateTime(2026, 11, 15, 10, 0, 0);

      expect(buffer.feedKey('a', ts), isNull);
      ts = ts.add(const Duration(milliseconds: 250));
      expect(buffer.feedKey('b', ts), isNull);

      ts = ts.add(const Duration(milliseconds: 250));
      const barcode = '8990001112223';
      for (var i = 0; i < barcode.length; i++) {
        expect(buffer.feedKey(barcode[i], ts), isNull);
        ts = ts.add(const Duration(milliseconds: 12));
      }

      expect(buffer.feedKey('\n', ts), barcode);
    });
  });

  group('ExportService', () {
    late AppDatabase db;
    late ExportService exportService;

    final sampleReport = ReportExportData(
      storeName: 'Warung Terakota',
      periodLabel: 'Hari Ini',
      rangeLabel: '15 Nov 2026 00:00 - 15 Nov 2026 15:00 WIB',
      generatedAtUtc: DateTime.parse('2026-11-15T08:00:00Z'),
      timezone: 'Asia/Jakarta',
      grossSales: 250000,
      netSales: 225000,
      txCount: 2,
      avgBasket: 125000,
      discountTotal: 10000,
      taxTotal: 25000,
      serviceTotal: 0,
      cancelledCount: 0,
      cancelledAmount: 0,
      totalCost: 110000,
      grossProfit: 115000,
      prevGrossSales: 200000,
      deltaPercent: 25.0,
      topProducts: const [
        ReportProductRow(name: 'Kopi Susu', qty: 5, revenue: 125000),
      ],
      paymentMethods: const [
        ReportPaymentRow(method: 'cash', amount: 150000, count: 1),
        ReportPaymentRow(method: 'qris_static', amount: 100000, count: 1),
      ],
      cashiers: const [
        ReportCashierRow(name: 'Budi', grossSales: 250000, txCount: 2),
      ],
      transactions: [
        ReportTransactionRow(
          receiptNumber: 'POS-151126-A-0001',
          createdAtUtc: DateTime.parse('2026-11-15T06:00:00Z'),
          cashierName: 'Budi',
          orderType: 'dine_in',
          paymentMethod: 'cash',
          status: 'completed',
          subtotal: 150000,
          discountAmount: 10000,
          serviceAmount: 0,
          taxAmount: 10000,
          totalAmount: 150000,
          totalCostAmount: 65000,
          grossProfit: 75000,
        ),
        ReportTransactionRow(
          receiptNumber: 'POS-151126-A-0002',
          createdAtUtc: DateTime.parse('2026-11-15T07:00:00Z'),
          cashierName: 'Budi',
          orderType: 'takeaway',
          paymentMethod: 'qris_static',
          status: 'completed',
          subtotal: 100000,
          discountAmount: 0,
          serviceAmount: 0,
          taxAmount: 15000,
          totalAmount: 100000,
          totalCostAmount: 45000,
          grossProfit: 40000,
        ),
      ],
    );

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      exportService = ShareExportService();
    });

    tearDown(() async {
      await db.close();
    });

    List<String> collectAllSheetStrings(Excel excel) {
      final out = <String>[];
      for (final sheetName in excel.tables.keys) {
        final sheet = excel.tables[sheetName]!;
        for (final row in sheet.rows) {
          for (final cell in row) {
            final val = cell?.value;
            if (val != null) {
              out.add(val.toString());
            }
          }
        }
      }
      return out;
    }

    test('generateReportExcelBytes omits HPP & Laba Kotor when includeHpp is false', () async {
      final bytes = await exportService.generateReportExcelBytes(
        sampleReport,
        includeHpp: false,
      );

      final decoded = Excel.decodeBytes(bytes);
      expect(decoded.tables.keys, containsAll(['Ringkasan', 'Transaksi']));

      final txHeaders = decoded.tables['Transaksi']!.rows.first
          .map((c) => c?.value?.toString() ?? '')
          .toList();
      expect(txHeaders.join('|'), isNot(contains('HPP')));
      expect(txHeaders.join('|'), isNot(contains('Laba Kotor')));

      final allText = collectAllSheetStrings(decoded).join('\n');
      expect(allText, isNot(contains('HPP')));
      expect(allText, isNot(contains('Laba Kotor')));
      expect(allText, isNot(contains('110000')));
      expect(allText, isNot(contains('115000')));
      expect(allText, isNot(contains('\u2014')));
    });

    test('generateReportExcelBytes includes HPP & Laba Kotor when includeHpp is true', () async {
      final bytes = await exportService.generateReportExcelBytes(
        sampleReport,
        includeHpp: true,
      );

      final decoded = Excel.decodeBytes(bytes);
      final txHeaders = decoded.tables['Transaksi']!.rows.first
          .map((c) => c?.value?.toString() ?? '')
          .toList();
      expect(txHeaders, containsAll(['HPP', 'Laba Kotor']));

      final allText = collectAllSheetStrings(decoded).join('\n');
      expect(allText, contains('Total HPP'));
      expect(allText, contains('Laba Kotor'));
      expect(allText, contains('110000'));
      expect(allText, contains('115000'));
    });

    test('generateReportPdfBytes returns valid %PDF- bytes for both includeHpp states', () async {
      final pdfNoHpp = await exportService.generateReportPdfBytes(
        sampleReport,
        includeHpp: false,
      );
      expect(pdfNoHpp.length, greaterThan(200));
      expect(utf8.decode(pdfNoHpp.sublist(0, 5)), '%PDF-');

      final pdfWithHpp = await exportService.generateReportPdfBytes(
        sampleReport,
        includeHpp: true,
      );
      expect(pdfWithHpp.length, greaterThan(200));
      expect(utf8.decode(pdfWithHpp.sublist(0, 5)), '%PDF-');
    });

    test('generateOfflineBackupJson exports outbox items and schema metadata for kasir', () async {
      await db.enqueueOutboxItem(
        SyncOutboxCompanion.insert(
          mutationId: 'mut-backup-1',
          kind: 'sync_push',
          entityType: 'order',
          entityId: 'ord-1',
          action: 'order:create',
          payloadJson: '{"id":"ord-1","totalAmount":25000}',
          clientUpdatedAt: DateTime.parse('2026-11-15T08:00:00Z'),
          status: 'pending',
          createdAt: DateTime.parse('2026-11-15T08:00:00Z'),
        ),
      );

      final jsonStr = await exportService.generateOfflineBackupJson(
        db: db,
        exportedByUserId: 'user-kasir-1',
        exportedByRole: 'kasir',
        storeId: 'store-1',
        storeName: 'Warung Terakota',
        deviceId: 'dev-1',
        timezone: 'Asia/Makassar',
      );

      final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
      expect(decoded['version'], isNotNull);
      expect(decoded['schemaVersion'], db.schemaVersion);
      expect(decoded['timezone'], 'Asia/Makassar');
      expect((decoded['exportedBy'] as Map<String, dynamic>)['role'], 'kasir');
      final outbox = decoded['outbox'] as List<dynamic>;
      expect(outbox.length, 1);
      expect((outbox.first as Map<String, dynamic>)['mutationId'], 'mut-backup-1');
    });
  });

  group('Safe Unavailable Platform Ports (no google-services.json / plugin)', () {
    test('GoogleAuthPortImpl handles missing plugin/config cleanly without throwing', () async {
      final port = GoogleAuthPortImpl(serverClientId: '');
      expect(await port.isAvailable(), isFalse);
      final result = await port.signIn();
      expect(result.isAvailable, isFalse);
      expect(result.isSuccess, isFalse);
      expect(result.reason, isNotNull);
      expect(result.reason, isNotEmpty);
      await port.signOut();
    });

    test('FirebasePushNotifPort.tryInit returns unavailable status without throwing', () async {
      final port = FirebasePushNotifPort();
      final status = await port.tryInit();
      expect(status.isAvailable, isFalse);
      expect(status.token, isNull);
      expect(status.reason, isNotNull);
      expect(await port.getToken(), isNull);
      expect(await port.getInitialMessage(), isNull);
      await port.dispose();
    });

    test('PersistentDeviceInfoPort persists stable UUID fingerprint', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(() => db.close());

      final secureStorage = InMemorySecureTokenStorage();
      final port1 = PersistentDeviceInfoPort(
        db: db,
        secureStorage: secureStorage,
      );

      final id1 = await port1.getDeviceIdentity();
      expect(id1.deviceFingerprint, isNotEmpty);
      expect(id1.deviceName, isNotEmpty);
      expect(port1.cachedFingerprint, id1.deviceFingerprint);

      // New instance with same backing storage returns identical fingerprint
      final port2 = PersistentDeviceInfoPort(
        db: db,
        secureStorage: secureStorage,
      );
      expect(await port2.getDeviceFingerprint(), id1.deviceFingerprint);
    });
  });
}
