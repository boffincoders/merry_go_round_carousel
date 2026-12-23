// End-to-end check of the example app on a real device or simulator.
//
//   cd example
//   flutter test integration_test/app_test.dart -d <device> --no-uninstall
//
// Use --no-uninstall on physical iPhones: reinstalling makes iOS ask for
// permissions again. The image page loads photos from picsum.photos, so the
// device needs a network connection.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:merry_go_round_carousel/merry_go_round_carousel.dart';
import 'package:merry_go_round_carousel_example/main.dart';

/// Pumps frames for [duration] (the pages auto-rotate, so they never settle).
/// Uses a real stopwatch: on a device the test clock does not advance.
Future<void> _run(WidgetTester tester, Duration duration) async {
  final watch = Stopwatch()..start();
  while (watch.elapsed < duration) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Pumps until [finder] finds something, or fails after [timeout].
Future<void> _waitFor(WidgetTester tester, Finder finder,
    {Duration timeout = const Duration(seconds: 15)}) async {
  final watch = Stopwatch()..start();
  while (finder.evaluate().isEmpty) {
    if (watch.elapsed > timeout) {
      fail('Timed out waiting for $finder');
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// The card at the front of the ring: the widest one on screen.
Finder _frontCard() {
  final cards = find.byType(MerryGoRoundCard).evaluate().toList();
  Element? best;
  var bestWidth = 0.0;
  for (final e in cards) {
    final box = e.renderObject as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) continue;
    final rect = MatrixUtils.transformRect(
        box.getTransformTo(null), Offset.zero & box.size);
    if (rect.width > bestWidth) {
      bestWidth = rect.width;
      best = e;
    }
  }
  expect(best, isNotNull, reason: 'no card on screen');
  final target = best!;
  return find.byElementPredicate((e) => identical(e, target));
}

Future<void> _pinch(
    WidgetTester tester, Offset center, double from, double to) async {
  const diagonal = Offset(0.7071, 0.7071);
  final a = await tester.startGesture(center - diagonal * from, pointer: 7);
  final b = await tester.startGesture(center + diagonal * from, pointer: 8);
  // Fingers rest for a frame before they move, as real ones do. Android's drag
  // threshold is small enough for a swipe to win otherwise.
  await tester.pump(const Duration(milliseconds: 16));
  for (var i = 1; i <= 10; i++) {
    final d = from + (to - from) * i / 10;
    await a.moveTo(center - diagonal * d);
    await b.moveTo(center + diagonal * d);
    await tester.pump(const Duration(milliseconds: 16));
  }
  await a.up();
  await b.up();
  await _run(tester, const Duration(milliseconds: 600));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('basic page: next button turns the ring', (tester) async {
    await tester.pumpWidget(const DemoApp());
    await _run(tester, const Duration(seconds: 1));
    // Pause auto-rotation so the front item only changes on next().
    await tester.tap(find.text('Auto-rotate'));
    await _run(tester, const Duration(seconds: 1));
    final carousel =
        tester.widget<MerryGoRoundCarousel>(find.byType(MerryGoRoundCarousel));
    final controller = carousel.controller!;
    final before = controller.currentIndex;
    await tester.tap(find.byIcon(Icons.chevron_right));
    await _run(tester, const Duration(seconds: 1));
    expect(controller.currentIndex, (before + 1) % carousel.itemCount);
  });

  testWidgets('card carousel: open, close, swipe up, snapshots',
      (tester) async {
    await tester.pumpWidget(const DemoApp());
    await _run(tester, const Duration(milliseconds: 500));
    await tester.tap(find.byTooltip('Card carousel'));
    await _run(tester, const Duration(seconds: 1));

    // Tap the front card: it expands into the detail page.
    await tester.tap(_frontCard());
    await _waitFor(tester, find.text('Book this trip'));
    await _run(tester, const Duration(milliseconds: 600));
    expect(find.text('Book this trip'), findsOneWidget);

    // The close button puts it back on the ring.
    await tester.tap(find.byTooltip('Close'));
    await _run(tester, const Duration(seconds: 1));
    expect(find.text('Book this trip'), findsNothing);

    // With snapshot transitions on, swipe the front card up.
    await tester.tap(find.text('Snapshot transitions'));
    await _run(tester, const Duration(milliseconds: 500));
    // The first swipe of a debug build can hit a frame over 40 ms, after which
    // Flutter takes the finger as stopped (no fling), so allow a second one.
    final page = find.text('Book this trip');
    for (var i = 0; i < 2 && page.evaluate().isEmpty; i++) {
      await tester.fling(_frontCard(), const Offset(0, -200), 1500);
      await _run(tester, const Duration(seconds: 1));
    }
    expect(page, findsOneWidget);
    await _run(tester, const Duration(milliseconds: 800));

    // Drag the page down to dismiss it.
    final drag = await tester.startGesture(
        tester.getCenter(find.text('Book this trip')) - const Offset(0, 200));
    for (var i = 0; i < 12; i++) {
      await drag.moveBy(const Offset(0, 40));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await drag.up();
    await _run(tester, const Duration(seconds: 1));
    expect(find.text('Book this trip'), findsNothing);
  });

  testWidgets('image carousel: viewer rotates, pinches, swipes, closes',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const DemoApp());
    await _run(tester, const Duration(milliseconds: 500));
    await tester.tap(find.byTooltip('Image carousel'));
    await _run(tester, const Duration(seconds: 3));

    await tester.tap(_frontCard());
    final counter = find.textContaining(RegExp(r'^\d / 8$'));
    await _waitFor(tester, counter);
    await _run(tester, const Duration(milliseconds: 600));
    final opened = tester.widget<Text>(counter).data!;

    // Rotate a quarter turn with the button.
    await tester.tap(find.bySemanticsLabel('Rotate image'));
    await _run(tester, const Duration(milliseconds: 600));

    // A diagonal pinch zooms in (it used to be taken by drag-to-dismiss).
    final viewerFinder = find.byType(InteractiveViewer).hitTestable().first;
    final center = tester.getCenter(viewerFinder);
    await _pinch(tester, center, 30, 160);
    final viewer = tester.widget<InteractiveViewer>(viewerFinder);
    expect(viewer.transformationController!.value.getMaxScaleOnAxis(),
        greaterThan(1.5));
    expect(counter, findsOneWidget, reason: 'the pinch must not close it');

    // Pinch back out, then swipe to the next photo.
    await _pinch(tester, center, 160, 20);
    await tester.fling(viewerFinder, const Offset(-300, 0), 1500);
    await _run(tester, const Duration(seconds: 1));
    final swiped = tester.widget<Text>(counter).data!;
    expect(swiped, isNot(opened));

    // Close: the viewer goes away.
    await tester.tap(find.bySemanticsLabel('Close image viewer'));
    await _run(tester, const Duration(seconds: 2));
    expect(counter, findsNothing);
    semantics.dispose();
  });

  testWidgets('vertical picker: swipe up picks the next mood', (tester) async {
    await tester.pumpWidget(const DemoApp());
    await _run(tester, const Duration(milliseconds: 500));
    await tester.tap(find.byTooltip('Vertical picker'));
    await _waitFor(tester, find.textContaining('Play Focus'));
    // The home page's ring is still mounted under this page.
    final drum = find.byType(MerryGoRoundCarousel).last;
    final drag = await tester.startGesture(tester.getCenter(drum));
    for (var i = 0; i < 10; i++) {
      await drag.moveBy(const Offset(0, -12));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await drag.up();
    await _run(tester, const Duration(seconds: 2));
    expect(find.textContaining('Play Workout'), findsOneWidget);
  });

  testWidgets('from server page keeps its selection when the list changes',
      (tester) async {
    await tester.pumpWidget(const DemoApp());
    await _run(tester, const Duration(milliseconds: 500));
    await tester.tap(find.byTooltip('From server'));
    await _waitFor(tester, find.text('Simulate server error'));
    expect(find.text('Book'), findsOneWidget);

    // Jaipur costs less than the limit; Ladakh doesn't. Both a refresh, which
    // comes back in another order, and the filter keep Jaipur at the front.
    tester
        .widget<MerryGoRoundCarousel>(find.byType(MerryGoRoundCarousel))
        .controller!
        .jumpToIndex(2);
    await _run(tester, const Duration(seconds: 1));
    expect(find.text('Jaipur, India'), findsOneWidget);
    await tester.tap(find.byTooltip('Refresh'));
    await _run(tester, const Duration(seconds: 3));
    expect(find.text('Jaipur, India'), findsOneWidget);
    final filter = find.text('Under ₹20,000');
    await tester.ensureVisible(filter);
    await _run(tester, const Duration(milliseconds: 300));
    await tester.tap(filter);
    await _run(tester, const Duration(seconds: 1));
    expect(find.text('Jaipur, India'), findsOneWidget);
    expect(find.text('Ladakh'), findsNothing);
  });
}
