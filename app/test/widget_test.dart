import 'package:flutter_test/flutter_test.dart';

import 'package:bobkasir/main.dart';

void main() {
  testWidgets('BobKasirApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const BobKasirApp());
    expect(find.text('BobKasir v0.4'), findsOneWidget);
    expect(find.text('Dibuat dengan BobKasir'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
