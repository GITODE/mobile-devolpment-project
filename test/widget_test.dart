import 'package:flutter_test/flutter_test.dart';
import 'package:trade/main.dart';

void main() {
  testWidgets('opens the matching and proposal placeholder screens', (tester) async {
    await tester.pumpWidget(const TradeApp());
    expect(find.text('Listing and wish list features are pending.'), findsOneWidget);

    await tester.tap(find.text('Matches'));
    await tester.pumpAndSettle();
    expect(find.text('Trade matching is pending.'), findsOneWidget);

    await tester.tap(find.text('Proposals'));
    await tester.pumpAndSettle();
    expect(find.text('Trade proposals are pending.'), findsOneWidget);
  });
}
