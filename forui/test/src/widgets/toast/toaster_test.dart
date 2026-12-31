import 'package:flutter/semantics.dart';

import 'package:collection/collection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:forui/forui.dart';
import 'package:forui/src/widgets/toast/animated_toast.dart';
import 'package:forui/src/widgets/toast/toaster.dart';

import '../../test_scaffold.dart';

Widget small(
  String text, [
  String? button,
  FToastAlignment alignment = .bottomRight,
  Duration? duration = const Duration(seconds: 5),
]) => Builder(
  builder: (context) => FButton(
    mainAxisSize: .min,
    onPress: () => showRawFToast(
      alignment: alignment,
      context: context,
      duration: duration,
      builder: (_, _) => Container(
        width: 250,
        height: 143,
        alignment: .center,
        decoration: BoxDecoration(border: .all(), borderRadius: .circular(8), color: Colors.blue),
        child: Text(text),
      ),
    ),
    child: Text(button ?? text),
  ),
);

Widget button([
  FToastAlignment alignment = .bottomRight,
  List<AxisDirection>? swipeToDismiss,
  Duration? duration = const Duration(seconds: 5),
  double dismissThreshold = 0.5,
]) => Builder(
  builder: (context) => FButton(
    mainAxisSize: .min,
    onPress: () {
      for (var i = 1; i <= 3; i++) {
        showRawFToast(
          alignment: alignment,
          swipeToDismiss: swipeToDismiss,
          dismissThreshold: dismissThreshold,
          context: context,
          duration: duration,
          builder: (_, _) => Container(
            width: 250,
            height: 143,
            alignment: .center,
            decoration: BoxDecoration(border: .all(), borderRadius: .circular(8), color: Colors.blue),
            child: Text('$i'),
          ),
        );
      }
    },
    child: const Text('button'),
  ),
);

void main() {
  group('FToasterStyle.inherit', () {
    test('defaults toastAlignment to topCenter on touch', () {
      expect(FTheme.neutral.light.touch.toasterStyle.toastAlignment, FToastAlignment.topCenter);
    });

    test('defaults toastAlignment to bottomEnd on desktop', () {
      expect(FTheme.neutral.light.desktop.toasterStyle.toastAlignment, FToastAlignment.bottomEnd);
    });
  });

  group('default swipeToDismiss', () {
    for (final (FToastAlignment alignment, TextDirection textDirection, List<AxisDirection> expected) in [
      (.topCenter, .ltr, [.up]),
      (.bottomCenter, .ltr, [.down]),
      (.topLeft, .ltr, [.up, .left]),
      (.topRight, .ltr, [.up, .right]),
      (.bottomLeft, .ltr, [.down, .left]),
      (.bottomRight, .ltr, [.down, .right]),
      (.topStart, .ltr, [.up, .left]),
      (.topEnd, .ltr, [.up, .right]),
      (.topStart, .rtl, [.up, .right]),
      (.bottomEnd, .rtl, [.down, .left]),
    ]) {
      testWidgets('$alignment ($textDirection) has $expected swipe to dismiss', (tester) async {
        late BuildContext capturedContext;
        await tester.pumpWidget(
          TestScaffold(
            child: Directionality(
              textDirection: textDirection,
              child: FToaster(
                child: Builder(
                  builder: (context) {
                    capturedContext = context;
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ),
          ),
        );

        final entry = showRawFToast(
          context: capturedContext,
          alignment: alignment,
          builder: (_, _) => const SizedBox(width: 100, height: 50),
        ) as ToasterEntry;

        expect(entry.swipeToDismiss, expected);
      });
    }
  });

  for (final behavior in FToasterExpandBehavior.values) {
    group('$behavior', () {
      testWidgets('auto-close', (tester) async {
        await tester.pumpWidget(
          TestScaffold(
            child: FToaster(
              style: .delta(expandBehavior: behavior),
              child: Center(
                child: Column(mainAxisSize: .min, children: [small('1')]),
              ),
            ),
          ),
        );

        await tester.tap(find.text('1'));
        await tester.pumpAndSettle();

        expect(find.text('1'), findsExactly(2));

        await tester.pumpAndSettle(const Duration(seconds: 5));

        expect(find.text('1'), findsOne);
      });

      testWidgets('does not auto-close', (tester) async {
        await tester.pumpWidget(
          TestScaffold(
            child: FToaster(
              style: .delta(expandBehavior: behavior),
              child: Center(
                child: Column(mainAxisSize: .min, children: [small('1', null, .bottomRight, null)]),
              ),
            ),
          ),
        );

        await tester.tap(find.text('1'));
        await tester.pumpAndSettle();

        expect(find.text('1'), findsExactly(2));

        await tester.pumpAndSettle(const Duration(seconds: 10));

        expect(find.text('1'), findsExactly(2));
      });

      testWidgets('hover stops auto-close', (tester) async {
        await tester.pumpWidget(
          TestScaffold(
            child: FToaster(
              style: .delta(expandBehavior: behavior),
              child: Center(
                child: Column(mainAxisSize: .min, children: [small('1')]),
              ),
            ),
          ),
        );

        await tester.tap(find.text('1'));
        await tester.pumpAndSettle();

        expect(find.text('1'), findsExactly(2));

        final gesture = await tester.createPointerGesture();
        await tester.pump();

        await gesture.moveTo(tester.getCenter(find.text('1').last));
        await tester.pumpAndSettle(const Duration(seconds: 1));
        await tester.pumpAndSettle(const Duration(seconds: 10));

        expect(find.text('1'), findsExactly(2));
      });

      testWidgets('press stops auto-close', (tester) async {
        await tester.pumpWidget(
          TestScaffold(
            child: FToaster(
              style: .delta(expandBehavior: behavior),
              child: Center(
                child: Column(mainAxisSize: .min, children: [small('1'), small('2'), small('3')]),
              ),
            ),
          ),
        );

        await tester.tap(find.text('1'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('2'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('3'));
        await tester.pumpAndSettle();

        expect(find.text('1'), findsExactly(2));
        expect(find.text('2'), findsExactly(2));
        expect(find.text('3'), findsExactly(2));

        await tester.tap(find.text('3').last);
        await tester.pumpAndSettle();
        await tester.pumpAndSettle(const Duration(seconds: 10));

        expect(find.text('1'), findsExactly(2));
        expect(find.text('2'), findsExactly(2));
        expect(find.text('3'), findsExactly(2));
      });
    });
  }

  group('horizontal alignment when expanded', () {
    const widths = {'1': 200.0, '2': 300.0, '3': 250.0};

    for (final (FToastAlignment alignment, double Function(Rect) anchor) in [
      (.topLeft, (rect) => rect.left),
      (.topCenter, (rect) => rect.center.dx),
      (.topRight, (rect) => rect.right),
      (.bottomLeft, (rect) => rect.left),
      (.bottomCenter, (rect) => rect.center.dx),
      (.bottomRight, (rect) => rect.right),
    ]) {
      testWidgets('$alignment - toasts of different widths do not shift', (tester) async {
        late BuildContext context;
        await tester.pumpWidget(
          TestScaffold.app(
            child: FToaster(
              style: const .delta(expandBehavior: .always),
              child: Builder(
                builder: (c) {
                  context = c;
                  return const SizedBox.expand();
                },
              ),
            ),
          ),
        );

        FToasterEntry show(String text) => showRawFToast(
          context: context,
          alignment: alignment,
          duration: null,
          builder: (_, _) => SizedBox(width: widths[text], height: 50, child: Text(text)),
        );

        // This is only accurate when fully expanded as it does not include the transform applied when painting.
        double position(String text) =>
            anchor(tester.getRect(find.ancestor(of: find.text(text), matching: find.byType(SizedBox)).first));

        // Checks every frame as a toast that shifts still ends up at the correct position.
        Future<void> expectAligned(List<String> texts, double expected) async {
          await tester.pump();
          for (var i = 0; i < 60; i++) {
            for (final text in texts) {
              expect(position(text), moreOrLessEquals(expected, epsilon: 0.01), reason: 'toast $text, frame $i');
            }
            await tester.pump(const Duration(milliseconds: 16));
          }
        }

        show('1');
        await tester.pumpAndSettle();
        final expected = position('1');

        final middle = show('2');
        await expectAligned(['1', '2'], expected);

        final front = show('3');
        await expectAligned(['1', '2', '3'], expected);

        middle.dismiss();
        await expectAligned(['1', '3'], expected);

        front.dismiss();
        await expectAligned(['1'], expected);
      });
    }
  });

  testWidgets('press pauses again after all toasts are swiped away while paused', (tester) async {
    await tester.pumpWidget(
      TestScaffold(
        child: FToaster(child: Center(child: small('1', 'button', .bottomCenter))),
      ),
    );

    await tester.tap(find.text('button'));
    await tester.pumpAndSettle();

    // Pause, then swipe away.
    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();
    await tester.timedDrag(find.text('1'), const Offset(0, 200), const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsNothing);

    await tester.tap(find.text('button'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle(const Duration(seconds: 10));

    expect(find.text('1'), findsOne);
  });

  testWidgets('hover over non-first toast prevents auto-dismiss', (tester) async {
    await tester.pumpWidget(
      TestScaffold(
        child: FToaster(
          child: Center(
            child: Column(mainAxisSize: .min, children: [button()]),
          ),
        ),
      ),
    );

    await tester.tap(find.text('button'));
    await tester.pumpAndSettle();

    final gesture = await tester.createPointerGesture();
    await tester.pump();

    await gesture.moveTo(tester.getCenter(find.text('3')));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    await gesture.moveTo(tester.getCenter(find.text('2')));
    await tester.pumpAndSettle(const Duration(seconds: 5));

    expect(find.text('1'), findsOne);
    expect(find.text('2'), findsOne);
    expect(find.text('3'), findsOne);
  });

  group('swipe to dismiss', () {
    const offsets = [
      Offset(-200, 0), // left
      Offset(200, 0), // right
      Offset(0, -100), // up
      Offset(0, 100), // down
    ];

    for (final (direction, offset) in [
      (AxisDirection.left, const Offset(-200, 0)),
      (AxisDirection.right, const Offset(200, 0)),
      (AxisDirection.up, const Offset(0, -100)),
      (AxisDirection.down, const Offset(0, 100)),
    ]) {
      group('$direction', () {
        testWidgets('dismiss', (tester) async {
          await tester.pumpWidget(
            TestScaffold(
              child: FToaster(
                child: Center(
                  child: Column(
                    mainAxisSize: .min,
                    children: [
                      button(.bottomCenter, [direction]),
                    ],
                  ),
                ),
              ),
            ),
          );

          await tester.tap(find.text('button'));
          await tester.pumpAndSettle();

          final gesture = await tester.createPointerGesture();
          await tester.pump();

          await gesture.moveTo(tester.getCenter(find.text('3')));
          await tester.pumpAndSettle(const Duration(seconds: 1));

          await tester.timedDrag(find.text('2'), offset, const Duration(seconds: 1));
          await tester.pumpAndSettle();

          expect(find.text('1'), findsOne);
          expect(find.text('2'), findsNothing);
          expect(find.text('3'), findsOne);
        });

        testWidgets('same direction does not dismiss', (tester) async {
          await tester.pumpWidget(
            TestScaffold(
              child: FToaster(
                child: Center(
                  child: Column(
                    mainAxisSize: .min,
                    children: [
                      button(.bottomCenter, [direction]),
                    ],
                  ),
                ),
              ),
            ),
          );

          await tester.tap(find.text('button'));
          await tester.pumpAndSettle();

          final gesture = await tester.createPointerGesture();
          await tester.pump();

          await gesture.moveTo(tester.getCenter(find.text('3')));
          await tester.pumpAndSettle(const Duration(seconds: 1));

          await tester.timedDrag(find.text('2'), offset * 0.5, const Duration(seconds: 1));
          await tester.pumpAndSettle();

          expect(find.text('1'), findsOne);
          expect(find.text('2'), findsOne);
          expect(find.text('3'), findsOne);
        });

        testWidgets('disabled does not dismiss', (tester) async {
          await tester.pumpWidget(
            TestScaffold(
              child: FToaster(
                child: Center(
                  child: Column(mainAxisSize: .min, children: [button(.bottomCenter, [])]),
                ),
              ),
            ),
          );

          await tester.tap(find.text('button'));
          await tester.pumpAndSettle();

          final gesture = await tester.createPointerGesture();
          await tester.pump();

          await gesture.moveTo(tester.getCenter(find.text('3')));
          await tester.pumpAndSettle(const Duration(seconds: 1));

          await tester.timedDrag(find.text('2'), offset, const Duration(seconds: 1));
          await tester.pumpAndSettle();

          expect(find.text('1'), findsOne);
          expect(find.text('2'), findsOne);
          expect(find.text('3'), findsOne);
        });

        for (final offset in offsets.whereNot((o) => o == offset)) {
          testWidgets('$offset - different direction - does not dismiss', (tester) async {
            await tester.pumpWidget(
              TestScaffold(
                child: FToaster(
                  child: Center(
                    child: Column(
                      mainAxisSize: .min,
                      children: [
                        button(.bottomCenter, [direction]),
                      ],
                    ),
                  ),
                ),
              ),
            );

            await tester.tap(find.text('button'));
            await tester.pumpAndSettle();

            final gesture = await tester.createPointerGesture();
            await tester.pump();

            await gesture.moveTo(tester.getCenter(find.text('3')));
            await tester.pumpAndSettle(const Duration(seconds: 1));

            await tester.timedDrag(find.text('2'), offset, const Duration(seconds: 1));
            await tester.pumpAndSettle();

            expect(find.text('1'), findsOne);
            expect(find.text('2'), findsOne);
            expect(find.text('3'), findsOne);
          });
        }
      });
    }

    for (final (directions, offset) in [
      (const [AxisDirection.left, AxisDirection.right], const Offset(-200, 0)),
      (const [AxisDirection.left, AxisDirection.right], const Offset(200, 0)),
      (const [AxisDirection.right, AxisDirection.left], const Offset(-200, 0)),
      (const [AxisDirection.right, AxisDirection.left], const Offset(200, 0)),
      (const [AxisDirection.up, AxisDirection.down], const Offset(0, -100)),
      (const [AxisDirection.up, AxisDirection.down], const Offset(0, 100)),
      (const [AxisDirection.down, AxisDirection.up], const Offset(0, -100)),
      (const [AxisDirection.down, AxisDirection.up], const Offset(0, 100)),
    ]) {
      testWidgets('$directions with $offset - both directions on same axis - dismisses', (tester) async {
        await tester.pumpWidget(
          TestScaffold(
            child: FToaster(
              child: Center(
                child: Column(mainAxisSize: .min, children: [button(.bottomCenter, directions)]),
              ),
            ),
          ),
        );

        await tester.tap(find.text('button'));
        await tester.pumpAndSettle();

        final gesture = await tester.createPointerGesture();
        await tester.pump();

        await gesture.moveTo(tester.getCenter(find.text('3')));
        await tester.pumpAndSettle(const Duration(seconds: 1));

        await tester.timedDrag(find.text('2'), offset, const Duration(seconds: 1));
        await tester.pumpAndSettle();

        expect(find.text('1'), findsOne);
        expect(find.text('2'), findsNothing);
        expect(find.text('3'), findsOne);
      });
    }

    for (final (threshold, offset, dismissed) in [
      (0.3, const Offset(-100, 0), true),
      (0.8, const Offset(-100, 0), false),
      (0.3, const Offset(0, -70), true),
      (0.8, const Offset(0, -70), false),
    ]) {
      testWidgets('dismissThreshold $threshold with $offset - ${dismissed ? 'dismisses' : 'does not dismiss'}', (
        tester,
      ) async {
        final direction = offset.dx == 0 ? AxisDirection.up : AxisDirection.left;

        await tester.pumpWidget(
          TestScaffold(
            child: FToaster(
              child: Center(
                child: Column(
                  mainAxisSize: .min,
                  children: [
                    button(.bottomCenter, [direction], const Duration(seconds: 5), threshold),
                  ],
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('button'));
        await tester.pumpAndSettle();

        final gesture = await tester.createPointerGesture();
        await tester.pump();

        await gesture.moveTo(tester.getCenter(find.text('3')));
        await tester.pumpAndSettle(const Duration(seconds: 1));

        await tester.timedDrag(find.text('2'), offset, const Duration(seconds: 1));
        await tester.pumpAndSettle();

        expect(find.text('2'), dismissed ? findsNothing : findsOne);
      });
    }
  });

  testWidgets('SelectableText inside toast has Overlay ancestor', (tester) async {
    // FToaster is placed in MaterialApp.builder (above the Navigator's Overlay) to replicate the typical app setup.
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: FLocalizations.localizationsDelegates,
        supportedLocales: FLocalizations.supportedLocales,
        builder: (context, child) => FTheme(
          data: FTheme.neutral.light.touch,
          child: FToaster(child: child!),
        ),
        home: Builder(
          builder: (context) => Center(
            child: FButton(
              mainAxisSize: .min,
              onPress: () => showRawFToast(
                alignment: .bottomRight,
                context: context,
                duration: null,
                builder: (_, _) => const SizedBox(width: 250, child: SelectableText('selectable')),
              ),
              child: const Text('show'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('show'));
    await tester.pumpAndSettle();

    expect(find.text('selectable'), findsOne);

    await tester.longPress(find.text('selectable'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('FToasterEntry.dismiss before first build removes the toast without error', (tester) async {
    late BuildContext toasterContext;
    await tester.pumpWidget(
      TestScaffold(
        child: FToaster(
          child: Builder(
            builder: (context) {
              toasterContext = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );

    showFToast(context: toasterContext, title: const Text('1')).dismiss();
    await tester.pump();

    expect(tester.takeException(), null);

    await tester.pumpAndSettle();
    expect(find.text('1'), findsNothing);
  });

  testWidgets('FToasterEntry.dismiss before entrance animation starts removes the toast without error', (tester) async {
    late BuildContext toasterContext;
    await tester.pumpWidget(
      TestScaffold(
        child: FToaster(
          child: Builder(
            builder: (context) {
              toasterContext = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );

    final entry = showFToast(context: toasterContext, title: const Text('1'));
    await tester.pump();
    entry.dismiss();

    expect(tester.takeException(), null);

    await tester.pumpAndSettle();
    expect(find.text('1'), findsNothing);
  });

  group('accessibility', () {
    SemanticsNode liveRegionNode(WidgetTester tester, [String text = '1']) {
      var node = tester.getSemantics(find.text(text).last);
      while (!node.getSemanticsData().flagsCollection.isLiveRegion) {
        node = node.parent!;
      }
      return node;
    }

    testWidgets('toast is a live region with a dismiss action', (tester) async {
      final semantics = tester.ensureSemantics();

      await tester.pumpWidget(
        TestScaffold(
          child: FToaster(
            child: Center(
              child: Column(mainAxisSize: .min, children: [small('1', null, .bottomRight, null)]),
            ),
          ),
        ),
      );

      await tester.tap(find.text('1'));
      await tester.pumpAndSettle();

      expect(find.text('1'), findsExactly(2));

      final data = liveRegionNode(tester).getSemanticsData();
      expect(data.flagsCollection.isLiveRegion, true);
      expect(data.hasAction(SemanticsAction.dismiss), true);

      semantics.dispose();
    });

    testWidgets('skips the entrance animation when accessible navigation is enabled', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        accessibleNavigation: true,
      );
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

      await tester.pumpWidget(
        TestScaffold(
          child: FToaster(
            child: Center(
              child: Column(mainAxisSize: .min, children: [small('1')]),
            ),
          ),
        ),
      );

      await tester.tap(find.text('1'));
      await tester.pump(); // Single frame, no settle: entrance is snapped, not mid-animation.

      expect(find.text('1'), findsExactly(2));
      expect(
        tester
            .widget<FractionalTranslation>(
              find.ancestor(of: find.text('1').last, matching: find.byType(FractionalTranslation)).first,
            )
            .translation,
        Offset.zero,
      );
      expect(
        tester.widget<Opacity>(find.ancestor(of: find.text('1').last, matching: find.byType(Opacity)).first).opacity,
        1.0,
      );

      await tester.pumpAndSettle();
    });

    testWidgets('dismiss action removes the toast instantly when accessible navigation is enabled', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        accessibleNavigation: true,
      );
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final semantics = tester.ensureSemantics();

      await tester.pumpWidget(
        TestScaffold(
          child: FToaster(
            child: Center(
              child: Column(mainAxisSize: .min, children: [small('1')]),
            ),
          ),
        ),
      );

      await tester.tap(find.text('1'));
      await tester.pumpAndSettle();
      expect(find.text('1'), findsExactly(2));

      final node = liveRegionNode(tester);
      node.owner!.performAction(node.id, SemanticsAction.dismiss);
      await tester.pump(); // Flush the deferred snap microtask.
      await tester.pump(); // Apply the resulting removal (still quicker than a reverse animation).

      expect(find.text('1'), findsOne);

      semantics.dispose();
    });

    testWidgets('auto-dismisses when accessible navigation is enabled', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        accessibleNavigation: true,
      );
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

      await tester.pumpWidget(
        TestScaffold(
          child: FToaster(
            child: Center(
              child: Column(mainAxisSize: .min, children: [small('1')]),
            ),
          ),
        ),
      );

      await tester.tap(find.text('1'));
      await tester.pumpAndSettle();
      expect(find.text('1'), findsExactly(2));

      await tester.pump(const Duration(seconds: 6)); // Past the 5s default.
      await tester.pumpAndSettle();

      expect(find.text('1'), findsOne);
    });

    testWidgets('auto-dismisses when accessible navigation is enabled while shown', (tester) async {
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

      await tester.pumpWidget(
        TestScaffold(
          child: FToaster(
            child: Center(
              child: Column(mainAxisSize: .min, children: [small('1')]),
            ),
          ),
        ),
      );

      await tester.tap(find.text('1'));
      await tester.pumpAndSettle();
      expect(find.text('1'), findsExactly(2));

      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        accessibleNavigation: true,
      );
      await tester.pump();

      await tester.pump(const Duration(seconds: 6)); // Past the 5s default.
      await tester.pumpAndSettle();

      expect(find.text('1'), findsOne);
    });

    testWidgets('does not auto-dismiss when duration is null and accessible navigation is enabled', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        accessibleNavigation: true,
      );
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

      await tester.pumpWidget(
        TestScaffold(
          child: FToaster(
            child: Center(
              child: Column(mainAxisSize: .min, children: [small('1', null, .bottomRight, null)]),
            ),
          ),
        ),
      );

      await tester.tap(find.text('1'));
      await tester.pumpAndSettle();
      expect(find.text('1'), findsExactly(2));

      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();

      expect(find.text('1'), findsExactly(2));
    });

    testWidgets('FToasterEntry.dismiss removes the toast without error when accessible navigation is enabled', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        accessibleNavigation: true,
      );
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

      late BuildContext toasterContext;
      await tester.pumpWidget(
        TestScaffold(
          child: FToaster(
            child: Builder(
              builder: (context) {
                toasterContext = context;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      final entry = showFToast(context: toasterContext, title: const Text('1'));
      await tester.pumpAndSettle();
      expect(find.text('1'), findsOne);

      // Dismissing via the notifier (close button / programmatic) must not dispose it mid-notification.
      entry.dismiss();
      await tester.pumpAndSettle();

      expect(find.text('1'), findsNothing);
    });

    testWidgets('swipe to dismiss calls onDismiss once when accessible navigation is enabled', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        accessibleNavigation: true,
      );
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

      late BuildContext toasterContext;
      await tester.pumpWidget(
        TestScaffold(
          child: FToaster(
            child: Builder(
              builder: (context) {
                toasterContext = context;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      var dismissed = 0;
      showRawFToast(
        context: toasterContext,
        alignment: .bottomCenter,
        onDismiss: () => dismissed++,
        builder: (_, _) => const SizedBox(width: 250, height: 143, child: Text('1')),
      );
      await tester.pumpAndSettle();

      await tester.timedDrag(find.text('1'), const Offset(0, 200), const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(tester.takeException(), null);
      expect(find.text('1'), findsNothing);
      expect(dismissed, 1);
    });
  });

  group('scope liveness', () {
    testWidgets('toast restyles when the theme changes while shown', (tester) async {
      Widget app(FThemeData theme) => TestScaffold.app(
        theme: theme,
        child: FToaster(
          child: Builder(
            builder: (context) => FButton(
              onPress: () => showFToast(context: context, title: const Text('toast'), duration: null),
              child: const Text('button'),
            ),
          ),
        ),
      );

      FToastStyle resolved(FThemeData theme) =>
          theme.toasterStyle.toastStyles.resolve({FToastVariant.primary, FPlatformVariant.android});

      await tester.pumpWidget(app(FTheme.neutral.light.touch));
      await tester.tap(find.text('button'));
      await tester.pumpAndSettle();

      expect(
        tester.widget<AnimatedToast>(find.byType(AnimatedToast)).style.decoration,
        resolved(FTheme.neutral.light.touch).decoration,
      );

      await tester.pumpWidget(app(FTheme.neutral.dark.touch));
      await tester.pumpAndSettle();

      expect(
        tester.widget<AnimatedToast>(find.byType(AnimatedToast)).style.decoration,
        resolved(FTheme.neutral.dark.touch).decoration,
      );
    });
  });
}
