@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';

import 'package:flutter_test/flutter_test.dart';

import 'package:forui/forui.dart';

import '../test_scaffold.dart';

void main() {
  testWidgets('blue screen', (tester) async {
    await tester.pumpWidget(
      TestScaffold.blue(
        child: FTheme(
          data: TestScaffold.blueScreen,
          child: const FCarousel(children: [SizedBox(), SizedBox()]),
        ),
      ),
    );

    await expectBlueScreen();
  });

  for (final theme in TestScaffold.themes) {
    for (final (name, axis, visible, gap) in [
      ('default', Axis.horizontal, 1, 20.0),
      ('sizes', Axis.horizontal, 2, 32.0),
      ('spacing', Axis.horizontal, 2, 20.0),
      ('vertical', Axis.vertical, 2, 20.0),
    ]) {
      testWidgets('carousel ${theme.name} $name', (tester) async {
        await tester.pumpWidget(
          TestScaffold(
            theme: theme.data,
            child: SizedBox(
              width: 360,
              height: axis == .vertical ? 366 : 220,
              child: FCarousel(
                axis: axis,
                visibleSlides: visible,
                style: .delta(slideSpacing: gap),
                children: const [
                  FCard(child: Center(child: Text('One'))),
                  FCard(child: Center(child: Text('Two'))),
                  FCard(child: Center(child: Text('Three'))),
                ],
              ),
            ),
          ),
        );

        await expectLater(find.byType(TestScaffold), matchesGoldenFile('carousel/${theme.name}/$name.png'));
      });
    }
  }
}
