import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bobkasir/main.dart';

void main() {
  testWidgets('BobKasirApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const BobKasirApp());
    // Cold boot holds /splash while Drift session stream hydrates.
    expect(find.byKey(const Key('page_splash')), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('BobKasir v0.4'), findsOneWidget);
    expect(find.text('Dibuat dengan BobKasir'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
