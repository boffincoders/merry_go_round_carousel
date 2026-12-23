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

void main() {
  late MerryGoRoundController controller;
  setUp(() => controller = MerryGoRoundController());

  group('MerryGoRoundCardCarousel', () {
    final key = GlobalKey<MerryGoRoundCardCarouselState<String>>();
    final collapsed = <int>[];

    Widget cards(List<String> names,
            {bool thumbnails = false, int? visible, bool autoRotate = false}) =>
        _app(MerryGoRoundCardCarousel<String>(
          key: key,
          items: names,
          itemKey: (name, index) => name,
          controller: controller,
          visibleItemCount: visible,
          autoRotate: autoRotate,
          onCollapsed: collapsed.add,
          cardBuilder: (context, name, index, depth) => Text('card $name'),
          detailBuilder: (context, name, index) => Text('Details of $name'),
          thumbnailBuilder: thumbnails
              ? (context, name, index, selected) =>
                  Text(selected ? '[$name]' : name)
              : null,
        ));

    setUp(collapsed.clear);

    testWidgets('an open card stays open and follows its item', (tester) async {
      await tester.pumpWidget(cards(['Ann', 'Bob', 'Cid', 'Dee']));
      key.currentState!.expand(1);
      await tester.pumpAndSettle();
      expect(find.text('Details of Bob'), findsOneWidget);

      await tester.pumpWidget(cards(['Zoe', 'Ann', 'Bob', 'Cid', 'Dee']));
      await tester.pumpAndSettle();
      expect(find.text('Details of Bob'), findsOneWidget);
      expect(key.currentState!.expandedIndex, 2);
      expect(controller.currentIndex, 2);

      key.currentState!.collapse();
      await tester.pumpAndSettle();
      expect(find.text('Details of Bob'), findsNothing);
      expect(collapsed, [2]);
      expect(key.currentState!.expandedIndex, isNull);
    });

    testWidgets('an open card closes when its item is removed', (tester) async {
      await tester
          .pumpWidget(cards(['Ann', 'Bob', 'Cid', 'Dee'], autoRotate: true));
      key.currentState!.expand(1);
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Details of Bob'), findsOneWidget);
      expect(controller.isAutoRotating, isFalse);

      await tester.pumpWidget(cards(['Ann', 'Cid', 'Dee'], autoRotate: true));
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Details of Bob'), findsNothing);
      expect(find.text('card Bob'), findsNothing);
      expect(key.currentState!.expandedIndex, isNull);
      expect(controller.isAutoRotating, isTrue);
      // The remaining cards still open.
      key.currentState!.expand(0);
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Details of Ann'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the selected thumbnail follows its item', (tester) async {
      await tester
          .pumpWidget(cards(['Ann', 'Bob', 'Cid', 'Dee'], thumbnails: true));
      controller.jumpToIndex(2);
      await tester.pumpAndSettle();
      expect(find.text('[Cid]'), findsOneWidget);
      await tester.pumpWidget(cards(['Bob', 'Cid', 'Dee'], thumbnails: true));
      await tester.pumpAndSettle();
      expect(find.text('[Cid]'), findsOneWidget);
      expect(find.textContaining('['), findsOneWidget);
    });

    testWidgets('a long list builds only the cards and thumbnails in view',
        (tester) async {
      final names = [for (var i = 0; i < 500; i++) 'n$i'];
      await tester.pumpWidget(cards(names, thumbnails: true, visible: 7));
      await tester.pumpAndSettle();
      expect(find.textContaining('card n'), findsNWidgets(7));
      expect(find.text('n60'), findsNothing);

      controller.jumpToIndex(250);
      await tester.pumpAndSettle();
      final bar = tester.getRect(find.byType(ListView));
      expect(
          tester.getCenter(find.text('[n250]')).dx, closeTo(bar.center.dx, 30));

      // A card that isn't on the ring yet turns round and opens.
      key.currentState!.expand(400);
      await tester.pumpAndSettle();
      expect(find.text('Details of n400'), findsOneWidget);
    });

    testWidgets('expand() reaches a far card with reduced motion',
        (tester) async {
      final names = [for (var i = 0; i < 100; i++) 'n$i'];
      await tester.pumpWidget(MediaQuery(
        data:
            const MediaQueryData(size: Size(800, 600), disableAnimations: true),
        child: MaterialApp(
          home: MerryGoRoundCardCarousel<String>(
            key: key,
            items: names,
            controller: controller,
            visibleItemCount: 5,
            cardBuilder: (context, name, index, depth) => Text('card $name'),
            detailBuilder: (context, name, index) => Text('Details of $name'),
          ),
        ),
      ));
      key.currentState!.expand(50);
      await tester.pumpAndSettle();
      expect(find.text('Details of n50'), findsOneWidget);
    });
  });

  group('MerryGoRoundImageCarousel', () {
    Widget images(List<int> ids, {int? visible}) =>
        _app(MerryGoRoundImageCarousel(
          images: [for (final i in ids) MemoryImage(_pixel, scale: i + 1.0)],
          imageKeys: ids,
          controller: controller,
          visibleItemCount: visible,
          semanticLabels: [for (final i in ids) 'Photo $i'],
        ));

    Future<void> open(WidgetTester tester, String label) async {
      await tester.tap(
          find
              .byWidgetPredicate((w) => w is Image && w.semanticLabel == label)
              .first,
          warnIfMissed: false);
      await tester.pumpAndSettle();
    }

    testWidgets('the viewer stays on its image when others are added',
        (tester) async {
      await tester.pumpWidget(images([1, 2, 3]));
      await tester.pumpAndSettle();
      await open(tester, 'Photo 1');
      await tester.fling(find.byType(PageView), const Offset(-400, 0), 1500);
      await tester.pumpAndSettle();
      expect(find.text('2 / 3'), findsOneWidget);

      await tester.pumpWidget(images([8, 9, 1, 2, 3]));
      await tester.pumpAndSettle();
      expect(find.text('4 / 5'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Close image viewer'));
      await tester.pumpAndSettle();
      expect(controller.currentIndex, 3); // Photo 2
    });

    testWidgets('the viewer closes when its image is removed', (tester) async {
      await tester.pumpWidget(images([1, 2, 3]));
      await tester.pumpAndSettle();
      await open(tester, 'Photo 1');
      await tester.pumpWidget(images([3]));
      await tester.pumpAndSettle();
      expect(find.byType(PageView), findsNothing);
    });

    testWidgets('backOpacity 1 keeps every card opaque', (tester) async {
      Future<List<double>> opacities(double back) async {
        await tester.pumpWidget(_app(MerryGoRoundImageCarousel(
          images: [for (var i = 0; i < 4; i++) MemoryImage(_pixel)],
          backOpacity: back,
        )));
        return [
          for (final o in tester.widgetList<Opacity>(find.descendant(
              of: find.byType(MerryGoRoundCarousel),
              matching: find.byType(Opacity))))
            o.opacity,
        ];
      }

      expect(await opacities(0.5), contains(0.5));
      expect(await opacities(1), everyElement(1));
    });

    testWidgets('a large album loads only the images on the ring',
        (tester) async {
      await tester
          .pumpWidget(images([for (var i = 0; i < 300; i++) i], visible: 7));
      await tester.pumpAndSettle();
      expect(find.byType(Image), findsNWidgets(7));
      await open(tester, 'Photo 0');
      expect(find.text('1 / 300'), findsOneWidget);
    });
  });
}
