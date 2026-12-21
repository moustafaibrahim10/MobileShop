import 'package:flutter_test/flutter_test.dart';
import 'package:flow/app/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MobileShopManagerApp());
    expect(find.byType(MobileShopManagerApp), findsOneWidget);
  });
}
