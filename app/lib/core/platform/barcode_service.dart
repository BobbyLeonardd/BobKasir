import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Buffers rapid keystrokes from USB/Bluetooth HID barcode scanners (<= 80ms
/// inter-key gap terminated by Enter) while ignoring slower human typing.
class HidScannerBuffer {
  final Duration maxInterKeyGap;
  final int minLength;

  final StringBuffer _buffer = StringBuffer();
  DateTime? _lastKeyAt;

  HidScannerBuffer({
    this.maxInterKeyGap = const Duration(milliseconds: 80),
    this.minLength = 3,
  });

  /// Feeds a single character or Enter key (`'Enter'`, `'\n'`, `'\r'`) with timestamp.
  /// Returns the completed barcode string when a fast sequence ends with Enter,
  /// or `null` otherwise.
  String? feedKey(String charOrEnter, DateTime at) {
    if (_isEnterKey(charOrEnter)) {
      final isFastTail =
          _lastKeyAt != null && !_isGapExceeded(_lastKeyAt!, at);
      final code = _buffer.toString().trim();
      reset();
      if (!isFastTail || code.length < minLength) {
        return null;
      }
      return code;
    }

    if (charOrEnter.length != 1) {
      return null;
    }

    if (_lastKeyAt != null && _isGapExceeded(_lastKeyAt!, at)) {
      _buffer.clear();
    }

    _buffer.write(charOrEnter);
    _lastKeyAt = at;
    return null;
  }

  void reset() {
    _buffer.clear();
    _lastKeyAt = null;
  }

  bool _isGapExceeded(DateTime previous, DateTime current) {
    final diff = current.difference(previous);
    return diff.isNegative || diff > maxInterKeyGap;
  }

  static bool _isEnterKey(String key) {
    return key == 'Enter' || key == '\n' || key == '\r' || key == '\r\n';
  }
}

/// Abstract port for camera barcode scanning and HID keyboard scanner input.
abstract class BarcodeService {
  Stream<String> get hidBarcodes;
  String? handleKeyEvent(KeyEvent event, {DateTime? at});
  MobileScannerController createCameraController({
    DetectionSpeed detectionSpeed = DetectionSpeed.noDuplicates,
  });
  String? extractFirstValue(BarcodeCapture capture);
  void dispose();
}

/// Concrete barcode adapter wrapping [MobileScannerController] + [HidScannerBuffer].
class MobileBarcodeService implements BarcodeService {
  final HidScannerBuffer _hidBuffer;
  final StreamController<String> _hidController =
      StreamController<String>.broadcast();

  MobileBarcodeService({HidScannerBuffer? hidBuffer})
      : _hidBuffer = hidBuffer ?? HidScannerBuffer();

  @override
  Stream<String> get hidBarcodes => _hidController.stream;

  @override
  String? handleKeyEvent(KeyEvent event, {DateTime? at}) {
    if (event is! KeyDownEvent) return null;
    final timestamp = at ?? DateTime.now();

    String? keyInput;
    if (event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter) {
      keyInput = 'Enter';
    } else if (event.character != null && event.character!.length == 1) {
      final codeUnit = event.character!.codeUnitAt(0);
      if (codeUnit >= 32 && codeUnit != 127) {
        keyInput = event.character;
      }
    }

    if (keyInput == null) return null;
    final scanned = _hidBuffer.feedKey(keyInput, timestamp);
    if (scanned != null && !_hidController.isClosed) {
      _hidController.add(scanned);
    }
    return scanned;
  }

  @override
  MobileScannerController createCameraController({
    DetectionSpeed detectionSpeed = DetectionSpeed.noDuplicates,
  }) {
    return MobileScannerController(detectionSpeed: detectionSpeed);
  }

  @override
  String? extractFirstValue(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue?.trim();
      if (raw != null && raw.isNotEmpty) {
        return raw;
      }
    }
    return null;
  }

  @override
  void dispose() {
    _hidController.close();
  }
}

final barcodeServiceProvider = Provider<BarcodeService>((ref) {
  final service = MobileBarcodeService();
  ref.onDispose(service.dispose);
  return service;
});
