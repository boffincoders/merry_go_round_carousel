import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:merry_go_round_carousel/merry_go_round_carousel.dart';
import 'package:merry_go_round_carousel_example/main.dart';

Future<void> _run(WidgetTester tester, int ms) async {
  for (var t = 0; t < ms; t += 16) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

Finder _frontCard() {
  Element? best;
  var bestWidth = 0.0;
  for (final e in find.byType(MerryGoRoundCard).evaluate()) {
    final box = e.renderObject as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) continue;
    final rect = MatrixUtils.transformRect(
        box.getTransformTo(null), Offset.zero & box.size);
    if (rect.width > bestWidth) {
      bestWidth = rect.width;
      best = e;
    }
  }
  final target = best!;
  return find.byElementPredicate((e) => identical(e, target));
}

void main() {
  // Regression: closing a card while the ring turned broke the semantics
  // tree ('!semantics.parentDataDirty') when cards blended into a
  // frontStyle with other corners.
  testWidgets('cards demo: open and close keeps semantics valid',
      (tester) async {
    // 600 × 844: wide enough for the button row in the test font.
    tester.view.physicalSize = const Size(1800, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const DemoApp());
    await _run(tester, 500);
    await tester.tap(find.byTooltip('Card carousel'));
    await _run(tester, 1000);
    await tester.tap(_frontCard());
    await _run(tester, 1200);
    expect(find.text('Book this trip'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await _run(tester, 1500);
    expect(tester.takeException(), isNull);
    expect(find.text('Book this trip'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    semantics.dispose();
  });
}
