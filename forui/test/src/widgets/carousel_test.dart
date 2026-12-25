import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:flutter_test/flutter_test.dart';

import 'package:forui/forui.dart';

import '../test_scaffold.dart';

void main() {
  const slides = [Text('One'), Text('Two'), Text('Three')];
  final buttons = find.byType(FButton);

  for (final direction in TextDirection.values) {
    testWidgets('buttons and swipe in ${direction.name}', (tester) async {
      final changes = <int>[];
      await tester.pumpWidget(
        TestScaffold.app(
          textDirection: direction,
          child: FCarousel(
            control: .managed(initial: 1, onChange: changes.add),
            children: slides,
          ),
        ),
      );

      expect(find.text('Two'), findsOneWidget);
      expect(find.bySemanticsLabel('Previous'), findsOneWidget);
      expect(find.bySemanticsLabel('Next'), findsOneWidget);
      final previous = tester.getCenter(buttons.first).dx;
      final next = tester.getCenter(buttons.last).dx;
      expect(previous < next, direction == .ltr);

      await tester.tap(buttons.last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final second = tester.getRect(find.text('Two'));
      final third = tester.getRect(find.text('Three'));
      expect(direction == .ltr ? third.left - second.right : second.left - third.right, closeTo(20, 0.01));
      await tester.pumpAndSettle();
      expect(find.text('Three'), findsOneWidget);
      expect(tester.widget<FButton>(buttons.last).onPress, isNull);
      expect(find.bySemanticsLabel(RegExp('Page 3 / 3')), findsOneWidget);

      await tester.drag(find.byType(PageView), Offset((next - previous) * 0.75, 0));
      await tester.pumpAndSettle();
      await tester.tap(buttons.first);
      await tester.pumpAndSettle();
      expect(tester.widget<FButton>(buttons.first).onPress, isNull);
      expect(changes, [2, 1, 0]);
    });
  }

  testWidgets('managed control follows the external index and releases it on replacement', (tester) async {
    final first = autoDispose(ValueNotifier(1));
    final second = autoDispose(ValueNotifier(0));
    final changes = <int>[];

    Future<void> pump(ValueNotifier<int> controller) async {
      await tester.pumpWidget(
        TestScaffold.app(
          child: FCarousel(
            control: .managed(controller: controller, onChange: changes.add),
            children: slides,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await pump(first);
    expect(find.text('Two'), findsOneWidget);
    first.value = 2;
    await tester.pumpAndSettle();
    expect(find.text('Three'), findsOneWidget);
    await pump(second);
    expect(find.text('One'), findsOneWidget);
    first.value = 0;
    await tester.tap(buttons.last);
    await tester.pumpAndSettle();
    expect(second.value, 1);
    expect(changes, [2, 1]);
  });

  testWidgets('lifted control leaves the index with the parent', (tester) async {
    final requests = <int>[];
    Future<void> pump(int index) async {
      await tester.pumpWidget(
        TestScaffold.app(
          child: FCarousel(
            control: .lifted(index: index, onChange: requests.add),
            children: slides,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await pump(0);
    await tester.tap(buttons.last);
    await tester.pumpAndSettle();
    expect(requests, [1]);
    expect(find.text('One'), findsOneWidget);
    await pump(1);
    expect(find.text('Two'), findsOneWidget);
    expect(requests, [1]);
  });

  testWidgets('theme sets the slide gap and the style can override it', (tester) async {
    final theme = TestScaffold.themes.first.data.copyWith(carouselStyle: const .delta(slideSpacing: 28));
    Future<double> gap(FCarouselStyleDelta style) async {
      await tester.pumpWidget(
        TestScaffold(
          theme: theme,
          child: FCarousel(visibleSlides: 2, style: style, children: slides),
        ),
      );
      return tester.getRect(find.text('Two')).left - tester.getRect(find.text('One')).right;
    }

    expect(await gap(const .context()), 28);
    expect(await gap(const .delta(slideSpacing: 0)), 0);
  });

  testWidgets('shrinking, clearing and restoring slides', (tester) async {
    final changes = <int>[];
    Future<void> pump(int count) async {
      await tester.pumpWidget(
        TestScaffold.app(
          child: FCarousel(
            control: .managed(initial: 2, onChange: changes.add),
            children: slides.take(count).toList(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await pump(3);
    await pump(1);
    expect(find.text('One'), findsOneWidget);
    expect(changes, [0]);
    expect(tester.widget<FButton>(buttons.first).onPress, isNull);
    expect(tester.widget<FButton>(buttons.last).onPress, isNull);
    await pump(0);
    expect(buttons, findsNothing);
    await pump(3);
    expect(find.text('One'), findsOneWidget);
    expect(tester.widget<FButton>(buttons.first).onPress, isNull);
  });

  testWidgets('keyboard activation respects reduced motion', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(reduceMotion: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(TestScaffold.app(child: const FCarousel(children: slides)));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(find.text('Two'), findsOneWidget);
  });

  for (final axis in Axis.values) {
    testWidgets('two visible slides and spacing along ${axis.name}', (tester) async {
      await tester.pumpWidget(
        TestScaffold.app(
          child: FCarousel(axis: axis, visibleSlides: 2, children: slides),
        ),
      );
      final first = tester.getRect(find.text('One'));
      final second = tester.getRect(find.text('Two'));
      expect(axis == .horizontal ? second.left - first.right : second.top - first.bottom, 20);
      await tester.tap(buttons.last);
      await tester.pumpAndSettle();
      expect(find.text('Two'), findsOneWidget);
      expect(find.text('Three'), findsOneWidget);
      expect(tester.widget<FButton>(buttons.last).onPress, isNull);
    });
  }

  testWidgets('loop wraps backwards and forwards', (tester) async {
    final changes = <int>[];
    await tester.pumpWidget(
      TestScaffold.app(
        child: FCarousel(
          control: .managed(loop: true, onChange: changes.add),
          children: slides,
        ),
      ),
    );
    await tester.tap(buttons.first);
    await tester.pumpAndSettle();
    expect(find.text('Three'), findsOneWidget);
    await tester.tap(buttons.last);
    await tester.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      await tester.tap(buttons.first);
      await tester.pumpAndSettle();
    }
    expect(changes, [2, 0, 2, 1, 0, 2, 1]);
  });

  testWidgets('autoplay pauses during touch and stops when motion is reduced', (tester) async {
    const delay = Duration(seconds: 2);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      TestScaffold.app(
        child: const FCarousel(
          control: .managed(autoplay: delay),
          children: slides,
        ),
      ),
    );
    final touch = await tester.startGesture(tester.getCenter(find.byType(PageView)));
    await tester.pump(delay);
    expect(find.text('One'), findsOneWidget);
    await touch.up();
    await tester.pump(delay);
    await tester.pumpAndSettle();
    expect(find.text('Two'), findsOneWidget);
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(reduceMotion: true);
    await tester.pumpAndSettle();
    await tester.pump(delay);
    await tester.pumpAndSettle();
    expect(find.text('Two'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
