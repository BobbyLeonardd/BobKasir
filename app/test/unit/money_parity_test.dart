import 'package:flutter_test/flutter_test.dart';
import 'package:bobkasir/core/utils/money.dart';

void main() {
  group('parseRupiah', () {
    test('parses formatted Indonesian currency strings and rejects invalid values', () {
      expect(parseRupiah('Rp50.000'), 50000);
      expect(parseRupiah('Rp 150.000'), 150000);
      expect(parseRupiah('50.000'), 50000);
      expect(parseRupiah('50000'), 50000);
      expect(parseRupiah(0), 0);
      expect(parseRupiah(50000), 50000);

      expect(() => parseRupiah(''), throwsA(isA<FormatException>()));
      expect(() => parseRupiah('-100'), throwsA(isA<FormatException>()));
      expect(() => parseRupiah('abc'), throwsA(isA<FormatException>()));
      expect(() => parseRupiah(null), throwsA(isA<FormatException>()));
      expect(() => parseRupiah(-50), throwsA(isA<FormatException>()));
    });
  });

  group('formatRupiah', () {
    test('formats rupiah with and without prefix, handling zero and negatives', () {
      expect(formatRupiah(50000), 'Rp50.000');
      expect(formatRupiah(150000), 'Rp150.000');
      expect(formatRupiah(0), 'Rp0');
      expect(formatRupiah(-5000), '-Rp5.000');
      expect(formatRupiah(50000, withPrefix: false), '50.000');
      expect(formatRupiah(-5000, withPrefix: false), '-5.000');
      expect(formatRupiah(0, withPrefix: false), '0');
    });
  });

  group('roundDecimalQty', () {
    test('supports dot and comma decimals without float drift', () {
      expect(roundDecimalQty('1,5'), 1.5);
      expect(roundDecimalQty(0.1 + 0.2), 0.3);
      expect(roundDecimalQty(1.2345), 1.235);
      expect(() => roundDecimalQty('-1'), throwsA(isA<FormatException>()));
      expect(() => roundDecimalQty('abc'), throwsA(isA<FormatException>()));
      expect(() => roundDecimalQty(null), throwsA(isA<FormatException>()));
    });
  });

  group('roundJs parity', () {
    test('matches JS Math.round including midpoint -0.5 towards +infinity', () {
      expect(roundJs(2.5), 3);
      expect(roundJs(2.4), 2);
      expect(roundJs(0.5), 1);
      expect(roundJs(-0.5), 0);
      expect(roundJs(-1.5), -1);
      expect(roundJs(-2.5), -2);
    });
  });

  group('computeDiscount', () {
    test('computes percent and nominal discounts properly', () {
      expect(computeDiscount(100000, 'percent', 10), 10000);
      expect(computeDiscount(100000, 'nominal', 15000), 15000);
      expect(computeDiscount(10000, 'nominal', 20000), 10000);
      expect(computeDiscount(0, 'percent', 10), 0);
      expect(computeDiscount(10000, null, 10), 0);
      expect(computeDiscount(10000, 'percent', 0), 0);
      expect(() => computeDiscount(10000, 'invalid', 10), throwsA(isA<FormatException>()));
    });
  });

  group('calculateBillTotals', () {
    test('computes exclusive tax, service before tax, rounding, and HPP', () {
      final result = calculateBillTotals(
        const BillCalcInput(
          items: [
            BillItemInput(
              qty: 2,
              unitPrice: 20000,
              unitCostPrice: 12000,
              options: [
                BillItemOption(extraPrice: 5000, extraCostPrice: 2000),
              ],
              discountType: 'nominal',
              discountValue: 2000,
            ),
          ],
          discountType: 'percent',
          discountValue: 10,
          dpDeduction: 10000,
        ),
        const TaxServiceSettings(
          taxEnabled: true,
          taxRate: 11,
          taxInclusive: false,
          serviceEnabled: true,
          serviceRate: 5,
          roundingUnit: 500,
        ),
      );

      // (2 * (20000 + 5000)) - 2000 = 48000; 10% bill discount = 4800 -> afterDiscount = 43200
      // service 5% of 43200 = 2160; tax 11% of (43200 + 2160) = 4990 (4989.6)
      // preRound = 50350 -> rounded to 500 = 50500 (+150)
      expect(result.subtotal, 48000);
      expect(result.discountAmount, 4800);
      expect(result.serviceAmount, 2160);
      expect(result.taxAmount, 4990);
      expect(result.roundingAmount, 150);
      expect(result.totalAmount, 50500);
      expect(result.amountDue, 40500);
      expect(result.netSales, 43200);
      expect(result.totalCostAmount, 28000);
      expect(result.calculatedItems.length, 1);
      expect(result.calculatedItems.first.qty, 2.0);
      expect(result.calculatedItems.first.lineTotal, 48000);
      expect(result.calculatedItems.first.lineCostTotal, 28000);
    });

    test('extracts tax when taxInclusive is true and strips tax from netSales', () {
      final result = calculateBillTotals(
        const BillCalcInput(
          items: [
            BillItemInput(
              qty: 1,
              unitPrice: 111000,
              unitCostPrice: 50000,
              options: [],
            ),
          ],
          dpDeduction: 0,
        ),
        const TaxServiceSettings(
          taxEnabled: true,
          taxRate: 11,
          taxInclusive: true,
          serviceEnabled: false,
          serviceRate: 0,
          roundingUnit: 0,
        ),
      );

      expect(result.subtotal, 111000);
      expect(result.taxAmount, 11000);
      expect(result.totalAmount, 111000);
      expect(result.netSales, 100000);
      expect(result.totalCostAmount, 50000);
    });

    test('computes taxInclusive with service enabled interaction correctly', () {
      final result = calculateBillTotals(
        const BillCalcInput(
          items: [
            BillItemInput(
              qty: 1,
              unitPrice: 111000,
              unitCostPrice: 40000,
            ),
          ],
        ),
        const TaxServiceSettings(
          taxEnabled: true,
          taxRate: 11,
          taxInclusive: true,
          serviceEnabled: true,
          serviceRate: 5,
          roundingUnit: 0,
        ),
      );

      // baseExclTax = roundJs(111000 / 1.11) = 100000
      // serviceAmount = roundJs(100000 * 5 / 100) = 5000
      // taxAmount = roundJs((100000 + 5000) * 11 / 100) = 11550
      // preRoundTotal = 100000 + 5000 + 11550 = 116550
      // netSales = 100000
      expect(result.subtotal, 111000);
      expect(result.netSales, 100000);
      expect(result.serviceAmount, 5000);
      expect(result.taxAmount, 11550);
      expect(result.totalAmount, 116550);
      expect(result.roundingAmount, 0);
    });

    test('handles negative rounding delta when preRound is rounded down', () {
      final result = calculateBillTotals(
        const BillCalcInput(
          items: [
            BillItemInput(
              qty: 1,
              unitPrice: 10249,
            ),
          ],
        ),
        const TaxServiceSettings(
          roundingUnit: 500,
        ),
      );

      // preRound = 10249, 10249 / 500 = 20.498 -> rounded to 20 * 500 = 10000
      // roundingAmount = 10000 - 10249 = -249
      expect(result.subtotal, 10249);
      expect(result.totalAmount, 10000);
      expect(result.roundingAmount, -249);
      expect(result.amountDue, 10000);
    });
  });
}
