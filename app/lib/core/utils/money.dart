import 'dart:math' as math;

/// Rounds a number half toward +infinity, matching JavaScript Math.round parity.
int roundJs(num x) => (x.toDouble() + 0.5).floor();

/// Parses formatted Indonesian currency strings or integers into integer rupiah.
/// Throws [FormatException] on empty, negative, or invalid values.
int parseRupiah(Object? input) {
  if (input == null) {
    throw const FormatException('Nominal rupiah wajib diisi.');
  }

  if (input is int) {
    if (input < 0) {
      throw const FormatException('Nominal rupiah harus bilangan bulat non-negatif.');
    }
    return input;
  }

  if (input is double) {
    if (!input.isFinite || input < 0 || input != input.truncateToDouble()) {
      throw const FormatException('Nominal rupiah harus bilangan bulat non-negatif.');
    }
    return input.toInt();
  }

  if (input is! String) {
    throw const FormatException('Format nominal rupiah tidak valid.');
  }

  final trimmed = input.trim();
  if (trimmed.isEmpty) {
    throw const FormatException('Nominal rupiah wajib diisi.');
  }

  final withoutPrefix = trimmed
      .replaceFirst(RegExp(r'^rp\.?\s*', caseSensitive: false), '')
      .replaceAll('.', '');

  if (!RegExp(r'^\d+$').hasMatch(withoutPrefix)) {
    throw FormatException('Nominal rupiah tidak valid: $input');
  }

  final parsed = int.tryParse(withoutPrefix);
  if (parsed == null || parsed < 0) {
    throw const FormatException('Nominal rupiah melebihi batas aman.');
  }

  return parsed;
}

/// Formats integer rupiah with Indonesian dot separators, with optional 'Rp' prefix.
/// Example: `formatRupiah(50000)` -> `'Rp50.000'`, `formatRupiah(-5000)` -> `'-Rp5.000'`.
String formatRupiah(int amount, {bool withPrefix = true}) {
  final isNegative = amount < 0;
  final absVal = amount.abs().toString();
  final buffer = StringBuffer();
  final len = absVal.length;

  for (var i = 0; i < len; i++) {
    if (i > 0 && (len - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(absVal[i]);
  }

  final formattedNumber = buffer.toString();
  if (isNegative) {
    return withPrefix ? '-Rp$formattedNumber' : '-$formattedNumber';
  }
  return withPrefix ? 'Rp$formattedNumber' : formattedNumber;
}

/// Rounds decimal quantity up to 3 decimal places without float drift.
/// Accepts string with comma or dot (e.g. `'1,5'`, `'1.5'`) or numeric values.
double roundDecimalQty(Object? input) {
  if (input == null) {
    throw const FormatException('Jumlah barang tidak valid.');
  }

  double numVal;
  if (input is num) {
    numVal = input.toDouble();
  } else if (input is String) {
    final normalized = input.trim().replaceAll(',', '.');
    final parsed = double.tryParse(normalized);
    if (parsed == null) {
      throw const FormatException('Jumlah barang tidak valid.');
    }
    numVal = parsed;
  } else {
    throw const FormatException('Jumlah barang tidak valid.');
  }

  if (!numVal.isFinite || numVal < 0) {
    throw const FormatException('Jumlah barang tidak valid.');
  }

  return roundJs(numVal * 1000) / 1000.0;
}

/// Computes discount amount based on 'percent' or 'nominal' discount type.
int computeDiscount(int baseAmount, String? discountType, num? discountValue) {
  if (discountType == null || discountValue == null || baseAmount <= 0) {
    return 0;
  }

  final val = discountValue.toDouble();
  if (!val.isFinite || val <= 0) {
    return 0;
  }

  if (discountType == 'percent') {
    final clampedPct = math.min(100.0, math.max(0.0, val));
    return math.min(baseAmount, roundJs((baseAmount * clampedPct) / 100.0));
  }

  if (discountType == 'nominal') {
    return math.min(baseAmount, roundJs(val));
  }

  throw const FormatException('Tipe diskon harus nominal atau percent.');
}

/// Rounds an amount to the nearest unit (e.g. 100, 500, 1000).
int roundToNearest(int amount, int unit) {
  if (unit <= 0) return amount;
  return roundJs(amount / unit) * unit;
}

/// Input representation for an option modifier on a line item.
class BillItemOption {
  final String? id;
  final String? name;
  final int extraPrice;
  final int extraCostPrice;

  const BillItemOption({
    this.id,
    this.name,
    this.extraPrice = 0,
    this.extraCostPrice = 0,
  });
}

/// Input representation for a line item when calculating bill totals.
class BillItemInput {
  final String? id;
  final String? name;
  final Object qty;
  final int unitPrice;
  final int unitCostPrice;
  final List<BillItemOption> options;
  final String? discountType;
  final num? discountValue;

  const BillItemInput({
    this.id,
    this.name,
    required this.qty,
    required this.unitPrice,
    this.unitCostPrice = 0,
    this.options = const [],
    this.discountType,
    this.discountValue,
  });
}

/// Result representation for an individual line item after calculation.
class CalculatedBillItem {
  final BillItemInput originalItem;
  final double qty;
  final int unitPrice;
  final int unitCostPrice;
  final int discountAmount;
  final int lineTotal;
  final int lineCostTotal;

  const CalculatedBillItem({
    required this.originalItem,
    required this.qty,
    required this.unitPrice,
    required this.unitCostPrice,
    required this.discountAmount,
    required this.lineTotal,
    required this.lineCostTotal,
  });
}

/// Input parameters for bill totals calculation.
class BillCalcInput {
  final List<BillItemInput> items;
  final String? discountType;
  final num? discountValue;
  final int dpDeduction;

  const BillCalcInput({
    required this.items,
    this.discountType,
    this.discountValue,
    this.dpDeduction = 0,
  });
}

/// Store settings for tax, service charge, and rounding rules.
class TaxServiceSettings {
  final bool taxEnabled;
  final double taxRate;
  final bool taxInclusive;
  final bool serviceEnabled;
  final double serviceRate;
  final int roundingUnit;

  const TaxServiceSettings({
    this.taxEnabled = false,
    this.taxRate = 0.0,
    this.taxInclusive = false,
    this.serviceEnabled = false,
    this.serviceRate = 0.0,
    this.roundingUnit = 0,
  });
}

/// Complete calculated totals for a bill, matching backend calculateBillTotals.
class BillTotals {
  final int subtotal;
  final int itemDiscountTotal;
  final int discountAmount;
  final int serviceAmount;
  final int taxAmount;
  final bool taxInclusive;
  final int roundingAmount;
  final int totalAmount;
  final int dpDeduction;
  final int amountDue;
  final int netSales;
  final int totalCostAmount;
  final List<CalculatedBillItem> calculatedItems;

  const BillTotals({
    required this.subtotal,
    required this.itemDiscountTotal,
    required this.discountAmount,
    required this.serviceAmount,
    required this.taxAmount,
    required this.taxInclusive,
    required this.roundingAmount,
    required this.totalAmount,
    this.dpDeduction = 0,
    required this.amountDue,
    required this.netSales,
    required this.totalCostAmount,
    required this.calculatedItems,
  });
}

/// Calculates subtotal, discounts, service charge, tax, rounding, and amounts due.
BillTotals calculateBillTotals(
  BillCalcInput input, [
  TaxServiceSettings settings = const TaxServiceSettings(),
]) {
  final items = input.items;
  var subtotal = 0;
  var itemDiscountTotal = 0;
  var totalCostAmount = 0;

  final calculatedItems = <CalculatedBillItem>[];

  for (final item in items) {
    final qty = roundDecimalQty(item.qty);
    final unitPrice = roundJs(item.unitPrice);
    final unitCostPrice = roundJs(item.unitCostPrice);
    final options = item.options;

    var optionsExtraPrice = 0;
    var optionsExtraCost = 0;
    for (final opt in options) {
      optionsExtraPrice += roundJs(opt.extraPrice);
      optionsExtraCost += roundJs(opt.extraCostPrice);
    }

    final grossLine = roundJs(qty * (unitPrice + optionsExtraPrice));
    final lineDiscount = computeDiscount(grossLine, item.discountType, item.discountValue);
    final lineTotal = math.max(0, grossLine - lineDiscount);
    final lineCostTotal = roundJs(qty * (unitCostPrice + optionsExtraCost));

    subtotal += lineTotal;
    itemDiscountTotal += lineDiscount;
    totalCostAmount += lineCostTotal;

    calculatedItems.add(
      CalculatedBillItem(
        originalItem: item,
        qty: qty,
        unitPrice: unitPrice,
        unitCostPrice: unitCostPrice,
        discountAmount: lineDiscount,
        lineTotal: lineTotal,
        lineCostTotal: lineCostTotal,
      ),
    );
  }

  final discountAmount = computeDiscount(subtotal, input.discountType, input.discountValue);
  final afterDiscount = math.max(0, subtotal - discountAmount);

  final taxEnabled = settings.taxEnabled;
  final taxRate = settings.taxRate;
  final taxInclusive = settings.taxInclusive;
  final serviceEnabled = settings.serviceEnabled;
  final serviceRate = settings.serviceRate;
  final roundingUnit = settings.roundingUnit;

  var serviceAmount = 0;
  var taxAmount = 0;
  var preRoundTotal = afterDiscount;
  var netSales = afterDiscount;

  if (taxEnabled && taxInclusive) {
    if (serviceEnabled && serviceRate > 0) {
      final baseExclTax = roundJs(afterDiscount / (1.0 + taxRate / 100.0));
      serviceAmount = roundJs((baseExclTax * serviceRate) / 100.0);
      taxAmount = roundJs(((baseExclTax + serviceAmount) * taxRate) / 100.0);
      preRoundTotal = baseExclTax + serviceAmount + taxAmount;
      netSales = baseExclTax;
    } else {
      final baseExclTax = roundJs(afterDiscount / (1.0 + taxRate / 100.0));
      taxAmount = afterDiscount - baseExclTax;
      preRoundTotal = afterDiscount;
      netSales = baseExclTax;
    }
  } else {
    serviceAmount = serviceEnabled ? roundJs((afterDiscount * serviceRate) / 100.0) : 0;
    final taxBase = afterDiscount + serviceAmount;
    taxAmount = taxEnabled ? roundJs((taxBase * taxRate) / 100.0) : 0;
    preRoundTotal = taxBase + taxAmount;
    netSales = afterDiscount;
  }

  final totalAmount = roundToNearest(preRoundTotal, roundingUnit);
  final roundingAmount = totalAmount - preRoundTotal;
  final dpDeduction = math.max(0, input.dpDeduction);
  final amountDue = math.max(0, totalAmount - dpDeduction);

  return BillTotals(
    subtotal: subtotal,
    itemDiscountTotal: itemDiscountTotal,
    discountAmount: discountAmount,
    serviceAmount: serviceAmount,
    taxAmount: taxAmount,
    taxInclusive: taxInclusive,
    roundingAmount: roundingAmount,
    totalAmount: totalAmount,
    dpDeduction: dpDeduction,
    amountDue: amountDue,
    netSales: netSales,
    totalCostAmount: totalCostAmount,
    calculatedItems: calculatedItems,
  );
}
