import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:merry_go_round_carousel/merry_go_round_carousel.dart';
import 'package:merry_go_round_carousel_example/server_demo.dart';

void main() {
  testWidgets('a refresh and the price filter keep the selection',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ServerDemoPage()));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Goa, India'), findsOneWidget);
    final ring = find.byType(MerryGoRoundCarousel);
    final controller = tester.widget<MerryGoRoundCarousel>(ring).controller!;
    controller.animateToIndex(2);
    await tester.pumpAndSettle();
    expect(find.text('Jaipur, India'), findsOneWidget);

    // The mock server sends the list back in another order.
    await tester.tap(find.byTooltip('Refresh'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Jaipur, India'), findsOneWidget);

    // Jaipur stays under the limit; the details follow the front card when a
    // card that doesn't is filtered out.
    await tester.ensureVisible(find.text('Under ₹20,000'));
    await tester.tap(find.text('Under ₹20,000'));
    await tester.pumpAndSettle();
    expect(find.text('Jaipur, India'), findsOneWidget);
    expect(find.text('Ladakh'), findsNothing);

    await tester.tap(find.text('Under ₹20,000'));
    await tester.pumpAndSettle();
    expect(find.text('Jaipur, India'), findsOneWidget);
    expect(find.text('Ladakh'), findsOneWidget);
  });
}
