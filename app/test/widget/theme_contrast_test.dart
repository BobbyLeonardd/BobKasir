import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bobkasir/core/theme/bobkasir_theme.dart';
import 'package:bobkasir/core/theme/receipt_motif.dart';

double _channelLuminance(double channel) {
  return channel <= 0.04045
      ? channel / 12.92
      : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
}

double _relativeLuminance(Color color) {
  // In Flutter 3.27+, color.r, color.g, color.b provide normalized 0..1 components.
  final r = _channelLuminance(color.r);
  final g = _channelLuminance(color.g);
  final b = _channelLuminance(color.b);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double _contrastRatio(Color a, Color b) {
  final l1 = _relativeLuminance(a);
  final l2 = _relativeLuminance(b);
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('WCAG AA Contrast Ratio Tests', () {
    test('Light theme tokens meet WCAG AA >= 4.5:1', () {
      final colors = BobKasirColors.light;

      final textBgRatio = _contrastRatio(colors.text, colors.bg);
      final textSurfaceRatio = _contrastRatio(colors.text, colors.surface);
      final mutedSurfaceRatio = _contrastRatio(colors.muted, colors.surface);
      final onAccentAccentRatio = _contrastRatio(colors.onAccent, colors.accent);
      final onDangerDangerRatio = _contrastRatio(colors.onDanger, colors.danger);
      final successSurfaceRatio = _contrastRatio(colors.success, colors.surface);

      expect(textBgRatio, greaterThanOrEqualTo(4.5),
          reason: 'text/bg contrast ($textBgRatio) must be >= 4.5:1');
      expect(textSurfaceRatio, greaterThanOrEqualTo(4.5),
          reason: 'text/surface contrast ($textSurfaceRatio) must be >= 4.5:1');
      expect(mutedSurfaceRatio, greaterThanOrEqualTo(4.5),
          reason: 'muted/surface contrast ($mutedSurfaceRatio) must be >= 4.5:1');
      expect(onAccentAccentRatio, greaterThanOrEqualTo(4.5),
          reason: 'onAccent/accent contrast ($onAccentAccentRatio) must be >= 4.5:1');
      expect(onDangerDangerRatio, greaterThanOrEqualTo(4.5),
          reason: 'onDanger/danger contrast ($onDangerDangerRatio) must be >= 4.5:1');
      expect(successSurfaceRatio, greaterThanOrEqualTo(4.5),
          reason: 'success/surface contrast ($successSurfaceRatio) must be >= 4.5:1');
    });

    test('Dark theme tokens meet WCAG AA >= 4.5:1', () {
      final colors = BobKasirColors.dark;

      final textBgRatio = _contrastRatio(colors.text, colors.bg);
      final textSurfaceRatio = _contrastRatio(colors.text, colors.surface);
      final mutedSurfaceRatio = _contrastRatio(colors.muted, colors.surface);
      final onAccentAccentRatio = _contrastRatio(colors.onAccent, colors.accent);
      final onDangerDangerRatio = _contrastRatio(colors.onDanger, colors.danger);
      final successSurfaceRatio = _contrastRatio(colors.success, colors.surface);

      expect(textBgRatio, greaterThanOrEqualTo(4.5),
          reason: 'text/bg dark contrast ($textBgRatio) must be >= 4.5:1');
      expect(textSurfaceRatio, greaterThanOrEqualTo(4.5),
          reason: 'text/surface dark contrast ($textSurfaceRatio) must be >= 4.5:1');
      expect(mutedSurfaceRatio, greaterThanOrEqualTo(4.5),
          reason: 'muted/surface dark contrast ($mutedSurfaceRatio) must be >= 4.5:1');
      expect(onAccentAccentRatio, greaterThanOrEqualTo(4.5),
          reason: 'onAccent/accent dark contrast ($onAccentAccentRatio) must be >= 4.5:1');
      expect(onDangerDangerRatio, greaterThanOrEqualTo(4.5),
          reason: 'onDanger/danger dark contrast ($onDangerDangerRatio) must be >= 4.5:1');
      expect(successSurfaceRatio, greaterThanOrEqualTo(4.5),
          reason: 'success/surface dark contrast ($successSurfaceRatio) must be >= 4.5:1');
    });
  });

  group('BobKasirTextStyles Tests', () {
    test('tabular helper applies tabularFigures font feature', () {
      final style = BobKasirTextStyles.tabular(const TextStyle(fontSize: 14));
      expect(style.fontFeatures, isNotNull);
      expect(
        style.fontFeatures!.any((f) => f.feature == 'tnum'),
        isTrue,
        reason: 'tabular helper must apply tnum font feature',
      );
    });
  });

  group('SerratedReceiptCard Widget Tests', () {
    testWidgets('renders child content and footer stamp in Light theme without overflow',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: BobKasirTheme.light(),
          home: const Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                child: SerratedReceiptCard(
                  child: Text('Pesanan #INV-001'),
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Pesanan #INV-001'), findsOneWidget);
      expect(find.text('Dibuat dengan BobKasir'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders child content and footer stamp in Dark theme without overflow',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: BobKasirTheme.dark(),
          home: const Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                child: SerratedReceiptCard(
                  child: Text('Pesanan #INV-002'),
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Pesanan #INV-002'), findsOneWidget);
      expect(find.text('Dibuat dengan BobKasir'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
