import 'package:flutter_test/flutter_test.dart';

import 'package:dual_display/app.dart';

void main() {
  testWidgets('app loads displays page', (WidgetTester tester) async {
    await tester.pumpWidget(const VirtualDisplayApp());
    await tester.pumpAndSettle();

    expect(find.text('Virtual Display Manager'), findsOneWidget);
    expect(find.text('YOUR DISPLAYS'), findsOneWidget);
  });
}
