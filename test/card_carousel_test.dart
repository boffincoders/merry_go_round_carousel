import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:merry_go_round_carousel/merry_go_round_carousel.dart';

/// A 1 × 1 transparent PNG.
final Uint8List _pixel = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, //
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

Widget _app(Widget child) => MaterialApp(
      home: Scaffold(body: Center(child: SizedBox(width: 600, child: child))),
    );

const _names = ['Ann', 'Bob', 'Cid', 'Dee', 'Eve'];

MerryGoRoundCardCarousel<String> _cards({
  Key? key,
  MerryGoRoundController? controller,
  bool expandOnTap = true,
  bool autoRotate = false,
  bool snapshotTransitions = false,
  MerryGoRoundCardStyle style = MerryGoRoundCardCarousel.defaultStyle,
  MerryGoRoundCardStyle? frontStyle,
  MerryGoRoundThumbnailBuilder<String>? thumbnailBuilder,
  ValueChanged<int>? onExpanded,
  ValueChanged<int>? onCollapsed,
  Axis axis = Axis.horizontal,
}) {
  return MerryGoRoundCardCarousel<String>(
    key: key,
    items: _names,
    controller: controller,
    expandOnTap: expandOnTap,
    axis: axis,
    autoRotate: autoRotate,
    snapshotTransitions: snapshotTransitions,
    style: style,
    frontStyle: frontStyle,
    thumbnailBuilder: thumbnailBuilder,
    onExpanded: onExpanded,
    onCollapsed: onCollapsed,
    cardBuilder: (context, name, index, depth) =>
        Center(key: ValueKey('card$index'), child: Text(name)),
    detailBuilder: (context, name, index) => Center(
      child: Text('Details of $name'),
    ),
  );
}

Finder _card(int i) => find.byKey(ValueKey('card$i'));

Finder _image(String label) =>
    find.byWidgetPredicate((w) => w is Image && w.semanticLabel == label).first;

void main() {
  group('MerryGoRoundCardStyle', () {
    test('draws background, border, corners and shadow', () {
      const style = MerryGoRoundCardStyle(
        backgroundColor: Color(0xFF112233),
        borderColor: Color(0xFFFFFFFF),
        borderWidth: 2,
        borderRadius: BorderRadius.all(Radius.circular(10)),
        boxShadow: [BoxShadow(blurRadius: 4)],
      );
      final d = style.toDecoration();
      expect(d.color, const Color(0xFF112233));
      expect(d.border, Border.all(color: const Color(0xFFFFFFFF), width: 2));
      expect(d.borderRadius, const BorderRadius.all(Radius.circular(10)));
      expect(d.boxShadow, hasLength(1));
    });

    test('a gradient replaces the background color; no border at width 0', () {
      const gradient = LinearGradient(colors: [Colors.red, Colors.blue]);
      const style = MerryGoRoundCardStyle(
        backgroundColor: Colors.green,
        gradient: gradient,
        borderColor: Colors.white,
      );
      final d = style.toDecoration();
      expect(d.color, isNull);
      expect(d.gradient, gradient);
      expect(d.border, isNull);
    });

    test('lerp, copyWith and equality', () {
      const a = MerryGoRoundCardStyle(
          backgroundColor: Color(0xFF000000), borderWidth: 0);
      const b = MerryGoRoundCardStyle(
        backgroundColor: Color(0xFFFFFFFF),
        borderColor: Color(0xFFFF0000),
        borderWidth: 4,
      );
      expect(MerryGoRoundCardStyle.lerp(a, b, 0).backgroundColor,
          a.backgroundColor);
      expect(MerryGoRoundCardStyle.lerp(a, b, 1), b);
      expect(MerryGoRoundCardStyle.lerp(a, b, 0.5).borderWidth, 2);
      expect(
          a.copyWith(
              borderWidth: 4,
              borderColor: const Color(0xFFFF0000),
              backgroundColor: const Color(0xFFFFFFFF)),
          b);
      expect(a.hashCode, a.copyWith().hashCode);
    });
  });

  testWidgets('MerryGoRoundCard draws its style around the child',
      (tester) async {
    await tester.pumpWidget(_app(const Center(
        child: SizedBox(
      width: 100,
      height: 100,
      child: MerryGoRoundCard(
        style: MerryGoRoundCardStyle(
          backgroundColor: Colors.teal,
          borderColor: Colors.white,
          borderWidth: 3,
          padding: EdgeInsets.all(5),
        ),
        child: SizedBox.expand(key: ValueKey('content')),
      ),
    ))));
    // Inside the 5 px padding; the border is drawn over the content, so its
    // width doesn't change the layout.
    expect(tester.getSize(find.byKey(const ValueKey('content'))),
        const Size(90, 90));
  });

  testWidgets(
      'closing a card while the ring turns keeps the semantics tree valid',
      (tester) async {
    // Regression: a border width that changed as cards blended into
    // frontStyle changed the layout in the frames where a closed card is
    // shown again, which broke the semantics tree.
    final semantics = tester.ensureSemantics();
    const back = MerryGoRoundCardStyle(
        backgroundColor: Colors.white,
        borderColor: Colors.grey,
        borderWidth: 1);
    final front = back.copyWith(borderColor: Colors.purple, borderWidth: 3);
    final controller = MerryGoRoundController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_app(MerryGoRoundCardCarousel<String>(
      items: _names,
      controller: controller,
      autoRotate: true,
      autoRotateSpeed: 0.25,
      style: back,
      frontStyle: front,
      physics: const ExpandableAnimationPhysics.spring(dampingRatio: 0.85),
      cardBuilder: (context, name, index, depth) =>
          Center(key: ValueKey('card$index'), child: Text(name)),
      detailBuilder: (context, name, index) => Text('Details of $name'),
    )));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.tapAt(tester.getCenter(_card(controller.currentIndex)));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.binding.handlePopRoute();
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    semantics.dispose();
  });

  testWidgets(
      'closing a card while cards blend into other corners keeps the '
      'semantics tree valid', (tester) async {
    // Regression: the card clip marked semantics dirty every frame while its
    // corners blended from style to frontStyle, which broke the semantics
    // tree in the frames after a card closed.
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_app(MerryGoRoundCardCarousel<String>(
      items: _names,
      autoRotate: true,
      autoRotateSpeed: 0.25,
      frontStyle: MerryGoRoundCardCarousel.defaultStyle
          .copyWith(borderRadius: BorderRadius.circular(28)),
      cardBuilder: (context, name, index, depth) => const Icon(Icons.flight),
      detailBuilder: (context, name, index) => Text('Details of $name'),
    )));
    for (var t = 0; t < 1500; t += 16) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    tester
        .state<MerryGoRoundCardCarouselState<String>>(
            find.byType(MerryGoRoundCardCarousel<String>))
        .expand();
    for (var t = 0; t < 1200; t += 16) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(find.textContaining('Details of'), findsOneWidget);
    await tester.binding.handlePopRoute();
    for (var t = 0; t < 1500; t += 16) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    semantics.dispose();
  });

  testWidgets('the card clip rounds painting and hit testing', (tester) async {
    var taps = 0;
    await tester.pumpWidget(Center(
      child: SizedBox(
        width: 100,
        height: 100,
        child: MerryGoRoundCard(
          style: const MerryGoRoundCardStyle(
              borderRadius: BorderRadius.all(Radius.circular(40))),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => taps++,
          ),
        ),
      ),
    ));
    final box = tester.getRect(find.byType(MerryGoRoundCard));
    await tester.tapAt(box.center);
    expect(taps, 1);
    // The very corner is outside the rounded clip.
    await tester.tapAt(box.topLeft + const Offset(2, 2), buttons: 1);
    expect(taps, 1);
  });

  testWidgets('cardDependsOnDepth: false builds each card once',
      (tester) async {
    var calls = 0;
    await tester.pumpWidget(_app(MerryGoRoundCardCarousel<String>(
      items: _names,
      autoRotate: true,
      cardDependsOnDepth: false,
      frontStyle: MerryGoRoundCardCarousel.defaultStyle
          .copyWith(borderColor: Colors.purple, borderWidth: 3),
      cardBuilder: (context, name, index, depth) {
        calls++;
        return Text(name);
      },
      detailBuilder: (context, name, index) => Text('Details of $name'),
    )));
    final first = calls;
    expect(first, _names.length);
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(calls, first);
  });

  testWidgets('a vertical card ring ignores swipe up and turns instead',
      (tester) async {
    final controller = MerryGoRoundController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_app(SizedBox(
      height: 600,
      child: _cards(controller: controller, axis: Axis.vertical),
    )));
    await tester.fling(_card(0), const Offset(0, -200), 1500);
    await tester.pumpAndSettle();
    expect(find.textContaining('Details of'), findsNothing);
    expect(controller.currentIndex, isNot(0));
  });

  testWidgets('the keyboard focus outline has the front card\'s corners',
      (tester) async {
    const corners = BorderRadius.all(Radius.circular(22));
    await tester.pumpWidget(_app(_cards(
      frontStyle:
          MerryGoRoundCardCarousel.defaultStyle.copyWith(borderRadius: corners),
    )));
    final ring =
        tester.widget<MerryGoRoundCarousel>(find.byType(MerryGoRoundCarousel));
    final outline = ring.focusDecoration! as BoxDecoration;
    expect(outline.borderRadius, corners);
    expect(outline.border, isNotNull);

    // A custom outline is passed through as it is.
    const custom = BoxDecoration(color: Color(0x22000000));
    await tester.pumpWidget(_app(MerryGoRoundImageCarousel(
      images: [MemoryImage(_pixel)],
      focusDecoration: custom,
    )));
    expect(
        tester
            .widget<MerryGoRoundCarousel>(find.byType(MerryGoRoundCarousel))
            .focusDecoration,
        custom);
  });

  testWidgets('a stateful item keeps its state when it reaches the front',
      (tester) async {
    final controller = MerryGoRoundController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_app(MerryGoRoundCarousel(
      controller: controller,
      children: [
        for (var i = 0; i < 5; i++) _Counter(key: ValueKey('counter$i')),
      ],
    )));
    final state = tester.state(find.byKey(const ValueKey('counter1')));
    controller.animateToIndex(1);
    await tester.pumpAndSettle();
    expect(controller.currentIndex, 1);
    expect(tester.state(find.byKey(const ValueKey('counter1'))), same(state));
  });

  group('MerryGoRoundCardCarousel', () {
    testWidgets('tapping the front card expands it and back collapses it',
        (tester) async {
      final expanded = <int>[];
      final collapsed = <int>[];
      await tester.pumpWidget(_app(_cards(
        onExpanded: expanded.add,
        onCollapsed: collapsed.add,
      )));
      expect(find.text('Details of Ann'), findsNothing);

      await tester.tap(_card(0));
      await tester.pumpAndSettle();
      expect(find.text('Details of Ann'), findsOneWidget);
      expect(expanded, [0]);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Details of Ann'), findsNothing);
      expect(collapsed, [0]);
    });

    testWidgets('tapping a side card turns the ring to it without expanding',
        (tester) async {
      final controller = MerryGoRoundController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(_cards(controller: controller)));

      await tester.tap(_card(1), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(controller.currentIndex, 1);
      expect(find.text('Details of Bob'), findsNothing);

      await tester.tap(_card(1));
      await tester.pumpAndSettle();
      expect(find.text('Details of Bob'), findsOneWidget);
    });

    testWidgets('swiping the front card up expands it', (tester) async {
      await tester.pumpWidget(_app(_cards()));
      await tester.fling(_card(0), const Offset(0, -150), 1000);
      await tester.pumpAndSettle();
      expect(find.text('Details of Ann'), findsOneWidget);
    });

    testWidgets('expandOnTap: false keeps taps from expanding', (tester) async {
      await tester.pumpWidget(_app(_cards(expandOnTap: false)));
      await tester.tap(_card(0));
      await tester.pumpAndSettle();
      expect(find.text('Details of Ann'), findsNothing);
    });

    testWidgets('Enter expands the front card when focused', (tester) async {
      await tester.pumpWidget(_app(_cards()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Details of Ann'), findsOneWidget);
    });

    testWidgets('expand() from code turns the ring first', (tester) async {
      final key = GlobalKey<MerryGoRoundCardCarouselState<String>>();
      final controller = MerryGoRoundController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(_cards(key: key, controller: controller)));

      final done = key.currentState!.expand(3);
      await tester.pumpAndSettle();
      await done;
      expect(controller.currentIndex, 3);
      expect(find.text('Details of Dee'), findsOneWidget);
      expect(key.currentState!.expandedIndex, 3);

      final closed = key.currentState!.collapse();
      await tester.pumpAndSettle();
      await closed;
      expect(find.text('Details of Dee'), findsNothing);
      expect(key.currentState!.expandedIndex, isNull);
    });

    testWidgets('auto-rotation stops while a card is open', (tester) async {
      final controller = MerryGoRoundController();
      addTearDown(controller.dispose);
      await tester
          .pumpWidget(_app(_cards(controller: controller, autoRotate: true)));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(controller.isAutoRotating, isTrue);

      await tester.tapAt(tester.getCenter(_card(controller.currentIndex)));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(controller.isAutoRotating, isFalse);
      final angle = controller.angle;
      await tester.pump(const Duration(seconds: 1));
      expect(controller.angle, angle);

      await tester.binding.handlePopRoute();
      for (var i = 0; i < 15; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Details of Ann'), findsNothing);
      expect(controller.isAutoRotating, isTrue);
      // Stop the ticker before the test ends.
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('auto-rotation moves forwards through the items',
        (tester) async {
      final controller = MerryGoRoundController();
      addTearDown(controller.dispose);
      final fronts = <int>[];
      await tester.pumpWidget(_app(MerryGoRoundCardCarousel<String>(
        items: _names,
        controller: controller,
        autoRotate: true,
        autoRotateSpeed: 2,
        onIndexChanged: fronts.add,
        cardBuilder: (context, name, index, depth) => Text(name),
        detailBuilder: (context, name, index) => Text(name),
      )));
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(fronts.take(3), [1, 2, 3]);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the front card blends into frontStyle', (tester) async {
      const back = MerryGoRoundCardStyle(backgroundColor: Colors.grey);
      const front = MerryGoRoundCardStyle(
        backgroundColor: Colors.grey,
        borderColor: Colors.amber,
        borderWidth: 4,
      );
      await tester.pumpWidget(_app(_cards(style: back, frontStyle: front)));
      MerryGoRoundCardStyle styleOf(int i) => tester
          .widget<MerryGoRoundCard>(find.ancestor(
              of: _card(i), matching: find.byType(MerryGoRoundCard)))
          .style;
      expect(styleOf(0), front);
      expect(styleOf(2), back);
    });

    testWidgets('thumbnails turn the ring and show the selection',
        (tester) async {
      final controller = MerryGoRoundController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(_cards(
        controller: controller,
        thumbnailBuilder: (context, name, index, selected) => Text(
          selected ? '[$name]' : name.toLowerCase(),
          key: ValueKey('thumb$index'),
        ),
      )));
      expect(find.text('[Ann]'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('thumb2')));
      await tester.pumpAndSettle();
      expect(controller.currentIndex, 2);
      expect(find.text('[Cid]'), findsOneWidget);
      expect(find.text('[Ann]'), findsNothing);
    });

    testWidgets('snapshotTransitions snapshots only while morphing',
        (tester) async {
      await tester.pumpWidget(_app(_cards(snapshotTransitions: true)));
      bool snapshotting() => tester
          .widgetList<SnapshotWidget>(find.byType(SnapshotWidget))
          .any((w) => w.controller.allowSnapshotting);
      expect(snapshotting(), isFalse);

      await tester.tap(_card(0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(snapshotting(), isTrue);

      await tester.pumpAndSettle();
      expect(find.text('Details of Ann'), findsOneWidget);
      expect(snapshotting(), isFalse);
    });
  });

  group('MerryGoRoundImageCarousel', () {
    final images = [
      for (var i = 0; i < 3; i++) MemoryImage(_pixel, scale: i + 1.0)
    ];

    testWidgets('opens a viewer, swipes, and turns the ring on close',
        (tester) async {
      final controller = MerryGoRoundController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(MerryGoRoundImageCarousel(
        images: images,
        controller: controller,
        semanticLabels: const ['One', 'Two', 'Three'],
      )));
      await tester.pumpAndSettle();

      await tester.tap(_image('One'));
      await tester.pumpAndSettle();
      expect(find.text('1 / 3'), findsOneWidget);

      await tester.fling(find.byType(PageView), const Offset(-400, 0), 1500);
      await tester.pumpAndSettle();
      expect(find.text('2 / 3'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Close image viewer'));
      await tester.pumpAndSettle();
      expect(find.text('2 / 3'), findsNothing);
      expect(controller.currentIndex, 1);
    });

    testWidgets('the ring shows resized images and the viewer the originals',
        (tester) async {
      await tester.pumpWidget(_app(MerryGoRoundImageCarousel(
        images: images,
        semanticLabels: const ['One', 'Two', 'Three'],
      )));
      await tester.pumpAndSettle();
      final card = tester.widget<Image>(_image('One'));
      expect(card.image, isA<ResizeImage>());
      final resized = card.image as ResizeImage;
      expect(resized.imageProvider, images[0]);
      // Twice the longest side of the default 140 × 190 card, at 3x.
      final dpr = tester.view.devicePixelRatio;
      expect(resized.width, (190 * dpr * 2).ceil());

      await tester.tap(_image('One'));
      await tester.pumpAndSettle();
      final shown = tester
          .widgetList<Image>(find.byType(Image))
          .map((i) => i.image)
          .toList();
      expect(shown, contains(images[0]));
    });

    testWidgets('resizeCardImages: false shows the originals on the ring',
        (tester) async {
      await tester.pumpWidget(_app(MerryGoRoundImageCarousel(
        images: images,
        resizeCardImages: false,
        semanticLabels: const ['One', 'Two', 'Three'],
      )));
      await tester.pumpAndSettle();
      expect(tester.widget<Image>(_image('One')).image, images[0]);
    });

    testWidgets('the rotate button turns the image a quarter turn',
        (tester) async {
      await tester.pumpWidget(_app(MerryGoRoundImageCarousel(
        images: images,
        semanticLabels: const ['One', 'Two', 'Three'],
      )));
      await tester.pumpAndSettle();
      await tester.tap(_image('One'));
      await tester.pumpAndSettle();

      double angle() {
        final t = tester.widget<Transform>(find
            .ancestor(
                of: find.byType(InteractiveViewer).first,
                matching: find.byType(Transform))
            .first);
        return t.transform.getRotation().entry(1, 0);
      }

      expect(angle(), closeTo(0, 1e-9));
      await tester.tap(find.bySemanticsLabel('Rotate image'));
      await tester.pumpAndSettle();
      // sin(90°) = 1.
      expect(angle(), closeTo(1, 1e-9));

      // Three quick taps add up to three more quarter turns: 360° in all.
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.bySemanticsLabel('Rotate image'));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pumpAndSettle();
      final t = tester.widget<Transform>(find
          .ancestor(
              of: find.byType(InteractiveViewer).first,
              matching: find.byType(Transform))
          .first);
      expect(t.transform.getRotation().entry(0, 0), closeTo(1, 1e-9));
      expect(angle(), closeTo(0, 1e-9));
    });

    testWidgets('a diagonal pinch zooms instead of changing page',
        (tester) async {
      await tester.pumpWidget(_app(MerryGoRoundImageCarousel(
        images: images,
        semanticLabels: const ['One', 'Two', 'Three'],
      )));
      await tester.pumpAndSettle();
      await tester.tap(_image('One'));
      await tester.pumpAndSettle();

      final center = tester.getCenter(find.byType(PageView));
      final a =
          await tester.startGesture(center - const Offset(10, 10), pointer: 1);
      final b =
          await tester.startGesture(center + const Offset(10, 10), pointer: 2);
      await tester.pump();
      for (var i = 1; i <= 10; i++) {
        await a.moveTo(center - Offset(10.0 + i * 12, 10.0 + i * 12));
        await b.moveTo(center + Offset(10.0 + i * 12, 10.0 + i * 12));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await a.up();
      await b.up();
      await tester.pumpAndSettle();

      expect(find.text('1 / 3'), findsOneWidget);
      final viewer = tester
          .widget<InteractiveViewer>(find.byType(InteractiveViewer).first);
      expect(viewer.transformationController!.value.getMaxScaleOnAxis(),
          greaterThan(1.5));
    });

    testWidgets('enableRotation: false hides the rotate button',
        (tester) async {
      await tester.pumpWidget(_app(MerryGoRoundImageCarousel(
        images: images,
        enableRotation: false,
        semanticLabels: const ['One', 'Two', 'Three'],
      )));
      await tester.pumpAndSettle();
      await tester.tap(_image('One'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Rotate image'), findsNothing);
      expect(find.bySemanticsLabel('Close image viewer'), findsOneWidget);
    });
  });
}

class _Counter extends StatefulWidget {
  const _Counter({super.key});

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
