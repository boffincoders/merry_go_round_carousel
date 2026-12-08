@Tags(<String>['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:merry_go_round_carousel/merry_go_round_carousel.dart';

const _colors = [
  Color(0xFF3F51B5),
  Color(0xFFE91E63),
  Color(0xFF009688),
  Color(0xFFFF9800),
  Color(0xFF9C27B0),
  Color(0xFF4CAF50),
];

Widget _frame(Widget child) => MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFFECEFF1),
        body: Center(
          child: RepaintBoundary(
            key: const ValueKey('golden'),
            child: SizedBox(
              width: 420,
              height: 420,
              child: ColoredBox(
                color: const Color(0xFFECEFF1),
                child: Center(child: child),
              ),
            ),
          ),
        ),
      ),
    );

List<Widget> _boxes() => [
      for (var i = 0; i < _colors.length; i++)
        DecoratedBox(
          decoration: BoxDecoration(
            color: _colors[i],
            borderRadius: BorderRadius.circular(12),
          ),
        ),
    ];

Future<void> _expectGolden(WidgetTester tester, String name) => expectLater(
    find.byKey(const ValueKey('golden')),
    matchesGoldenFile('goldens/$name.png'));

void main() {
  testWidgets('ring at rest', (tester) async {
    await tester.pumpWidget(_frame(MerryGoRoundCarousel(
      itemSize: const Size(80, 110),
      children: _boxes(),
    )));
    await _expectGolden(tester, 'ring_rest');
  });

  testWidgets('ring half a step round', (tester) async {
    final controller = MerryGoRoundController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_frame(MerryGoRoundCarousel(
      controller: controller,
      itemSize: const Size(80, 110),
      children: _boxes(),
    )));
    await tester.drag(find.byType(MerryGoRoundCarousel), const Offset(-40, 0),
        touchSlopX: 0);
    await tester.pump();
    await _expectGolden(tester, 'ring_turning');
    await tester.pumpAndSettle();
  });

  testWidgets('flat ring without 3D turn or tilt', (tester) async {
    await tester.pumpWidget(_frame(MerryGoRoundCarousel(
      itemSize: const Size(80, 110),
      tilt: 0,
      faceOutward: false,
      children: _boxes(),
    )));
    await _expectGolden(tester, 'ring_flat');
  });

  testWidgets('vertical ring', (tester) async {
    await tester.pumpWidget(_frame(MerryGoRoundCarousel(
      axis: Axis.vertical,
      itemSize: const Size(110, 70),
      children: _boxes(),
    )));
    await _expectGolden(tester, 'ring_vertical');
  });

  testWidgets('card styles blending into frontStyle', (tester) async {
    const style = MerryGoRoundCardStyle(
      backgroundColor: Color(0xFFFFFFFF),
      borderColor: Color(0xFFB0BEC5),
      borderWidth: 1,
      borderRadius: BorderRadius.all(Radius.circular(14)),
      boxShadow: [
        BoxShadow(
            color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 3)),
      ],
    );
    await tester.pumpWidget(_frame(MerryGoRoundCardCarousel<Color>(
      items: _colors,
      itemSize: const Size(90, 120),
      style: style,
      frontStyle: style.copyWith(
        borderColor: const Color(0xFF3F51B5),
        borderWidth: 3,
        borderRadius: const BorderRadius.all(Radius.circular(22)),
      ),
      cardBuilder: (context, color, index, depth) => Padding(
        padding: const EdgeInsets.all(10),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
      ),
      detailBuilder: (context, color, index) => ColoredBox(color: color),
    )));
    await _expectGolden(tester, 'card_styles');
  });

  testWidgets('expanded card', (tester) async {
    await tester.pumpWidget(_frame(MerryGoRoundCardCarousel<Color>(
      items: _colors,
      itemSize: const Size(90, 120),
      expandedColor: const Color(0xFFFFF8E1),
      cardBuilder: (context, color, index, depth) => ColoredBox(color: color),
      detailBuilder: (context, color, index) => Align(
        alignment: Alignment.topCenter,
        child: Container(height: 160, color: color),
      ),
    )));
    tester
        .state<MerryGoRoundCardCarouselState<Color>>(
            find.byType(MerryGoRoundCardCarousel<Color>))
        .expand();
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/card_expanded.png'));
  });
}
