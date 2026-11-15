import 'dart:convert';
import 'dart:io';

import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../database/app_database.dart';
import '../utils/money.dart';
import '../utils/timezone.dart';
import 'printer_service.dart';

class ReportProductRow {
  final String name;
  final double qty;
  final int revenue;

  const ReportProductRow({
    required this.name,
    required this.qty,
    required this.revenue,
  });
}

class ReportPaymentRow {
  final String method;
  final int amount;
  final int count;

  const ReportPaymentRow({
    required this.method,
    required this.amount,
    required this.count,
  });
}

class ReportCashierRow {
  final String name;
  final int grossSales;
  final int txCount;

  const ReportCashierRow({
    required this.name,
    required this.grossSales,
    required this.txCount,
  });
}

class ReportTransactionRow {
  final String receiptNumber;
  final DateTime createdAtUtc;
  final String cashierName;
  final String? orderType;
  final String paymentMethod;
  final String status;
  final int subtotal;
  final int discountAmount;
  final int serviceAmount;
  final int taxAmount;
  final int totalAmount;
  final int? totalCostAmount;
  final int? grossProfit;

  const ReportTransactionRow({
    required this.receiptNumber,
    required this.createdAtUtc,
    required this.cashierName,
    this.orderType,
    required this.paymentMethod,
    required this.status,
    required this.subtotal,
    this.discountAmount = 0,
    this.serviceAmount = 0,
    this.taxAmount = 0,
    required this.totalAmount,
    this.totalCostAmount,
    this.grossProfit,
  });
}

class ReportExportData {
  final String storeName;
  final String periodLabel;
  final String rangeLabel;
  final DateTime generatedAtUtc;
  final String timezone;
  final int grossSales;
  final int netSales;
  final int txCount;
  final int avgBasket;
  final int discountTotal;
  final int taxTotal;
  final int serviceTotal;
  final int cancelledCount;
  final int cancelledAmount;
  final int? totalCost;
  final int? grossProfit;
  final int prevGrossSales;
  final double deltaPercent;
  final List<ReportProductRow> topProducts;
  final List<ReportPaymentRow> paymentMethods;
  final List<ReportCashierRow> cashiers;
  final List<ReportTransactionRow> transactions;

  const ReportExportData({
    required this.storeName,
    required this.periodLabel,
    required this.rangeLabel,
    required this.generatedAtUtc,
    this.timezone = 'Asia/Jakarta',
    required this.grossSales,
    required this.netSales,
    required this.txCount,
    required this.avgBasket,
    this.discountTotal = 0,
    this.taxTotal = 0,
    this.serviceTotal = 0,
    this.cancelledCount = 0,
    this.cancelledAmount = 0,
    this.totalCost,
    this.grossProfit,
    this.prevGrossSales = 0,
    this.deltaPercent = 0,
    this.topProducts = const [],
    this.paymentMethods = const [],
    this.cashiers = const [],
    this.transactions = const [],
  });
}

class ExportShareResult {
  final String filePath;
  final bool shared;
  final String? message;

  const ExportShareResult({
    required this.filePath,
    required this.shared,
    this.message,
  });
}

/// Abstract port for offline PDF, Excel (.xlsx), PNG/file sharing, and JSON outbox backups.
abstract class ExportService {
  Future<Uint8List> generateReportPdfBytes(
    ReportExportData data, {
    required bool includeHpp,
  });

  Future<Uint8List> generateReportExcelBytes(
    ReportExportData data, {
    required bool includeHpp,
  });

  Future<String> generateOfflineBackupJson({
    required AppDatabase db,
    String? exportedByUserId,
    String? exportedByRole,
    String? storeId,
    String? storeName,
    String? deviceId,
    String timezone = 'Asia/Jakarta',
  });

  Future<ExportShareResult> shareFile({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
    String? subject,
    String? text,
  });
}

/// Concrete offline exporter backed by `pdf`, `excel`, and `share_plus`.
class ShareExportService implements ExportService {
  const ShareExportService();

  static String _safePdfText(String input) {
    final cleaned = input
        .replaceAll('\u2014', '-')
        .replaceAll('\u2013', '-')
        .replaceAll('\u2018', "'")
        .replaceAll('\u2019', "'")
        .replaceAll('\u201C', '"')
        .replaceAll('\u201D', '"')
        .replaceAll('\u2022', '*');
    final buf = StringBuffer();
    for (final rune in cleaned.runes) {
      if (rune >= 32 && rune <= 126) {
        buf.writeCharCode(rune);
      } else {
        buf.write(' ');
      }
    }
    return buf.toString();
  }

  static String _formatStoreStamp(DateTime utc, String timezone) {
    final local = toStoreLocalDate(utc, timezone);
    final dd = local.day.toString().padLeft(2, '0');
    final mm = local.month.toString().padLeft(2, '0');
    final yyyy = local.year.toString().padLeft(4, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    return '$dd/$mm/$yyyy $hh:$min ${EscPosReceiptFormatter.timezoneShortLabel(timezone)}';
  }

  static Future<pw.ThemeData> _loadPdfTheme() async {
    try {
      final regularData = await rootBundle.load('assets/fonts/PlusJakartaSans-Regular.ttf');
      final boldData = await rootBundle.load('assets/fonts/PlusJakartaSans-Bold.ttf');
      return pw.ThemeData.withFont(
        base: pw.Font.ttf(regularData),
        bold: pw.Font.ttf(boldData),
      );
    } on FlutterError {
      return pw.ThemeData.withFont(
        base: pw.Font.helvetica(),
        bold: pw.Font.helveticaBold(),
      );
    } on MissingPluginException {
      return pw.ThemeData.withFont(
        base: pw.Font.helvetica(),
        bold: pw.Font.helveticaBold(),
      );
    } on Exception {
      return pw.ThemeData.withFont(
        base: pw.Font.helvetica(),
        bold: pw.Font.helveticaBold(),
      );
    }
  }

  @override
  Future<Uint8List> generateReportPdfBytes(
    ReportExportData data, {
    required bool includeHpp,
  }) async {
    final doc = pw.Document(
      theme: await _loadPdfTheme(),
    );

    final summaryRows = <List<String>>[
      ['Penjualan Bersih', formatRupiah(data.netSales)],
      ['Penjualan Kotor', formatRupiah(data.grossSales)],
      if (includeHpp) ...[
        ['Total HPP', formatRupiah(data.totalCost ?? 0)],
        ['Laba Kotor', formatRupiah(data.grossProfit ?? (data.netSales - (data.totalCost ?? 0)))],
      ],
      ['Jumlah Transaksi', '${data.txCount}'],
      ['Rata-rata Struk', formatRupiah(data.avgBasket)],
      ['Total Diskon', formatRupiah(data.discountTotal)],
      ['Total Service', formatRupiah(data.serviceTotal)],
      ['Total Pajak', formatRupiah(data.taxTotal)],
      ['Transaksi Batal', '${data.cancelledCount} (${formatRupiah(data.cancelledAmount)})'],
      ['Periode Sebelumnya', formatRupiah(data.prevGrossSales)],
      ['Perubahan (%)', '${data.deltaPercent.toStringAsFixed(1)}%'],
    ];

    final txHeaders = <String>[
      'No. Struk',
      'Waktu',
      'Kasir',
      'Metode',
      'Total',
      if (includeHpp) ...['HPP', 'Laba Kotor'],
    ];

    final txDataRows = data.transactions.map((tx) {
      final txCost = tx.totalCostAmount ?? 0;
      final txNet = tx.totalAmount - tx.serviceAmount - tx.taxAmount;
      final txProfit = tx.grossProfit ?? (txNet - txCost);
      return <String>[
        _safePdfText(tx.receiptNumber),
        _formatStoreStamp(tx.createdAtUtc, data.timezone),
        _safePdfText(tx.cashierName),
        _safePdfText(EscPosReceiptFormatter.paymentMethodLabel(tx.paymentMethod)),
        formatRupiah(tx.totalAmount),
        if (includeHpp) ...[
          formatRupiah(txCost),
          formatRupiah(txProfit),
        ],
      ];
    }).toList();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        footer: (context) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              kBobKasirReceiptFooter,
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
            ),
            pw.Text(
              'Hal ${context.pageNumber} dari ${context.pagesCount}',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
            ),
          ],
        ),
        build: (context) => [
          pw.Text(
            _safePdfText('Laporan Penjualan - ${data.storeName}'),
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            _safePdfText('${data.periodLabel} (${data.rangeLabel})'),
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
          ),
          pw.Text(
            _safePdfText('Dicetak: ${_formatStoreStamp(data.generatedAtUtc, data.timezone)}'),
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 14),
          pw.Text(
            'Ringkasan',
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: const ['Metrik', 'Nilai'],
            data: summaryRows.map((r) => r.map(_safePdfText).toList()).toList(),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
            cellStyle: const pw.TextStyle(fontSize: 9),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
          ),
          if (data.paymentMethods.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            pw.Text(
              'Metode Pembayaran',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            pw.TableHelper.fromTextArray(
              headers: const ['Metode', 'Jumlah', 'Nominal'],
              data: data.paymentMethods
                  .map((p) => [
                        _safePdfText(EscPosReceiptFormatter.paymentMethodLabel(p.method)),
                        '${p.count}',
                        formatRupiah(p.amount),
                      ])
                  .toList(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
              cellStyle: const pw.TextStyle(fontSize: 9),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
            ),
          ],
          if (data.topProducts.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            pw.Text(
              'Produk Terlaris',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            pw.TableHelper.fromTextArray(
              headers: const ['Produk', 'Qty', 'Penjualan'],
              data: data.topProducts
                  .map((prod) => [
                        _safePdfText(prod.name),
                        EscPosReceiptFormatter.formatQty(prod.qty),
                        formatRupiah(prod.revenue),
                      ])
                  .toList(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
              cellStyle: const pw.TextStyle(fontSize: 9),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
            ),
          ],
          if (txDataRows.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            pw.Text(
              'Rincian Transaksi',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            pw.TableHelper.fromTextArray(
              headers: txHeaders,
              data: txDataRows,
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8),
              cellStyle: const pw.TextStyle(fontSize: 8),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
            ),
          ],
        ],
      ),
    );

    return Uint8List.fromList(await doc.save());
  }

  @override
  Future<Uint8List> generateReportExcelBytes(
    ReportExportData data, {
    required bool includeHpp,
  }) async {
    final excel = Excel.createExcel();
    excel.rename('Sheet1', 'Ringkasan');

    final summarySheet = excel['Ringkasan'];
    summarySheet.appendRow([TextCellValue('Toko'), TextCellValue(data.storeName)]);
    summarySheet.appendRow([TextCellValue('Periode'), TextCellValue(data.periodLabel)]);
    summarySheet.appendRow([TextCellValue('Rentang'), TextCellValue(data.rangeLabel)]);
    summarySheet.appendRow([
      TextCellValue('Dicetak'),
      TextCellValue(_formatStoreStamp(data.generatedAtUtc, data.timezone)),
    ]);
    summarySheet.appendRow([TextCellValue('')]);
    summarySheet.appendRow([TextCellValue('Metrik'), TextCellValue('Nilai')]);
    summarySheet.appendRow([TextCellValue('Penjualan Bersih'), IntCellValue(data.netSales)]);
    summarySheet.appendRow([TextCellValue('Penjualan Kotor'), IntCellValue(data.grossSales)]);
    if (includeHpp) {
      final totalCostVal = data.totalCost ?? 0;
      final grossProfitVal = data.grossProfit ?? (data.netSales - totalCostVal);
      summarySheet.appendRow([TextCellValue('Total HPP'), IntCellValue(totalCostVal)]);
      summarySheet.appendRow([TextCellValue('Laba Kotor'), IntCellValue(grossProfitVal)]);
    }
    summarySheet.appendRow([TextCellValue('Jumlah Transaksi'), IntCellValue(data.txCount)]);
    summarySheet.appendRow([TextCellValue('Rata-rata Struk'), IntCellValue(data.avgBasket)]);
    summarySheet.appendRow([TextCellValue('Total Diskon'), IntCellValue(data.discountTotal)]);
    summarySheet.appendRow([TextCellValue('Total Service'), IntCellValue(data.serviceTotal)]);
    summarySheet.appendRow([TextCellValue('Total Pajak'), IntCellValue(data.taxTotal)]);
    summarySheet.appendRow([TextCellValue('Transaksi Batal'), IntCellValue(data.cancelledCount)]);
    summarySheet.appendRow([TextCellValue('Nominal Batal'), IntCellValue(data.cancelledAmount)]);
    summarySheet.appendRow([TextCellValue('Periode Sebelumnya'), IntCellValue(data.prevGrossSales)]);
    summarySheet.appendRow([TextCellValue('Perubahan (%)'), DoubleCellValue(data.deltaPercent)]);

    if (data.paymentMethods.isNotEmpty) {
      summarySheet.appendRow([TextCellValue('')]);
      summarySheet.appendRow([
        TextCellValue('Metode Pembayaran'),
        TextCellValue('Jumlah'),
        TextCellValue('Nominal'),
      ]);
      for (final p in data.paymentMethods) {
        summarySheet.appendRow([
          TextCellValue(EscPosReceiptFormatter.paymentMethodLabel(p.method)),
          IntCellValue(p.count),
          IntCellValue(p.amount),
        ]);
      }
    }

    if (data.topProducts.isNotEmpty) {
      summarySheet.appendRow([TextCellValue('')]);
      summarySheet.appendRow([
        TextCellValue('Produk Terlaris'),
        TextCellValue('Qty'),
        TextCellValue('Penjualan'),
      ]);
      for (final prod in data.topProducts) {
        summarySheet.appendRow([
          TextCellValue(prod.name),
          DoubleCellValue(prod.qty),
          IntCellValue(prod.revenue),
        ]);
      }
    }

    if (data.cashiers.isNotEmpty) {
      summarySheet.appendRow([TextCellValue('')]);
      summarySheet.appendRow([
        TextCellValue('Kasir'),
        TextCellValue('Transaksi'),
        TextCellValue('Penjualan'),
      ]);
      for (final c in data.cashiers) {
        summarySheet.appendRow([
          TextCellValue(c.name),
          IntCellValue(c.txCount),
          IntCellValue(c.grossSales),
        ]);
      }
    }

    final txSheet = excel['Transaksi'];
    txSheet.appendRow([
      TextCellValue('No. Struk'),
      TextCellValue('Waktu'),
      TextCellValue('Kasir'),
      TextCellValue('Tipe'),
      TextCellValue('Metode Bayar'),
      TextCellValue('Status'),
      TextCellValue('Subtotal'),
      TextCellValue('Diskon'),
      TextCellValue('Service'),
      TextCellValue('Pajak'),
      TextCellValue('Total'),
      if (includeHpp) ...[
        TextCellValue('HPP'),
        TextCellValue('Laba Kotor'),
      ],
    ]);

    for (final tx in data.transactions) {
      final txCost = tx.totalCostAmount ?? 0;
      final txNet = tx.totalAmount - tx.serviceAmount - tx.taxAmount;
      final txProfit = tx.grossProfit ?? (txNet - txCost);
      txSheet.appendRow([
        TextCellValue(tx.receiptNumber),
        TextCellValue(_formatStoreStamp(tx.createdAtUtc, data.timezone)),
        TextCellValue(tx.cashierName),
        TextCellValue(EscPosReceiptFormatter.orderTypeLabel(tx.orderType)),
        TextCellValue(EscPosReceiptFormatter.paymentMethodLabel(tx.paymentMethod)),
        TextCellValue(tx.status),
        IntCellValue(tx.subtotal),
        IntCellValue(tx.discountAmount),
        IntCellValue(tx.serviceAmount),
        IntCellValue(tx.taxAmount),
        IntCellValue(tx.totalAmount),
        if (includeHpp) ...[
          IntCellValue(txCost),
          IntCellValue(txProfit),
        ],
      ]);
    }

    final encoded = excel.save();
    if (encoded == null) {
      throw StateError('Gagal membuat file Excel.');
    }
    return Uint8List.fromList(encoded);
  }

  @override
  Future<String> generateOfflineBackupJson({
    required AppDatabase db,
    String? exportedByUserId,
    String? exportedByRole,
    String? storeId,
    String? storeName,
    String? deviceId,
    String timezone = 'Asia/Jakarta',
  }) async {
    final baseJson = await db.buildOfflineOutboxBackupJson();
    final payload = jsonDecode(baseJson) as Map<String, dynamic>;

    payload['schemaVersion'] = db.schemaVersion;
    payload['timezone'] = kIndonesianTimezones.contains(timezone) ? timezone : 'Asia/Jakarta';
    payload['store'] = {
      'id': ?storeId,
      'name': ?storeName,
    };
    payload['exportedBy'] = {
      'userId': ?exportedByUserId,
      'role': ?exportedByRole,
      'deviceId': ?deviceId,
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  @override
  Future<ExportShareResult> shareFile({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
    String? subject,
    String? text,
  }) async {
    final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    Directory targetDir;
    try {
      targetDir = await getTemporaryDirectory();
    } on MissingPluginException {
      targetDir = Directory.systemTemp;
    } on PlatformException {
      targetDir = Directory.systemTemp;
    } on FlutterError {
      targetDir = Directory.systemTemp;
    }

    final outFile = File(p.join(targetDir.path, safeName));
    await outFile.writeAsBytes(bytes, flush: true);

    try {
      final result = await SharePlus.instance.share(
        ShareParams(
          files: [XFile(outFile.path, mimeType: mimeType, name: safeName)],
          subject: subject,
          text: text,
        ),
      );
      return ExportShareResult(
        filePath: outFile.path,
        shared: result.status == ShareResultStatus.success,
      );
    } on MissingPluginException {
      return ExportShareResult(
        filePath: outFile.path,
        shared: false,
        message: 'File tersimpan di ${outFile.path}',
      );
    } on PlatformException catch (e) {
      return ExportShareResult(
        filePath: outFile.path,
        shared: false,
        message: e.message ?? 'File tersimpan di ${outFile.path}',
      );
    } on FlutterError catch (e) {
      return ExportShareResult(
        filePath: outFile.path,
        shared: false,
        message: 'File tersimpan di ${outFile.path} (${e.message})',
      );
    }
  }
}

final exportServiceProvider = Provider<ExportService>((ref) {
  return const ShareExportService();
});
