import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:merry_go_round_carousel/merry_go_round_carousel.dart';

/// A stateful item, to check that state follows the item.
class _Item extends StatefulWidget {
  const _Item(this.id, {super.key});
  final String id;
  @override
  State<_Item> createState() => _ItemState();
}

class _ItemState extends State<_Item> {
  @override
  Widget build(BuildContext context) =>
      ColoredBox(color: Colors.blue, child: Text(widget.id));
}

Finder _item(String id) => find.byKey(ValueKey('w$id'));

void main() {
  late MerryGoRoundController controller;
  late List<int> changes;
  late List<int> selected;

  setUp(() {
    controller = MerryGoRoundController();
    changes = [];
    selected = [];
  });

  Widget ring(
    List<String> ids, {
    bool keyed = true,
    bool autoRotate = false,
    bool reduceMotion = false,
    int? visible,
    Duration duration = const Duration(milliseconds: 400),
  }) =>
      MaterialApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(disableAnimations: reduceMotion),
            child: Center(
              child: SizedBox(
                width: 400,
                child: MerryGoRoundCarousel.builder(
                  controller: controller,
                  itemCount: ids.length,
                  itemKey: keyed ? (i) => ids[i] : null,
                  visibleItemCount: visible,
                  itemChangeDuration: duration,
                  autoRotate: autoRotate,
                  onIndexChanged: changes.add,
                  onSelectedItemChanged: selected.add,
                  itemBuilder: (context, i, depth) =>
                      _Item(ids[i], key: ValueKey('w${ids[i]}')),
                ),
              ),
            ),
          ),
        ),
      );

  Future<void> show(WidgetTester tester, String ids,
      {String front = '', bool keyed = true, int? visible}) async {
    await tester
        .pumpWidget(ring(ids.split(''), keyed: keyed, visible: visible));
    if (front.isNotEmpty) controller.jumpToIndex(ids.indexOf(front));
    await tester.pumpAndSettle();
    changes.clear();
    selected.clear();
  }

  void expectAtRest() {
    expect(controller.isMoving, isFalse);
  }

  group('with itemKey', () {
    testWidgets('inserting before the front keeps the front item',
        (tester) async {
      await show(tester, 'abcde', front: 'c');
      await tester.pumpWidget(ring('xyabcde'.split('')));
      expect(controller.currentIndex, 4);
      await tester.pumpAndSettle();
      expect(controller.currentIndex, 4);
      // The index is new; the selected item isn't.
      expect(changes, [4]);
      expect(selected, isEmpty);
      expectAtRest();
    });

    testWidgets('removing before the front keeps the front item',
        (tester) async {
      await show(tester, 'abcde', front: 'd');
      await tester.pumpWidget(ring('cde'.split('')));
      await tester.pumpAndSettle();
      expect(controller.currentIndex, 1);
      expect(changes, [1]);
      expect(selected, isEmpty);
    });

    testWidgets('a reorder keeps the front item and every state',
        (tester) async {
      await show(tester, 'abcde', front: 'b');
      final states = {
        for (final id in 'abcde'.split('')) id: tester.state(_item(id)),
      };
      await tester.pumpWidget(ring('edcba'.split('')));
      await tester.pumpAndSettle();
      expect(controller.currentIndex, 3);
      for (final id in 'abcde'.split('')) {
        expect(tester.state(_item(id)), same(states[id]));
      }
    });

    testWidgets('removing the front item brings its neighbour forward',
        (tester) async {
      await show(tester, 'abcde', front: 'c');
      await tester.pumpWidget(ring('abde'.split('')));
      await tester.pumpAndSettle();
      // Same index, different item: both callbacks report it.
      expect(controller.currentIndex, 2);
      expect(changes, [2]);
      expect(selected, [2]);
    });

    testWidgets('an unchanged list changes nothing', (tester) async {
      await show(tester, 'abcde', front: 'c');
      controller.next();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(ring('abcde'.split('')));
      await tester.pumpAndSettle();
      expect(controller.currentIndex, 3);
      expect(changes, [3]);
    });

    testWidgets('items move to their new places without a jump',
        (tester) async {
      await show(tester, 'abcde', front: 'c');
      final before = tester.getCenter(_item('e'));
      await tester.pumpWidget(ring('abcdxye'.split('')));
      await tester.pump();
      expect((tester.getCenter(_item('e')) - before).distance, lessThan(1));
      await tester.pump(const Duration(milliseconds: 200));
      final during = tester.getCenter(_item('e'));
      await tester.pumpAndSettle();
      final after = tester.getCenter(_item('e'));
      expect((after - before).distance, greaterThan(10));
      expect((during - before).distance, greaterThan(1));
      expect((during - after).distance, greaterThan(1));
    });

    testWidgets('a removed item fades out, untappable, then goes',
        (tester) async {
      await show(tester, 'abcde', front: 'a');
      await tester.pumpWidget(ring('acde'.split('')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(_item('b'), findsOneWidget);
      await tester.tap(_item('b'), warnIfMissed: false);
      expect(
        tester
            .widget<ExcludeSemantics>(find
                .ancestor(
                    of: _item('b'), matching: find.byType(ExcludeSemantics))
                .first)
            .excluding,
        isTrue,
      );
      await tester.pumpAndSettle();
      expect(_item('b'), findsNothing);
      expect(controller.currentIndex, 0);
    });

    testWidgets('a second change during the first starts from where items are',
        (tester) async {
      await show(tester, 'abcde', front: 'c');
      await tester.pumpWidget(ring('xabcde'.split('')));
      await tester.pump(const Duration(milliseconds: 150));
      final before = {
        for (final id in 'abcde'.split('')) id: tester.getCenter(_item(id)),
      };
      // `x` leaves half faded in; `y` arrives.
      await tester.pumpWidget(ring('abcdey'.split('')));
      for (final id in before.keys) {
        expect(
            (tester.getCenter(_item(id)) - before[id]!).distance, lessThan(1),
            reason: id);
      }
      await tester.pumpAndSettle();
      expect(controller.currentIndex, 2);
      expect(_item('x'), findsNothing);
      expect(_item('y'), findsOneWidget);
    });

    testWidgets('an item removed and added straight back keeps its state',
        (tester) async {
      await show(tester, 'abcde', front: 'a');
      final state = tester.state(_item('c'));
      await tester.pumpWidget(ring('abde'.split('')));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(ring('abcde'.split('')));
      await tester.pumpAndSettle();
      expect(tester.state(_item('c')), same(state));
    });

    testWidgets('a turn in progress carries on to its item', (tester) async {
      await show(tester, 'abcdef', front: 'a');
      controller.animateToIndex(2); // c
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(ring('xyabcdef'.split('')));
      await tester.pumpAndSettle();
      expect(controller.currentIndex, 4); // c again
      expect(selected, [4]);
    });

    testWidgets('a drag carries on through a change', (tester) async {
      await show(tester, 'abcdef', front: 'c');
      final gesture = await tester.startGesture(tester.getCenter(_item('c')));
      await gesture.moveBy(const Offset(-30, 0));
      await tester.pump();
      await tester.pumpWidget(ring('xabcdef'.split('')));
      await tester.pump();
      expect(controller.currentIndex, 3);
      expect(controller.isMoving, isTrue);
      await gesture.moveBy(const Offset(4, 0));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(controller.currentIndex, 3);
      expect(controller.isMoving, isFalse);
    });

    testWidgets('auto-rotation keeps going through a change', (tester) async {
      await tester.pumpWidget(ring('abcde'.split(''), autoRotate: true));
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpWidget(ring('xabcde'.split(''), autoRotate: true));
      await tester.pump();
      expect(controller.isAutoRotating, isTrue);
      final angle = controller.angle;
      await tester.pump(const Duration(milliseconds: 500));
      expect(controller.angle, greaterThan(angle));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets(
        'a change right after a wheel scroll still settles and '
        'resumes auto-rotation', (tester) async {
      for (final keyed in [true, false]) {
        await tester.pumpWidget(
            ring('abcde'.split(''), autoRotate: true, keyed: keyed));
        await tester.pump(const Duration(milliseconds: 16));
        final pointer = TestPointer(1, PointerDeviceKind.mouse)
          ..hover(tester.getCenter(find.byType(MerryGoRoundCarousel)));
        await tester.sendEventToBinding(pointer.scroll(const Offset(0, 30)));
        await tester.pump(const Duration(milliseconds: 20));
        expect(controller.isAutoRotating, isFalse);
        await tester.pumpWidget(
            ring('abcdef'.split(''), autoRotate: true, keyed: keyed));
        for (var i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(controller.isAutoRotating, isTrue, reason: 'keyed: $keyed');
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('emptying and refilling the list', (tester) async {
      await show(tester, 'abc', front: 'b');
      await tester.pumpWidget(ring([]));
      await tester.pumpAndSettle();
      expect(find.byType(_Item), findsNothing);
      await tester.pumpWidget(ring('de'.split('')));
      await tester.pumpAndSettle();
      expect(controller.currentIndex, 0);
      expect(find.byType(_Item), findsNWidgets(2));
    });

    testWidgets('a completely new list replaces the old one', (tester) async {
      await show(tester, 'abcde', front: 'e');
      await tester.pumpWidget(ring('xyz'.split('')));
      await tester.pumpAndSettle();
      expect(controller.currentIndex, 2);
      expect(selected, [2]);
      expect(find.byType(_Item), findsNWidgets(3));
    });

    testWidgets('reduced motion and a zero duration apply changes at once',
        (tester) async {
      for (final reduce in [true, false]) {
        Widget build(String ids) => ring(ids.split(''),
            reduceMotion: reduce,
            duration:
                reduce ? const Duration(milliseconds: 400) : Duration.zero);
        await tester.pumpWidget(build('abcde'));
        await tester.pumpWidget(build('acde'));
        expect(_item('b'), findsNothing);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('disposing during a change', (tester) async {
      await show(tester, 'abcde');
      await tester.pumpWidget(ring('acde'.split('')));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('duplicate keys are reported', (tester) async {
      await tester.pumpWidget(ring('aab'.split('')));
      expect(tester.takeException(), isAssertionError);
    });
  });

  testWidgets('without itemKey the wheel stays on the index', (tester) async {
    await show(tester, 'abcde', front: 'c', keyed: false);
    await tester.pumpWidget(ring('xabcde'.split(''), keyed: false));
    await tester.pumpAndSettle();
    expect(controller.currentIndex, 2);
    expect(changes, isEmpty);
  });

  group('visibleItemCount', () {
    final many = [for (var i = 0; i < 200; i++) 'i$i'];

    testWidgets('builds only the items around the front', (tester) async {
      await tester.pumpWidget(ring(many, visible: 7));
      expect(find.byType(_Item), findsNWidgets(7));
      expect(_item('i0'), findsOneWidget);
      expect(_item('i3'), findsOneWidget);
      expect(_item('i197'), findsOneWidget);
      expect(_item('i4'), findsNothing);
    });

    testWidgets('turns through every item and wraps', (tester) async {
      await tester.pumpWidget(ring(many, visible: 7));
      controller.previous();
      await tester.pumpAndSettle();
      expect(controller.currentIndex, 199);
      controller.animateToIndex(3);
      await tester.pumpAndSettle();
      expect(controller.currentIndex, 3);
      for (var i = 0; i < 12; i++) {
        controller.next();
        await tester.pumpAndSettle();
        expect(find.byType(_Item).evaluate().length, inInclusiveRange(7, 8));
      }
      expect(controller.currentIndex, 15);
      controller.jumpToIndex(120);
      await tester.pump();
      expect(_item('i120'), findsOneWidget);
    });

    testWidgets('the front item sits where it does on a small ring',
        (tester) async {
      await tester.pumpWidget(ring('abcdefg'.split('')));
      final small = tester.getRect(_item('a'));
      await tester.pumpWidget(ring(many, visible: 7));
      await tester.pumpAndSettle();
      expect(tester.getRect(_item('i0')), rectMoreOrLessEquals(small));
    });

    testWidgets('a short list ignores it', (tester) async {
      await tester.pumpWidget(ring('abc'.split(''), visible: 7));
      expect(find.byType(_Item), findsNWidgets(3));
    });

    testWidgets('keeps the front item through changes', (tester) async {
      await tester.pumpWidget(ring(many, visible: 7));
      controller.jumpToIndex(100);
      await tester.pumpAndSettle();
      await tester.pumpWidget(ring(many.sublist(50), visible: 7));
      await tester.pumpAndSettle();
      expect(controller.currentIndex, 50);
      expect(_item('i100'), findsOneWidget);
      expect(find.byType(_Item), findsNWidgets(7));
    });

    testWidgets('changing it keeps the front item', (tester) async {
      for (final keyed in [true, false]) {
        await tester.pumpWidget(ring(many, visible: 7, keyed: keyed));
        controller.jumpToIndex(30);
        await tester.pumpAndSettle();
        await tester.pumpWidget(ring(many, visible: 5, keyed: keyed));
        await tester.pumpAndSettle();
        expect(controller.currentIndex, 30, reason: 'keyed: $keyed');
        expect(find.byType(_Item), findsNWidgets(5));
        await tester.pumpWidget(const SizedBox());
      }
    });
  });
}
