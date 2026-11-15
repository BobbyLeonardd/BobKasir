import 'dart:convert';

import 'package:bobkasir/core/platform/printer_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  group('EscPosChunkBuilder', () {
    test('chunks 384x100 monochrome image into 5 GS v 0 strips of 24,24,24,24,4 rows', () {
      final image = img.Image(width: 384, height: 100, numChannels: 1);
      // Fill white background (255), then draw a solid black band on rows 0..9
      img.fill(image, color: img.ColorUint8.rgb(255, 255, 255));
      for (var y = 0; y < 10; y++) {
        for (var x = 0; x < 384; x++) {
          image.setPixelR(x, y, 0);
        }
      }

      final chunks = EscPosChunkBuilder.encodeRasterChunks(
        image,
        paperWidthPx: 384,
        chunkRows: 24,
      );

      expect(chunks.length, 5);
      final expectedRows = [24, 24, 24, 24, 4];
      const expectedWidthBytes = 48; // 384 / 8

      for (var i = 0; i < chunks.length; i++) {
        final chunk = chunks[i];
        final rows = expectedRows[i];
        // Header: GS v 0 m xL xH yL yH
        expect(chunk.sublist(0, 4), [0x1D, 0x76, 0x30, 0x00]);
        expect(chunk[4], expectedWidthBytes & 0xFF); // xL = 48
        expect(chunk[5], (expectedWidthBytes >> 8) & 0xFF); // xH = 0
        expect(chunk[6], rows & 0xFF); // yL
        expect(chunk[7], (rows >> 8) & 0xFF); // yH
        expect(chunk.length, 8 + expectedWidthBytes * rows);
      }

      // First row is all black -> all 0xFF; row 10 is white -> all 0x00
      final firstChunk = chunks.first;
      expect(firstChunk.sublist(8, 8 + expectedWidthBytes), everyElement(0xFF));
      final row10Start = 8 + (10 * expectedWidthBytes);
      expect(
        firstChunk.sublist(row10Start, row10Start + expectedWidthBytes),
        everyElement(0x00),
      );
    });

    test('packs MSB-first pixels accurately and scales wider images to paperWidthPx', () {
      // 768x48 RGB image should scale down to 384px wide (48 bytes/row)
      final wide = img.Image(width: 768, height: 48, numChannels: 4);
      img.fill(wide, color: img.ColorRgba8(255, 255, 255, 255));
      for (var y = 0; y < 48; y++) {
        for (var x = 0; x < 16; x++) {
          wide.setPixelRgba(x, y, 0, 0, 0, 255);
        }
      }

      final chunks = EscPosChunkBuilder.encodeRasterChunks(
        wide,
        paperWidthPx: 384,
        chunkRows: 24,
      );

      expect(chunks, isNotEmpty);
      for (final chunk in chunks) {
        expect(chunk.sublist(0, 4), [0x1D, 0x76, 0x30, 0x00]);
        expect(chunk[4], 48);
        expect(chunk[5], 0);
      }
      // First byte of first row (leftmost 8 pixels) should be 0xFF
      expect(chunks.first[8], 0xFF);
    });
  });

  group('EscPosDrawerCommand', () {
    test('emits exact ESC p sequences for Pin 2 and Pin 5', () {
      expect(EscPosDrawerCommand.pulse(2), [0x1B, 0x70, 0x00, 25, 250]);
      expect(EscPosDrawerCommand.pulse(5), [0x1B, 0x70, 0x01, 25, 250]);
    });
  });

  group('EscPosReceiptFormatter', () {
    final sampleReceipt = ReceiptPrintPayload(
      storeName: 'Kedai Terakota',
      address: 'Jl. Melati No. 12, Jakarta',
      phone: '081234567890',
      footerText: 'Terima kasih sudah berbelanja',
      receiptNumber: 'POS-151126-A-0001',
      createdAtUtc: DateTime.parse('2026-11-15T06:30:00Z'), // 13:30 WIB / 14:30 WITA / 15:30 WIT
      timezone: 'Asia/Jakarta',
      cashierName: 'Budi',
      orderType: 'dine_in',
      tableNumber: '05',
      customerName: 'Andi',
      items: const [
        ReceiptItemLine(
          productName: 'Kopi Susu Gula Aren Spesial Ukuran Jumbo Pakai Topping Boba dan Keju',
          qty: 2,
          unit: 'cup',
          unitPrice: 25000,
          lineTotal: 50000,
          options: ['Less Sugar', 'Extra Oat Milk'],
          notes: 'Es dipisah',
        ),
      ],
      subtotal: 50000,
      discountAmount: 5000,
      taxAmount: 4950,
      totalAmount: 49950,
      paidAmount: 50000,
      payments: const [
        ReceiptPaymentLine(
          method: 'cash',
          amount: 49950,
          receivedAmount: 50000,
          changeAmount: 50,
        ),
      ],
      isReprint: false,
      paperWidth: PaperWidth.mm58,
    );

    test('printType wire constants match backend OrderPrintLog enum', () {
      expect(kPrintTypeReceipt, 'receipt');
      expect(kPrintTypeKitchen, 'kitchen');
      expect(kPrintTypeVoidSlip, 'void_slip');
    });

    test('normal receipt includes Rupiah, footer, no CETAK ULANG, and fits 32-char 58mm lines', () {
      final lines = EscPosReceiptFormatter.formatReceiptLines(sampleReceipt);
      final joined = lines.join('\n');

      expect(joined, contains('Rp25.000'));
      expect(joined, contains('Rp50.000'));
      expect(joined, contains('Rp49.950'));
      expect(joined, contains('Dibuat dengan BobKasir'));
      expect(joined, isNot(contains('CETAK ULANG')));
      expect(joined, contains('WIB'));
      expect(joined, isNot(contains('\u2014')));

      for (final line in lines) {
        expect(line.length, lessThanOrEqualTo(32), reason: 'Line overflowed 32 chars: "$line"');
      }

      final bytes = EscPosReceiptFormatter.buildReceiptBytes(sampleReceipt);
      final asciiText = latin1.decode(bytes, allowInvalid: true);
      expect(asciiText, contains('Dibuat dengan BobKasir'));
      expect(asciiText, isNot(contains('CETAK ULANG')));
    });

    test('reprint receipt contains CETAK ULANG and Dibuat dengan BobKasir', () {
      final reprint = sampleReceipt.copyWith(isReprint: true, copyNumber: 2);
      final bytes = EscPosReceiptFormatter.buildReceiptBytes(reprint);
      final text = latin1.decode(bytes, allowInvalid: true);

      expect(text, contains('CETAK ULANG'));
      expect(text, contains('Dibuat dengan BobKasir'));
    });

    test('supports 80mm width (48 chars) and WITA/WIT Indonesian timezones', () {
      final witaReceipt = sampleReceipt.copyWith(
        timezone: 'Asia/Makassar',
        paperWidth: PaperWidth.mm80,
      );
      final witaLines = EscPosReceiptFormatter.formatReceiptLines(witaReceipt);
      expect(witaLines.join('\n'), contains('14:30 WITA'));
      for (final line in witaLines) {
        expect(line.length, lessThanOrEqualTo(48));
      }

      final witReceipt = sampleReceipt.copyWith(
        timezone: 'Asia/Jayapura',
        paperWidth: PaperWidth.mm80,
      );
      expect(EscPosReceiptFormatter.formatReceiptLines(witReceipt).join('\n'), contains('15:30 WIT'));
    });

    test('kitchen ticket omits prices, uppercases items, and honors isReprint', () {
      final kitchen = KitchenPrintPayload(
        storeName: 'Kedai Terakota',
        receiptNumber: 'POS-151126-A-0001',
        createdAtUtc: DateTime.parse('2026-11-15T06:30:00Z'),
        timezone: 'Asia/Jakarta',
        cashierName: 'Budi',
        orderType: 'dine_in',
        tableNumber: '05',
        customerName: 'Andi',
        items: sampleReceipt.items,
        isReprint: false,
      );

      final text = latin1.decode(
        EscPosReceiptFormatter.buildKitchenBytes(kitchen),
        allowInvalid: true,
      );
      expect(text, contains('KOPI SUSU GULA AREN'));
      expect(text, isNot(contains('Rp')));
      expect(text, contains('Dibuat dengan BobKasir'));
      expect(text, isNot(contains('CETAK ULANG')));

      final kitchenReprint = kitchen.copyWith(isReprint: true);
      final reprintText = latin1.decode(
        EscPosReceiptFormatter.buildKitchenBytes(kitchenReprint),
        allowInvalid: true,
      );
      expect(reprintText, contains('CETAK ULANG'));
    });

    test('void slip includes VOID banner, reason, footer, and CETAK ULANG only on reprint', () {
      final voidSlip = VoidSlipPrintPayload(
        storeName: 'Kedai Terakota',
        receiptNumber: 'POS-151126-A-0001',
        voidedAtUtc: DateTime.parse('2026-11-15T06:35:00Z'),
        timezone: 'Asia/Jakarta',
        cashierName: 'Budi',
        approvedByName: 'Sari (Manager)',
        tableNumber: '05',
        orderType: 'dine_in',
        item: sampleReceipt.items.first,
        voidReason: 'Salah input pesanan',
        isReprint: false,
      );

      final firstText = latin1.decode(
        EscPosReceiptFormatter.buildVoidSlipBytes(voidSlip),
        allowInvalid: true,
      );
      expect(firstText, contains('VOID'));
      expect(firstText, contains('Salah input pesanan'));
      expect(firstText, contains('Dibuat dengan BobKasir'));
      expect(firstText, isNot(contains('CETAK ULANG')));

      final reprintText = latin1.decode(
        EscPosReceiptFormatter.buildVoidSlipBytes(voidSlip.copyWith(isReprint: true)),
        allowInvalid: true,
      );
      expect(reprintText, contains('CETAK ULANG'));
    });
  });
}
