import 'package:flutter_test/flutter_test.dart';

import 'package:mini_product_explorer/main.dart';

void main() {
  testWidgets('Placeholder screen renders app title', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MiniProductExplorerApp());

    expect(find.text('Mini Product Explorer'), findsOneWidget);
    expect(find.text('Mini Product Explorer — Setup Complete'), findsOneWidget);
  });
}
