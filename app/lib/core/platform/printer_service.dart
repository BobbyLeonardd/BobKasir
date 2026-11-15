import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

import '../utils/money.dart';
import '../utils/timezone.dart';

/// Exact backend OrderPrintLog.printType wire values.
const String kPrintTypeReceipt = 'receipt';
const String kPrintTypeKitchen = 'kitchen';
const String kPrintTypeVoidSlip = 'void_slip';

/// Mandatory watermark stamped on every printed BobKasir slip.
const String kBobKasirReceiptFooter = 'Dibuat dengan BobKasir';

enum PaperWidth {
  mm58(384, 32),
  mm80(576, 48);

  final int widthPx;
  final int charsPerLine;

  const PaperWidth(this.widthPx, this.charsPerLine);
}

enum PrintMode {
  escPosText,
  rasterImage,
}

enum DrawerTriggerMode {
  cashOnly,
  allPayments,
}

class PrinterDeviceInfo {
  final String name;
  final String macAddress;

  const PrinterDeviceInfo({
    required this.name,
    required this.macAddress,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PrinterDeviceInfo &&
          other.name == name &&
          other.macAddress == macAddress;

  @override
  int get hashCode => Object.hash(name, macAddress);
}

class PrinterSettingsData {
  final String? primaryMac;
  final String? primaryName;
  final String? kitchenMac;
  final String? kitchenName;
  final PaperWidth paperWidth;
  final PrintMode printMode;
  final int copies;
  final bool cashDrawerEnabled;
  final int drawerPin;
  final DrawerTriggerMode drawerTriggerMode;
  final bool autoPrintReceipt;
  final bool autoPrintKitchen;

  const PrinterSettingsData({
    this.primaryMac,
    this.primaryName,
    this.kitchenMac,
    this.kitchenName,
    this.paperWidth = PaperWidth.mm58,
    this.printMode = PrintMode.escPosText,
    this.copies = 1,
    this.cashDrawerEnabled = false,
    this.drawerPin = 2,
    this.drawerTriggerMode = DrawerTriggerMode.cashOnly,
    this.autoPrintReceipt = false,
    this.autoPrintKitchen = false,
  });

  PrinterSettingsData copyWith({
    String? primaryMac,
    String? primaryName,
    String? kitchenMac,
    String? kitchenName,
    PaperWidth? paperWidth,
    PrintMode? printMode,
    int? copies,
    bool? cashDrawerEnabled,
    int? drawerPin,
    DrawerTriggerMode? drawerTriggerMode,
    bool? autoPrintReceipt,
    bool? autoPrintKitchen,
  }) {
    return PrinterSettingsData(
      primaryMac: primaryMac ?? this.primaryMac,
      primaryName: primaryName ?? this.primaryName,
      kitchenMac: kitchenMac ?? this.kitchenMac,
      kitchenName: kitchenName ?? this.kitchenName,
      paperWidth: paperWidth ?? this.paperWidth,
      printMode: printMode ?? this.printMode,
      copies: copies ?? this.copies,
      cashDrawerEnabled: cashDrawerEnabled ?? this.cashDrawerEnabled,
      drawerPin: drawerPin ?? this.drawerPin,
      drawerTriggerMode: drawerTriggerMode ?? this.drawerTriggerMode,
      autoPrintReceipt: autoPrintReceipt ?? this.autoPrintReceipt,
      autoPrintKitchen: autoPrintKitchen ?? this.autoPrintKitchen,
    );
  }
}

class ReceiptItemLine {
  final String productName;
  final double qty;
  final String unit;
  final int unitPrice;
  final int lineTotal;
  final List<String> options;
  final int discountAmount;
  final String? notes;
  final bool isVoided;

  const ReceiptItemLine({
    required this.productName,
    required this.qty,
    this.unit = 'pcs',
    required this.unitPrice,
    required this.lineTotal,
    this.options = const [],
    this.discountAmount = 0,
    this.notes,
    this.isVoided = false,
  });
}

class ReceiptPaymentLine {
  final String method;
  final int amount;
  final int? receivedAmount;
  final int changeAmount;
  final String? splitLabel;
  final String? referenceNumber;

  const ReceiptPaymentLine({
    required this.method,
    required this.amount,
    this.receivedAmount,
    this.changeAmount = 0,
    this.splitLabel,
    this.referenceNumber,
  });
}

class ReceiptPrintPayload {
  final String storeName;
  final String? address;
  final String? phone;
  final String? footerText;
  final Uint8List? logoBytes;
  final String receiptNumber;
  final DateTime createdAtUtc;
  final String timezone;
  final String? cashierName;
  final String? orderType;
  final String? tableNumber;
  final String? customerName;
  final String? notes;
  final List<ReceiptItemLine> items;
  final int subtotal;
  final int discountAmount;
  final int dpDeduction;
  final int serviceAmount;
  final int taxAmount;
  final bool taxInclusive;
  final int roundingAmount;
  final int totalAmount;
  final int paidAmount;
  final List<ReceiptPaymentLine> payments;
  final bool showCashierName;
  final bool showTableNumber;
  final bool showOrderType;
  final bool showCustomerName;
  final bool showTaxDetail;
  final bool isReprint;
  final int copyNumber;
  final PaperWidth paperWidth;

  const ReceiptPrintPayload({
    required this.storeName,
    this.address,
    this.phone,
    this.footerText,
    this.logoBytes,
    required this.receiptNumber,
    required this.createdAtUtc,
    this.timezone = 'Asia/Jakarta',
    this.cashierName,
    this.orderType,
    this.tableNumber,
    this.customerName,
    this.notes,
    required this.items,
    required this.subtotal,
    this.discountAmount = 0,
    this.dpDeduction = 0,
    this.serviceAmount = 0,
    this.taxAmount = 0,
    this.taxInclusive = false,
    this.roundingAmount = 0,
    required this.totalAmount,
    this.paidAmount = 0,
    this.payments = const [],
    this.showCashierName = true,
    this.showTableNumber = true,
    this.showOrderType = true,
    this.showCustomerName = true,
    this.showTaxDetail = true,
    this.isReprint = false,
    this.copyNumber = 1,
    this.paperWidth = PaperWidth.mm58,
  });

  ReceiptPrintPayload copyWith({
    String? timezone,
    bool? isReprint,
    int? copyNumber,
    PaperWidth? paperWidth,
    Uint8List? logoBytes,
  }) {
    return ReceiptPrintPayload(
      storeName: storeName,
      address: address,
      phone: phone,
      footerText: footerText,
      logoBytes: logoBytes ?? this.logoBytes,
      receiptNumber: receiptNumber,
      createdAtUtc: createdAtUtc,
      timezone: timezone ?? this.timezone,
      cashierName: cashierName,
      orderType: orderType,
      tableNumber: tableNumber,
      customerName: customerName,
      notes: notes,
      items: items,
      subtotal: subtotal,
      discountAmount: discountAmount,
      dpDeduction: dpDeduction,
      serviceAmount: serviceAmount,
      taxAmount: taxAmount,
      taxInclusive: taxInclusive,
      roundingAmount: roundingAmount,
      totalAmount: totalAmount,
      paidAmount: paidAmount,
      payments: payments,
      showCashierName: showCashierName,
      showTableNumber: showTableNumber,
      showOrderType: showOrderType,
      showCustomerName: showCustomerName,
      showTaxDetail: showTaxDetail,
      isReprint: isReprint ?? this.isReprint,
      copyNumber: copyNumber ?? this.copyNumber,
      paperWidth: paperWidth ?? this.paperWidth,
    );
  }
}

class KitchenPrintPayload {
  final String storeName;
  final String receiptNumber;
  final DateTime createdAtUtc;
  final String timezone;
  final String? cashierName;
  final String? orderType;
  final String? tableNumber;
  final String? customerName;
  final String? notes;
  final List<ReceiptItemLine> items;
  final bool isReprint;
  final bool isAdditionalItems;
  final PaperWidth paperWidth;

  const KitchenPrintPayload({
    required this.storeName,
    required this.receiptNumber,
    required this.createdAtUtc,
    this.timezone = 'Asia/Jakarta',
    this.cashierName,
    this.orderType,
    this.tableNumber,
    this.customerName,
    this.notes,
    required this.items,
    this.isReprint = false,
    this.isAdditionalItems = false,
    this.paperWidth = PaperWidth.mm58,
  });

  KitchenPrintPayload copyWith({
    bool? isReprint,
    bool? isAdditionalItems,
    PaperWidth? paperWidth,
    String? timezone,
  }) {
    return KitchenPrintPayload(
      storeName: storeName,
      receiptNumber: receiptNumber,
      createdAtUtc: createdAtUtc,
      timezone: timezone ?? this.timezone,
      cashierName: cashierName,
      orderType: orderType,
      tableNumber: tableNumber,
      customerName: customerName,
      notes: notes,
      items: items,
      isReprint: isReprint ?? this.isReprint,
      isAdditionalItems: isAdditionalItems ?? this.isAdditionalItems,
      paperWidth: paperWidth ?? this.paperWidth,
    );
  }
}

class VoidSlipPrintPayload {
  final String storeName;
  final String receiptNumber;
  final DateTime voidedAtUtc;
  final String timezone;
  final String cashierName;
  final String? approvedByName;
  final String? tableNumber;
  final String? orderType;
  final String? customerName;
  final ReceiptItemLine item;
  final String voidReason;
  final bool isReprint;
  final PaperWidth paperWidth;

  const VoidSlipPrintPayload({
    required this.storeName,
    required this.receiptNumber,
    required this.voidedAtUtc,
    this.timezone = 'Asia/Jakarta',
    required this.cashierName,
    this.approvedByName,
    this.tableNumber,
    this.orderType,
    this.customerName,
    required this.item,
    required this.voidReason,
    this.isReprint = false,
    this.paperWidth = PaperWidth.mm58,
  });

  VoidSlipPrintPayload copyWith({
    bool? isReprint,
    PaperWidth? paperWidth,
    String? timezone,
  }) {
    return VoidSlipPrintPayload(
      storeName: storeName,
      receiptNumber: receiptNumber,
      voidedAtUtc: voidedAtUtc,
      timezone: timezone ?? this.timezone,
      cashierName: cashierName,
      approvedByName: approvedByName,
      tableNumber: tableNumber,
      orderType: orderType,
      customerName: customerName,
      item: item,
      voidReason: voidReason,
      isReprint: isReprint ?? this.isReprint,
      paperWidth: paperWidth ?? this.paperWidth,
    );
  }
}

class ShiftReportPrintPayload {
  final String storeName;
  final String cashierName;
  final String? deviceName;
  final DateTime openedAtUtc;
  final DateTime? closedAtUtc;
  final String timezone;
  final int openingCash;
  final int cashSalesTotal;
  final int cashInTotal;
  final int cashOutTotal;
  final int cashRefundTotal;
  final int expectedCash;
  final int? countedCash;
  final int? cashDifference;
  final int totalSales;
  final int txCount;
  final Map<String, int> paymentBreakdown;
  final String? notes;
  final bool isReprint;
  final PaperWidth paperWidth;

  const ShiftReportPrintPayload({
    required this.storeName,
    required this.cashierName,
    this.deviceName,
    required this.openedAtUtc,
    this.closedAtUtc,
    this.timezone = 'Asia/Jakarta',
    required this.openingCash,
    this.cashSalesTotal = 0,
    this.cashInTotal = 0,
    this.cashOutTotal = 0,
    this.cashRefundTotal = 0,
    required this.expectedCash,
    this.countedCash,
    this.cashDifference,
    required this.totalSales,
    required this.txCount,
    this.paymentBreakdown = const {},
    this.notes,
    this.isReprint = false,
    this.paperWidth = PaperWidth.mm58,
  });
}

class DashboardSummaryPrintPayload {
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
  final int? totalCost;
  final int? grossProfit;
  final bool includeHpp;
  final List<({String name, double qty, int revenue})> topProducts;
  final List<({String method, int amount, int count})> paymentBreakdown;
  final PaperWidth paperWidth;

  const DashboardSummaryPrintPayload({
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
    this.totalCost,
    this.grossProfit,
    this.includeHpp = false,
    this.topProducts = const [],
    this.paymentBreakdown = const [],
    this.paperWidth = PaperWidth.mm58,
  });
}

/// Generates ESC/POS RJ11 cash drawer pulse commands.
class EscPosDrawerCommand {
  const EscPosDrawerCommand._();

  /// Builds `ESC p m t1 t2`: Pin 2 -> m=0x00, Pin 5 -> m=0x01.
  static List<int> pulse(int pin, {int t1 = 25, int t2 = 250}) {
    final m = pin == 5 ? 0x01 : 0x00;
    return [0x1B, 0x70, m, t1.clamp(0, 255), t2.clamp(0, 255)];
  }
}

/// Encodes images into chunked ESC/POS `GS v 0` raster strips (`<= chunkRows`)
/// so low-memory 58mm thermal printers never drop rows mid-receipt.
class EscPosChunkBuilder {
  const EscPosChunkBuilder._();

  static List<List<int>> encodeRasterChunks(
    img.Image image, {
    required int paperWidthPx,
    int chunkRows = 24,
  }) {
    if (paperWidthPx <= 0) {
      throw ArgumentError.value(paperWidthPx, 'paperWidthPx', 'Must be positive');
    }
    if (chunkRows <= 0) {
      throw ArgumentError.value(chunkRows, 'chunkRows', 'Must be positive');
    }
    if (image.width <= 0 || image.height <= 0) {
      return const [];
    }

    var work = image;
    if (work.hasPalette) {
      work = work.convert(format: img.Format.uint8, numChannels: 4, alpha: 255);
    }
    if (work.width > paperWidthPx) {
      final scaledHeight = math.max(1, (work.height * paperWidthPx / work.width).round());
      work = img.copyResize(
        work,
        width: paperWidthPx,
        height: scaledHeight,
        interpolation: img.Interpolation.average,
      );
    }

    final widthBytes = (paperWidthPx + 7) ~/ 8;
    final offsetX = (paperWidthPx - work.width) ~/ 2;
    final xL = widthBytes & 0xFF;
    final xH = (widthBytes >> 8) & 0xFF;
    final chunks = <List<int>>[];

    for (var yStart = 0; yStart < work.height; yStart += chunkRows) {
      final yEnd = math.min(yStart + chunkRows, work.height);
      final stripRows = yEnd - yStart;
      final strip = Uint8List(8 + widthBytes * stripRows);

      // GS v 0 m xL xH yL yH
      strip[0] = 0x1D;
      strip[1] = 0x76;
      strip[2] = 0x30;
      strip[3] = 0x00;
      strip[4] = xL;
      strip[5] = xH;
      strip[6] = stripRows & 0xFF;
      strip[7] = (stripRows >> 8) & 0xFF;

      var writeIdx = 8;
      for (var y = yStart; y < yEnd; y++) {
        for (var bx = 0; bx < widthBytes; bx++) {
          var byteVal = 0;
          for (var bit = 0; bit < 8; bit++) {
            final px = bx * 8 + bit;
            final srcX = px - offsetX;
            if (srcX >= 0 && srcX < work.width) {
              if (_isDarkPixel(work.getPixel(srcX, y), work.numChannels)) {
                byteVal |= (0x80 >> bit);
              }
            }
          }
          strip[writeIdx++] = byteVal;
        }
      }

      chunks.add(strip);
    }

    return chunks;
  }

  static bool _isDarkPixel(img.Pixel pixel, int numChannels) {
    // 1-channel grayscale images only populate r, so g/b are 0 in image v4.
    if (numChannels == 1) {
      return pixel.rNormalized < 0.5;
    }
    if (numChannels == 2) {
      if (pixel.gNormalized < 0.5) return false;
      return pixel.rNormalized < 0.5;
    }
    if (numChannels >= 4 && pixel.aNormalized < 0.5) {
      return false;
    }
    final lum = 0.299 * pixel.rNormalized +
        0.587 * pixel.gNormalized +
        0.114 * pixel.bNormalized;
    return lum < 0.5;
  }
}

/// Pure-Dart ESC/POS receipt, kitchen, void, shift, and summary builder.
class EscPosReceiptFormatter {
  const EscPosReceiptFormatter._();

  static const List<int> _cmdInit = [0x1B, 0x40]; // ESC @
  static const List<int> _cmdAlignLeft = [0x1B, 0x61, 0x00];
  static const List<int> _cmdAlignCenter = [0x1B, 0x61, 0x01];
  static const List<int> _cmdBoldOn = [0x1B, 0x45, 0x01];
  static const List<int> _cmdBoldOff = [0x1B, 0x45, 0x00];
  static const List<int> _cmdFeedAndCut = [0x1B, 0x64, 0x03, 0x1D, 0x56, 0x01];

  static String timezoneShortLabel(String timezone) {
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

  static String formatStoreDateTime(DateTime utc, [String timezone = 'Asia/Jakarta']) {
    final local = toStoreLocalDate(utc, timezone);
    final dd = local.day.toString().padLeft(2, '0');
    final mm = local.month.toString().padLeft(2, '0');
    final yyyy = local.year.toString().padLeft(4, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    return '$dd/$mm/$yyyy $hh:$min ${timezoneShortLabel(timezone)}';
  }

  static String formatQty(double qty) {
    if ((qty - qty.roundToDouble()).abs() < 0.0005) {
      return qty.round().toString();
    }
    return qty
        .toStringAsFixed(3)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '')
        .replaceAll('.', ',');
  }

  static String orderTypeLabel(String? orderType) {
    switch (orderType) {
      case 'dine_in':
        return 'Makan di Tempat';
      case 'takeaway':
      case 'take_away':
        return 'Bungkus';
      case 'delivery':
        return 'Delivery';
      case 'reguler':
      case null:
      case '':
        return 'Reguler';
      default:
        return orderType;
    }
  }

  static String paymentMethodLabel(String method) {
    switch (method) {
      case 'cash':
        return 'Tunai';
      case 'qris_static':
      case 'store_qris':
        return 'QRIS Toko';
      case 'edc':
        return 'Debit/Kredit EDC';
      case 'transfer':
        return 'Transfer Bank';
      case 'ewallet':
        return 'E-Wallet';
      default:
        return method;
    }
  }

  static List<String> formatReceiptLines(ReceiptPrintPayload payload) {
    final width = payload.paperWidth.charsPerLine;
    final lines = <String>[];

    if (payload.isReprint) {
      lines.addAll(_wrapCenter('*** CETAK ULANG ***', width));
    }

    lines.addAll(_wrapCenter(payload.storeName, width));
    if (_hasText(payload.address)) {
      lines.addAll(_wrapCenter(payload.address!, width));
    }
    if (_hasText(payload.phone)) {
      lines.addAll(_wrapCenter('Telp: ${payload.phone!}', width));
    }
    lines.add(_divider(width));

    lines.addAll(_keyValue('No. Struk', payload.receiptNumber, width));
    lines.addAll(_keyValue(
      'Waktu',
      formatStoreDateTime(payload.createdAtUtc, payload.timezone),
      width,
    ));
    if (payload.showCashierName && _hasText(payload.cashierName)) {
      lines.addAll(_keyValue('Kasir', payload.cashierName!, width));
    }
    if (payload.showOrderType && _hasText(payload.orderType)) {
      lines.addAll(_keyValue('Tipe', orderTypeLabel(payload.orderType), width));
    }
    if (payload.showTableNumber && _hasText(payload.tableNumber)) {
      lines.addAll(_keyValue('Meja', payload.tableNumber!, width));
    }
    if (payload.showCustomerName && _hasText(payload.customerName)) {
      lines.addAll(_keyValue('Tamu', payload.customerName!, width));
    }

    lines.add(_divider(width));

    for (final item in payload.items) {
      if (item.isVoided) continue;
      lines.addAll(_wrapLeft(item.productName, width));
      final leftPart =
          '  ${formatQty(item.qty)} ${item.unit} x ${formatRupiah(item.unitPrice)}';
      final rightPart = formatRupiah(item.lineTotal);
      lines.addAll(_keyValue(leftPart, rightPart, width));
      for (final opt in item.options) {
        lines.addAll(_wrapLeft('  + $opt', width));
      }
      if (item.discountAmount > 0) {
        lines.addAll(_keyValue('  Diskon Item', '-${formatRupiah(item.discountAmount)}', width));
      }
      if (_hasText(item.notes)) {
        lines.addAll(_wrapLeft('  Catatan: ${item.notes!}', width));
      }
    }

    lines.add(_divider(width));
    lines.addAll(_keyValue('Subtotal', formatRupiah(payload.subtotal), width));
    if (payload.discountAmount > 0) {
      lines.addAll(_keyValue('Diskon', '-${formatRupiah(payload.discountAmount)}', width));
    }
    if (payload.dpDeduction > 0) {
      lines.addAll(_keyValue('Potongan DP', '-${formatRupiah(payload.dpDeduction)}', width));
    }
    if (payload.showTaxDetail) {
      if (payload.serviceAmount > 0) {
        lines.addAll(_keyValue('Service', formatRupiah(payload.serviceAmount), width));
      }
      if (payload.taxAmount > 0) {
        final taxLabel = payload.taxInclusive ? 'Pajak (Inklusif)' : 'Pajak';
        lines.addAll(_keyValue(taxLabel, formatRupiah(payload.taxAmount), width));
      }
    }
    if (payload.roundingAmount != 0) {
      lines.addAll(_keyValue('Pembulatan', formatRupiah(payload.roundingAmount), width));
    }
    lines.addAll(_keyValue('TOTAL', formatRupiah(payload.totalAmount), width));

    if (payload.payments.isNotEmpty) {
      lines.add(_divider(width));
      for (final p in payload.payments) {
        final label = _hasText(p.splitLabel)
            ? '${paymentMethodLabel(p.method)} (${p.splitLabel})'
            : paymentMethodLabel(p.method);
        lines.addAll(_keyValue(label, formatRupiah(p.amount), width));
        if (p.receivedAmount != null && p.receivedAmount! > 0) {
          lines.addAll(_keyValue('  Diterima', formatRupiah(p.receivedAmount!), width));
        }
        if (p.changeAmount > 0) {
          lines.addAll(_keyValue('  Kembali', formatRupiah(p.changeAmount), width));
        }
        if (_hasText(p.referenceNumber)) {
          lines.addAll(_wrapLeft('  Ref: ${p.referenceNumber!}', width));
        }
      }
    } else if (payload.paidAmount > 0) {
      lines.addAll(_keyValue('Dibayar', formatRupiah(payload.paidAmount), width));
    }

    if (_hasText(payload.notes)) {
      lines.add(_divider(width));
      lines.addAll(_wrapLeft('Catatan: ${payload.notes!}', width));
    }

    lines.add(_divider(width));
    if (_hasText(payload.footerText)) {
      lines.addAll(_wrapCenter(payload.footerText!, width));
    }
    lines.addAll(_wrapCenter(kBobKasirReceiptFooter, width));

    return lines;
  }

  static List<String> formatKitchenLines(KitchenPrintPayload payload) {
    final width = payload.paperWidth.charsPerLine;
    final lines = <String>[];

    if (payload.isReprint) {
      lines.addAll(_wrapCenter('*** CETAK ULANG ***', width));
    }
    lines.addAll(_wrapCenter(
      payload.isAdditionalItems ? 'TAMBAHAN PESANAN DAPUR' : 'STRUK DAPUR',
      width,
    ));
    lines.addAll(_wrapCenter(payload.storeName, width));
    lines.add(_divider(width));
    lines.addAll(_keyValue('No. Struk', payload.receiptNumber, width));
    lines.addAll(_keyValue(
      'Waktu',
      formatStoreDateTime(payload.createdAtUtc, payload.timezone),
      width,
    ));
    if (_hasText(payload.orderType)) {
      lines.addAll(_keyValue('Tipe', orderTypeLabel(payload.orderType).toUpperCase(), width));
    }
    if (_hasText(payload.tableNumber)) {
      lines.addAll(_keyValue('Meja', payload.tableNumber!.toUpperCase(), width));
    }
    if (_hasText(payload.customerName)) {
      lines.addAll(_keyValue('Tamu', payload.customerName!, width));
    }
    if (_hasText(payload.cashierName)) {
      lines.addAll(_keyValue('Kasir', payload.cashierName!, width));
    }
    lines.add(_divider(width));

    for (final item in payload.items) {
      if (item.isVoided) continue;
      final line = '${formatQty(item.qty)}x ${item.productName.toUpperCase()}';
      lines.addAll(_wrapLeft(line, width));
      for (final opt in item.options) {
        lines.addAll(_wrapLeft('  + ${opt.toUpperCase()}', width));
      }
      if (_hasText(item.notes)) {
        lines.addAll(_wrapLeft('  CATATAN: ${item.notes!.toUpperCase()}', width));
      }
    }

    if (_hasText(payload.notes)) {
      lines.add(_divider(width));
      lines.addAll(_wrapLeft('CATATAN ORDER: ${payload.notes!.toUpperCase()}', width));
    }
    lines.add(_divider(width));
    lines.addAll(_wrapCenter(kBobKasirReceiptFooter, width));
    return lines;
  }

  static List<String> formatVoidSlipLines(VoidSlipPrintPayload payload) {
    final width = payload.paperWidth.charsPerLine;
    final lines = <String>[];

    if (payload.isReprint) {
      lines.addAll(_wrapCenter('*** CETAK ULANG ***', width));
    }
    lines.addAll(_wrapCenter('BATAL ITEM (VOID)', width));
    lines.addAll(_wrapCenter(payload.storeName, width));
    lines.add(_divider(width));
    lines.addAll(_keyValue('No. Struk', payload.receiptNumber, width));
    lines.addAll(_keyValue(
      'Waktu',
      formatStoreDateTime(payload.voidedAtUtc, payload.timezone),
      width,
    ));
    if (_hasText(payload.orderType)) {
      lines.addAll(_keyValue('Tipe', orderTypeLabel(payload.orderType), width));
    }
    if (_hasText(payload.tableNumber)) {
      lines.addAll(_keyValue('Meja', payload.tableNumber!, width));
    }
    if (_hasText(payload.customerName)) {
      lines.addAll(_keyValue('Tamu', payload.customerName!, width));
    }
    lines.addAll(_keyValue('Kasir', payload.cashierName, width));
    if (_hasText(payload.approvedByName)) {
      lines.addAll(_keyValue('Disetujui', payload.approvedByName!, width));
    }
    lines.add(_divider(width));
    lines.addAll(_wrapLeft(
      'VOID: ${formatQty(payload.item.qty)}x ${payload.item.productName.toUpperCase()}',
      width,
    ));
    for (final opt in payload.item.options) {
      lines.addAll(_wrapLeft('  + $opt', width));
    }
    lines.addAll(_wrapLeft('Alasan: ${payload.voidReason}', width));
    lines.add(_divider(width));
    lines.addAll(_wrapCenter(kBobKasirReceiptFooter, width));
    return lines;
  }

  static List<String> formatShiftReportLines(ShiftReportPrintPayload payload) {
    final width = payload.paperWidth.charsPerLine;
    final lines = <String>[];

    if (payload.isReprint) {
      lines.addAll(_wrapCenter('*** CETAK ULANG ***', width));
    }
    lines.addAll(_wrapCenter('LAPORAN TUTUP SHIFT', width));
    lines.addAll(_wrapCenter(payload.storeName, width));
    lines.add(_divider(width));
    lines.addAll(_keyValue('Kasir', payload.cashierName, width));
    if (_hasText(payload.deviceName)) {
      lines.addAll(_keyValue('Perangkat', payload.deviceName!, width));
    }
    lines.addAll(_keyValue(
      'Buka',
      formatStoreDateTime(payload.openedAtUtc, payload.timezone),
      width,
    ));
    if (payload.closedAtUtc != null) {
      lines.addAll(_keyValue(
        'Tutup',
        formatStoreDateTime(payload.closedAtUtc!, payload.timezone),
        width,
      ));
    }
    lines.add(_divider(width));
    lines.addAll(_keyValue('Modal Awal', formatRupiah(payload.openingCash), width));
    lines.addAll(_keyValue('Penjualan Tunai', formatRupiah(payload.cashSalesTotal), width));
    lines.addAll(_keyValue('Kas Masuk', formatRupiah(payload.cashInTotal), width));
    lines.addAll(_keyValue('Kas Keluar', '-${formatRupiah(payload.cashOutTotal)}', width));
    if (payload.cashRefundTotal > 0) {
      lines.addAll(_keyValue('Refund Tunai', '-${formatRupiah(payload.cashRefundTotal)}', width));
    }
    lines.addAll(_keyValue('Uang Seharusnya', formatRupiah(payload.expectedCash), width));
    if (payload.countedCash != null) {
      lines.addAll(_keyValue('Uang Dihitung', formatRupiah(payload.countedCash!), width));
    }
    if (payload.cashDifference != null) {
      lines.addAll(_keyValue('Selisih', formatRupiah(payload.cashDifference!), width));
    }
    lines.add(_divider(width));
    lines.addAll(_keyValue('Total Transaksi', '${payload.txCount}', width));
    lines.addAll(_keyValue('Total Penjualan', formatRupiah(payload.totalSales), width));
    for (final entry in payload.paymentBreakdown.entries) {
      lines.addAll(_keyValue(
        '  ${paymentMethodLabel(entry.key)}',
        formatRupiah(entry.value),
        width,
      ));
    }
    if (_hasText(payload.notes)) {
      lines.add(_divider(width));
      lines.addAll(_wrapLeft('Catatan: ${payload.notes!}', width));
    }
    lines.add(_divider(width));
    lines.addAll(_wrapCenter(kBobKasirReceiptFooter, width));
    return lines;
  }

  static List<String> formatDashboardSummaryLines(DashboardSummaryPrintPayload payload) {
    final width = payload.paperWidth.charsPerLine;
    final lines = <String>[];

    lines.addAll(_wrapCenter('RINGKASAN PENJUALAN', width));
    lines.addAll(_wrapCenter(payload.storeName, width));
    lines.addAll(_wrapCenter(payload.periodLabel, width));
    lines.addAll(_wrapCenter(payload.rangeLabel, width));
    lines.add(_divider(width));
    lines.addAll(_keyValue('Penjualan Bersih', formatRupiah(payload.netSales), width));
    lines.addAll(_keyValue('Penjualan Kotor', formatRupiah(payload.grossSales), width));
    if (payload.includeHpp) {
      if (payload.totalCost != null) {
        lines.addAll(_keyValue('Total HPP', formatRupiah(payload.totalCost!), width));
      }
      if (payload.grossProfit != null) {
        lines.addAll(_keyValue('Laba Kotor', formatRupiah(payload.grossProfit!), width));
      }
    }
    lines.addAll(_keyValue('Jumlah Transaksi', '${payload.txCount}', width));
    lines.addAll(_keyValue('Rata-rata Struk', formatRupiah(payload.avgBasket), width));
    lines.addAll(_keyValue('Total Diskon', formatRupiah(payload.discountTotal), width));
    if (payload.serviceTotal > 0) {
      lines.addAll(_keyValue('Total Service', formatRupiah(payload.serviceTotal), width));
    }
    if (payload.taxTotal > 0) {
      lines.addAll(_keyValue('Total Pajak', formatRupiah(payload.taxTotal), width));
    }

    if (payload.paymentBreakdown.isNotEmpty) {
      lines.add(_divider(width));
      lines.addAll(_wrapLeft('Metode Pembayaran:', width));
      for (final p in payload.paymentBreakdown) {
        lines.addAll(_keyValue(
          '${paymentMethodLabel(p.method)} (${p.count}x)',
          formatRupiah(p.amount),
          width,
        ));
      }
    }

    if (payload.topProducts.isNotEmpty) {
      lines.add(_divider(width));
      lines.addAll(_wrapLeft('Produk Terlaris:', width));
      for (final prod in payload.topProducts) {
        lines.addAll(_wrapLeft(prod.name, width));
        lines.addAll(_keyValue(
          '  ${formatQty(prod.qty)} terjual',
          formatRupiah(prod.revenue),
          width,
        ));
      }
    }

    lines.add(_divider(width));
    lines.addAll(_keyValue(
      'Dicetak',
      formatStoreDateTime(payload.generatedAtUtc, payload.timezone),
      width,
    ));
    lines.addAll(_wrapCenter(kBobKasirReceiptFooter, width));
    return lines;
  }

  static List<int> buildReceiptBytes(
    ReceiptPrintPayload payload, {
    PrintMode mode = PrintMode.escPosText,
    int chunkRows = 24,
  }) {
    final lines = formatReceiptLines(payload);
    final bytes = <int>[..._cmdInit];

    if (payload.logoBytes != null && payload.logoBytes!.isNotEmpty) {
      final decoded = img.decodeImage(payload.logoBytes!);
      if (decoded != null) {
        bytes.addAll(_cmdAlignCenter);
        for (final strip in EscPosChunkBuilder.encodeRasterChunks(
          decoded,
          paperWidthPx: payload.paperWidth.widthPx,
          chunkRows: chunkRows,
        )) {
          bytes.addAll(strip);
        }
        bytes.add(0x0A);
      }
    }

    if (mode == PrintMode.rasterImage) {
      final rasterCanvas = _renderLinesToImage(lines, payload.paperWidth);
      bytes.addAll(_cmdAlignCenter);
      for (final strip in EscPosChunkBuilder.encodeRasterChunks(
        rasterCanvas,
        paperWidthPx: payload.paperWidth.widthPx,
        chunkRows: chunkRows,
      )) {
        bytes.addAll(strip);
      }
      bytes.addAll(_cmdFeedAndCut);
      return bytes;
    }

    bytes.addAll(_encodeLinesAsEscPos(lines, boldHeaderLines: payload.isReprint ? 2 : 1));
    return bytes;
  }

  static List<int> buildKitchenBytes(KitchenPrintPayload payload) {
    final lines = formatKitchenLines(payload);
    return [
      ..._cmdInit,
      ..._encodeLinesAsEscPos(lines, boldHeaderLines: 2),
    ];
  }

  static List<int> buildVoidSlipBytes(VoidSlipPrintPayload payload) {
    final lines = formatVoidSlipLines(payload);
    return [
      ..._cmdInit,
      ..._encodeLinesAsEscPos(lines, boldHeaderLines: 2),
    ];
  }

  static List<int> buildShiftReportBytes(ShiftReportPrintPayload payload) {
    final lines = formatShiftReportLines(payload);
    return [
      ..._cmdInit,
      ..._encodeLinesAsEscPos(lines, boldHeaderLines: 2),
    ];
  }

  static List<int> buildDashboardSummaryBytes(DashboardSummaryPrintPayload payload) {
    final lines = formatDashboardSummaryLines(payload);
    return [
      ..._cmdInit,
      ..._encodeLinesAsEscPos(lines, boldHeaderLines: 2),
    ];
  }

  static List<int> buildTestPrintBytes({
    String storeName = 'BobKasir',
    PaperWidth paperWidth = PaperWidth.mm58,
    String timezone = 'Asia/Jakarta',
  }) {
    final width = paperWidth.charsPerLine;
    final lines = <String>[
      ..._wrapCenter('TES CETAK PRINTER', width),
      ..._wrapCenter(storeName, width),
      _divider(width),
      ..._keyValue('Lebar Kertas', paperWidth == PaperWidth.mm58 ? '58mm' : '80mm', width),
      ..._keyValue('Waktu', formatStoreDateTime(DateTime.now().toUtc(), timezone), width),
      _divider(width),
      ..._wrapCenter('Printer terhubung dengan baik.', width),
      ..._wrapCenter(kBobKasirReceiptFooter, width),
    ];
    return [
      ..._cmdInit,
      ..._encodeLinesAsEscPos(lines, boldHeaderLines: 2),
    ];
  }

  static img.Image _renderLinesToImage(List<String> lines, PaperWidth paperWidth) {
    const lineHeight = 20;
    const paddingY = 8;
    final height = math.max(24, lines.length * lineHeight + paddingY * 2);
    final canvas = img.Image(width: paperWidth.widthPx, height: height, numChannels: 3);
    img.fill(canvas, color: img.ColorRgb8(255, 255, 255));
    final ink = img.ColorRgb8(0, 0, 0);

    for (var i = 0; i < lines.length; i++) {
      img.drawString(
        canvas,
        _sanitizeAscii(lines[i]),
        font: img.arial14,
        x: 4,
        y: paddingY + i * lineHeight,
        color: ink,
      );
    }
    return canvas;
  }

  static List<int> _encodeLinesAsEscPos(
    List<String> lines, {
    int boldHeaderLines = 1,
  }) {
    final bytes = <int>[..._cmdAlignLeft];
    for (var i = 0; i < lines.length; i++) {
      final safeLine = _sanitizeAscii(lines[i]);
      if (i < boldHeaderLines) {
        bytes.addAll(_cmdBoldOn);
        bytes.addAll(ascii.encode(safeLine));
        bytes.addAll(_cmdBoldOff);
      } else {
        bytes.addAll(ascii.encode(safeLine));
      }
      bytes.add(0x0A);
    }
    bytes.addAll(_cmdFeedAndCut);
    return bytes;
  }

  static String _divider(int width) => '-' * width;

  static bool _hasText(String? value) => value != null && value.trim().isNotEmpty;

  static String _sanitizeAscii(String input) {
    final cleaned = input
        .replaceAll('\u2014', '-')
        .replaceAll('\u2013', '-')
        .replaceAll('\u2018', "'")
        .replaceAll('\u2019', "'")
        .replaceAll('\u201C', '"')
        .replaceAll('\u201D', '"')
        .replaceAll('\u2022', '*');
    final buffer = StringBuffer();
    for (final rune in cleaned.runes) {
      if (rune >= 32 && rune <= 126) {
        buffer.writeCharCode(rune);
      } else if (rune == 9) {
        buffer.write(' ');
      } else {
        buffer.write(' ');
      }
    }
    return buffer.toString();
  }

  static List<String> _wrapLeft(String rawText, int width) {
    final text = _sanitizeAscii(rawText).trimRight();
    if (text.isEmpty) return [''];
    final out = <String>[];
    for (final paragraph in text.split('\n')) {
      var remaining = paragraph;
      while (remaining.length > width) {
        var cut = remaining.lastIndexOf(' ', width);
        if (cut <= 0) {
          cut = width;
        }
        out.add(remaining.substring(0, cut).trimRight());
        remaining = remaining.substring(cut).trimLeft();
      }
      out.add(remaining);
    }
    return out;
  }

  static List<String> _wrapCenter(String rawText, int width) {
    return _wrapLeft(rawText, width).map((line) {
      if (line.length >= width) return line.substring(0, width);
      final padLeft = (width - line.length) ~/ 2;
      return '${' ' * padLeft}$line';
    }).toList();
  }

  static List<String> _keyValue(String rawKey, String rawValue, int width) {
    final key = _sanitizeAscii(rawKey);
    final value = _sanitizeAscii(rawValue).trim();
    if (key.length + 1 + value.length <= width) {
      final spaces = width - key.length - value.length;
      return ['$key${' ' * spaces}$value'];
    }
    // Wrap key onto earlier lines, then align value on the last line
    final wrappedKey = _wrapLeft(key, width);
    final lastKey = wrappedKey.removeLast();
    if (lastKey.length + 1 + value.length <= width) {
      final spaces = width - lastKey.length - value.length;
      wrappedKey.add('$lastKey${' ' * spaces}$value');
      return wrappedKey;
    }
    wrappedKey.add(lastKey);
    final valLines = _wrapLeft(value, width);
    for (final v in valLines) {
      final pad = math.max(0, width - v.length);
      wrappedKey.add('${' ' * pad}$v');
    }
    return wrappedKey;
  }
}

/// Abstract Bluetooth thermal printer & RJ11 cash drawer port.
abstract class PrinterService {
  Future<bool> isBluetoothPermissionGranted();
  Future<bool> isBluetoothEnabled();
  Future<List<PrinterDeviceInfo>> scanPairedDevices();
  Future<bool> connect(String macAddress);
  Future<bool> disconnect();
  Future<bool> isConnected();
  Future<bool> printBytes(
    List<int> bytes, {
    int chunkSize = 512,
    int chunkDelayMs = 20,
  });
  Future<bool> printRasterChunks(
    List<List<int>> chunks, {
    int chunkDelayMs = 25,
  });
  Future<bool> openCashDrawer({int pin = 2});
  Future<bool> printReceipt(
    ReceiptPrintPayload payload, {
    PrintMode mode = PrintMode.escPosText,
  });
  Future<bool> printKitchenTicket(KitchenPrintPayload payload);
  Future<bool> printVoidSlip(VoidSlipPrintPayload payload);
  Future<bool> printShiftReport(ShiftReportPrintPayload payload);
  Future<bool> printDashboardSummary(DashboardSummaryPrintPayload payload);
  Future<bool> printTestSlip({
    String storeName = 'BobKasir',
    PaperWidth paperWidth = PaperWidth.mm58,
    String timezone = 'Asia/Jakarta',
  });
}

/// Concrete implementation backed by `print_bluetooth_thermal`.
class ThermalPrinterService implements PrinterService {
  const ThermalPrinterService();

  Future<T> _guardBt<T>(Future<T> Function() action, T fallback) async {
    try {
      return await action();
    } on MissingPluginException {
      return fallback;
    } on PlatformException {
      return fallback;
    } on FlutterError {
      return fallback;
    }
  }

  @override
  Future<bool> isBluetoothPermissionGranted() =>
      _guardBt(() => PrintBluetoothThermal.isPermissionBluetoothGranted, false);

  @override
  Future<bool> isBluetoothEnabled() =>
      _guardBt(() => PrintBluetoothThermal.bluetoothEnabled, false);

  @override
  Future<List<PrinterDeviceInfo>> scanPairedDevices() => _guardBt(() async {
        final list = await PrintBluetoothThermal.pairedBluetooths;
        return list
            .map((d) => PrinterDeviceInfo(name: d.name, macAddress: d.macAdress))
            .toList();
      }, const []);

  @override
  Future<bool> connect(String macAddress) async {
    final trimmed = macAddress.trim();
    if (trimmed.isEmpty) return false;
    return _guardBt(
      () => PrintBluetoothThermal.connect(macPrinterAddress: trimmed),
      false,
    );
  }

  @override
  Future<bool> disconnect() =>
      _guardBt(() => PrintBluetoothThermal.disconnect, false);

  @override
  Future<bool> isConnected() =>
      _guardBt(() => PrintBluetoothThermal.connectionStatus, false);

  @override
  Future<bool> printBytes(
    List<int> bytes, {
    int chunkSize = 512,
    int chunkDelayMs = 20,
  }) async {
    if (bytes.isEmpty) return true;
    return _guardBt(() async {
      final size = chunkSize <= 0 ? bytes.length : chunkSize;
      for (var i = 0; i < bytes.length; i += size) {
        final end = math.min(i + size, bytes.length);
        final ok = await PrintBluetoothThermal.writeBytes(bytes.sublist(i, end));
        if (!ok) return false;
        if (end < bytes.length && chunkDelayMs > 0) {
          await Future<void>.delayed(Duration(milliseconds: chunkDelayMs));
        }
      }
      return true;
    }, false);
  }

  @override
  Future<bool> printRasterChunks(
    List<List<int>> chunks, {
    int chunkDelayMs = 25,
  }) async {
    if (chunks.isEmpty) return true;
    return _guardBt(() async {
      for (var i = 0; i < chunks.length; i++) {
        final ok = await PrintBluetoothThermal.writeBytes(chunks[i]);
        if (!ok) return false;
        if (i < chunks.length - 1 && chunkDelayMs > 0) {
          await Future<void>.delayed(Duration(milliseconds: chunkDelayMs));
        }
      }
      return true;
    }, false);
  }

  @override
  Future<bool> openCashDrawer({int pin = 2}) async {
    return printBytes(EscPosDrawerCommand.pulse(pin));
  }

  @override
  Future<bool> printReceipt(
    ReceiptPrintPayload payload, {
    PrintMode mode = PrintMode.escPosText,
  }) async {
    final bytes = EscPosReceiptFormatter.buildReceiptBytes(payload, mode: mode);
    return printBytes(bytes);
  }

  @override
  Future<bool> printKitchenTicket(KitchenPrintPayload payload) async {
    return printBytes(EscPosReceiptFormatter.buildKitchenBytes(payload));
  }

  @override
  Future<bool> printVoidSlip(VoidSlipPrintPayload payload) async {
    return printBytes(EscPosReceiptFormatter.buildVoidSlipBytes(payload));
  }

  @override
  Future<bool> printShiftReport(ShiftReportPrintPayload payload) async {
    return printBytes(EscPosReceiptFormatter.buildShiftReportBytes(payload));
  }

  @override
  Future<bool> printDashboardSummary(DashboardSummaryPrintPayload payload) async {
    return printBytes(EscPosReceiptFormatter.buildDashboardSummaryBytes(payload));
  }

  @override
  Future<bool> printTestSlip({
    String storeName = 'BobKasir',
    PaperWidth paperWidth = PaperWidth.mm58,
    String timezone = 'Asia/Jakarta',
  }) async {
    return printBytes(
      EscPosReceiptFormatter.buildTestPrintBytes(
        storeName: storeName,
        paperWidth: paperWidth,
        timezone: timezone,
      ),
    );
  }
}

final printerServiceProvider = Provider<PrinterService>((ref) {
  return const ThermalPrinterService();
});
