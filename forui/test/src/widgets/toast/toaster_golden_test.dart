@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:forui/forui.dart';

import '../../test_scaffold.dart';

Widget small(String text, [FToastAlignment alignment = .bottomRight]) => Builder(
  builder: (context) => FButton(
    mainAxisSize: .min,
    onPress: () => showRawFToast(
      alignment: alignment,
      context: context,
      builder: (_, _) => Container(
        width: 250,
        height: 143,
        alignment: .center,
        decoration: BoxDecoration(border: .all(), borderRadius: .circular(8), color: Colors.blue),
        child: Text(text),
      ),
    ),
    child: Text(text),
  ),
);

Widget big(String text, [FToastAlignment alignment = .bottomRight]) => Builder(
  builder: (context) => FButton(
    mainAxisSize: .min,
    onPress: () => showRawFToast(
      alignment: alignment,
      context: context,
      builder: (_, _) => Container(
        width: 312,
        height: 201,
        alignment: .center,
        decoration: BoxDecoration(border: .all(), borderRadius: .circular(8), color: Colors.red),
        child: Text(text),
      ),
    ),
    child: Text(text),
  ),
);

Widget closeable(String text, [FToastAlignment alignment = .bottomRight]) => Builder(
  builder: (context) => FButton(
    mainAxisSize: .min,
    onPress: () => showRawFToast(
      alignment: alignment,
      context: context,
      builder: (_, entry) => GestureDetector(
        onTap: () => entry.dismiss(),
        child: Container(
          width: 312,
          height: 201,
          alignment: .center,
          decoration: BoxDecoration(border: .all(), borderRadius: .circular(8), color: Colors.red),
          child: const Text('close'),
        ),
      ),
    ),
    child: Text(text),
  ),
);

void main() {
  testWidgets('blue screen', (tester) async {
    await tester.pumpWidget(
      TestScaffold.blue(
        child: FToaster(
          style: TestScaffold.blueScreen.toasterStyle,
          child: Builder(
            builder: (context) => FButton(
              style: TestScaffold.blueScreen.buttonStyles.base.base,
              onPress: () => showRawFToast(
                context: context,
                builder: (_, _) => Container(color: TestScaffold.blueScreen.colors.foreground, width: 100, height: 100),
              ),
              child: const Text('blue'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('blue'));
    await tester.pumpAndSettle();

    await expectBlueScreen();
  });

  for (final (name, alignment) in [
    ('topStart', FToastAlignment.topStart),
    ('topEnd', FToastAlignment.topEnd),
    ('topLeft', FToastAlignment.topLeft),
    ('topRight', FToastAlignment.topRight),
    ('topCenter', FToastAlignment.topCenter),
    ('bottomStart', FToastAlignment.bottomStart),
    ('bottomEnd', FToastAlignment.bottomEnd),
    ('bottomLeft', FToastAlignment.bottomLeft),
    ('bottomRight', FToastAlignment.bottomRight),
    ('bottomCenter', FToastAlignment.bottomCenter),
    ('custom', FToastAlignment(const Alignment(-0.5, -0.5), 1)),
  ]) {
    group('collapsed - $name', () {
      testWidgets('simple', (tester) async {
        await tester.pumpWidget(
          TestScaffold(
            child: FToaster(
              child: Center(
                child: Column(
                  mainAxisSize: .min,
                  children: [small('1', alignment), small('2', alignment), small('3', alignment)],
                ),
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

        await expectLater(find.byType(TestScaffold), matchesGoldenFile('toast/collapsed/simple-$name.png'));
      });

      testWidgets('big middle', (tester) async {
        await tester.pumpWidget(
          TestScaffold(
            child: FToaster(
              child: Center(
                child: Column(
                  mainAxisSize: .min,
                  children: [small('1', alignment), big('2', alignment), small('3', alignment)],
                ),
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

        await expectLater(find.byType(TestScaffold), matchesGoldenFile('toast/collapsed/big-middle-$name.png'));
      });

      testWidgets('big front', (tester) async {
        await tester.pumpWidget(
          TestScaffold(
            child: FToaster(
              child: Center(
                child: Column(
                  mainAxisSize: .min,
                  children: [small('1', alignment), small('2', alignment), big('3', alignment)],
                ),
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

        await expectLater(find.byType(TestScaffold), matchesGoldenFile('toast/collapsed/big-front-$name.png'));
      });
    });

    group('expanded - $name', () {
      testWidgets('simple', (tester) async {
        await tester.pumpWidget(
          TestScaffold(
            child: FToaster(
              child: Center(
                child: Column(
                  mainAxisSize: .min,
                  children: [small('1', alignment), small('2', alignment), small('3', alignment)],
                ),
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

        await tester.tap(find.text('3').last);
        await tester.pumpAndSettle(const Duration(seconds: 1));

        await expectLater(find.byType(TestScaffold), matchesGoldenFile('toast/expanded/simple-$name.png'));
      });

      testWidgets('big middle', (tester) async {
        await tester.pumpWidget(
          TestScaffold(
            child: FToaster(
              child: Center(
                child: Column(
                  mainAxisSize: .min,
                  children: [small('1', alignment), big('2', alignment), small('3', alignment)],
                ),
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

        await tester.tap(find.text('3').last);
        await tester.pumpAndSettle(const Duration(seconds: 1));

        await expectLater(find.byType(TestScaffold), matchesGoldenFile('toast/expanded/big-middle-$name.png'));
      });

      testWidgets('big front', (tester) async {
        await tester.pumpWidget(
          TestScaffold(
            child: FToaster(
              child: Center(
                child: Column(
                  mainAxisSize: .min,
                  children: [small('1', alignment), small('2', alignment), big('3', alignment)],
                ),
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

        await tester.tap(find.text('3').last);
        await tester.pumpAndSettle(const Duration(seconds: 1));

        await expectLater(find.byType(TestScaffold), matchesGoldenFile('toast/expanded/big-front-$name.png'));
      });
    });
  }

  testWidgets('limit to max', (tester) async {
    await tester.pumpWidget(
      TestScaffold(
        child: FToaster(
          child: Center(
            child: Column(mainAxisSize: .min, children: [small('1'), small('2'), big('3'), small('4')]),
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
    await tester.tap(find.text('4'));
    await tester.pumpAndSettle();

    await expectLater(find.byType(TestScaffold), matchesGoldenFile('toast/limit.png'));
  });

  testWidgets('close', (tester) async {
    await tester.pumpWidget(
      TestScaffold(
        child: FToaster(
          child: Center(
            child: Column(mainAxisSize: .min, children: [small('1'), small('2'), closeable('3')]),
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
    expect(find.text('close'), findsOne);

    await tester.tap(find.text('close'));
    await tester.pumpAndSettle();

    await expectLater(find.byType(TestScaffold), matchesGoldenFile('toast/close.png'));
  });

  group('behavior', () {
    group('always', () {
      testWidgets('hovered', (tester) async {
        await tester.pumpWidget(
          TestScaffold(
            child: FToaster(
              style: const .delta(expandBehavior: .always),
              child: Center(
                child: Column(mainAxisSize: .min, children: [small('1'), small('2'), big('3')]),
              ),
            ),
          ),
        );

        await tester.tap(find.text('1'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('2'));
        await tester.pumpAndSettle();

        await expectLater(find.byType(TestScaffold), matchesGoldenFile('toast/always.png'));
      });

      testWidgets('hovered', (tester) async {
        await tester.pumpWidget(
          TestScaffold(
            child: FToaster(
              style: const .delta(expandBehavior: .always),
              child: Center(
                child: Column(mainAxisSize: .min, children: [small('1'), small('2'), big('3')]),
              ),
            ),
          ),
        );

        await tester.tap(find.text('1'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('2'));
        await tester.pumpAndSettle();

        final gesture = await tester.createPointerGesture();
        await tester.pump();

        await gesture.moveTo(tester.getCenter(find.text('3').last));
        await tester.pumpAndSettle(const Duration(seconds: 1));

        await expectLater(find.byType(TestScaffold), matchesGoldenFile('toast/always-hovered.png'));
      });

      testWidgets('pressed', (tester) async {
        await tester.pumpWidget(
          TestScaffold(
            child: FToaster(
              style: const .delta(expandBehavior: .disabled),
              child: Center(
                child: Column(mainAxisSize: .min, children: [small('1'), small('2'), big('3')]),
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

        await tester.tap(find.text('3').last);
        await tester.pumpAndSettle(const Duration(seconds: 1));

        await expectLater(find.byType(TestScaffold), matchesGoldenFile('toast/always-pressed.png'));
      });
    });

    group('hover or press', () {
      testWidgets('hover & press', (tester) async {
        await tester.pumpWidget(
          TestScaffold(
            child: FToaster(
              child: Center(
                child: Column(mainAxisSize: .min, children: [small('1'), small('2'), big('3')]),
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

        final gesture = await tester.createPointerGesture();
        await tester.pump();

        await gesture.moveTo(tester.getCenter(find.text('3').last));
        await tester.pumpAndSettle(const Duration(seconds: 1));

        await tester.tap(find.text('3').last, kind: .mouse);
        await tester.pumpAndSettle(const Duration(seconds: 1));
        await expectLater(find.byType(TestScaffold), matchesGoldenFile('toast/hover-press.png'));
      });

      testWidgets('press', (tester) async {
        await tester.pumpWidget(
          TestScaffold(
            child: FToaster(
              child: Center(
                child: Column(mainAxisSize: .min, children: [small('1'), small('2'), big('3')]),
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

        await tester.tap(find.text('3').last);
        await tester.pumpAndSettle(const Duration(seconds: 1));
        await expectLater(find.byType(TestScaffold), matchesGoldenFile('toast/press-expands.png'));

        await tester.tap(find.text('3').last);
        await tester.pumpAndSettle(const Duration(seconds: 1));
        await expectLater(find.byType(TestScaffold), matchesGoldenFile('toast/press-collapses.png'));
      });

      testWidgets('mouse drag outside does not collapse toaster', (tester) async {
        await tester.pumpWidget(
          TestScaffold(
            child: FToaster(
              child: Center(
                child: Column(mainAxisSize: .min, children: [small('1'), small('2'), big('3')]),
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

        final gesture = await tester.createPointerGesture();
        await gesture.moveTo(tester.getCenter(find.text('3').last));
        await tester.pumpAndSettle(const Duration(seconds: 1));

        await tester.drag(find.text('2').last, const Offset(200, 0), kind: .mouse);
        await tester.pumpAndSettle(const Duration(seconds: 1));
        await expectLater(find.byType(TestScaffold), matchesGoldenFile('toast/mouse-swipe-dismiss.png'));
      });

      testWidgets('touch drag outside does not collapse toaster', (tester) async {
        await tester.pumpWidget(
          TestScaffold(
            child: FToaster(
              child: Center(
                child: Column(mainAxisSize: .min, children: [small('1'), small('2'), big('3')]),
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

        await tester.tap(find.text('3').last);
        await tester.pumpAndSettle(const Duration(seconds: 1));

        await tester.timedDrag(find.text('2').last, const Offset(200, 0), const Duration(seconds: 1));
        await tester.pumpAndSettle(const Duration(seconds: 1));
        await expectLater(find.byType(TestScaffold), matchesGoldenFile('toast/touch-swipe-dismiss.png'));
      });

      testWidgets('touch expanded state does not persist', (tester) async {
        await tester.pumpWidget(
          TestScaffold(
            child: FToaster(
              child: Center(
                child: Column(mainAxisSize: .min, children: [small('1'), small('2')]),
              ),
            ),
          ),
        );

        await tester.tap(find.text('1'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('2'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('2').last);
        await tester.pumpAndSettle();

        await tester.timedDrag(find.text('1').last, const Offset(200, 0), const Duration(seconds: 1));
        await tester.pumpAndSettle(const Duration(seconds: 1));

        await tester.timedDrag(find.text('2').last, const Offset(200, 0), const Duration(seconds: 1));
        await tester.pumpAndSettle(const Duration(seconds: 1));

        await tester.tap(find.text('1'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('2'));
        await tester.pumpAndSettle();

        await expectLater(find.byType(TestScaffold), matchesGoldenFile('toast/touch-expanded-cleared.png'));
      });
    });

    group('disabled', () {
      testWidgets('expand disabled - hover', (tester) async {
        await tester.pumpWidget(
          TestScaffold(
            child: FToaster(
              style: const .delta(expandBehavior: .disabled),
              child: Center(
                child: Column(mainAxisSize: .min, children: [small('1'), small('2'), big('3')]),
              ),
            ),
          ),
        );

        await tester.tap(find.text('1'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('2'));
        await tester.pumpAndSettle();

        final gesture = await tester.createPointerGesture();
        await tester.pump();

        await gesture.moveTo(tester.getCenter(find.text('3').last));
        await tester.pumpAndSettle(const Duration(seconds: 1));

        await expectLater(find.byType(TestScaffold), matchesGoldenFile('toast/disabled-hovered.png'));
      });

      testWidgets('expand disabled - pressed', (tester) async {
        await tester.pumpWidget(
          TestScaffold(
            child: FToaster(
              style: const .delta(expandBehavior: .disabled),
              child: Center(
                child: Column(mainAxisSize: .min, children: [small('1'), small('2'), big('3')]),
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

        await tester.tap(find.text('3').last);
        await tester.pumpAndSettle(const Duration(seconds: 1));

        await expectLater(find.byType(TestScaffold), matchesGoldenFile('toast/disabled-pressed.png'));
      });
    });
  });

  // Toasts of different widths should keep their horizontal alignment as others are added. Only the entrances of the
  // second and third toasts are recorded, two rows each.
  group('expanded with different widths', () {
    for (final (name, alignment) in [
      ('bottomCenter', FToastAlignment.bottomCenter),
      ('bottomRight', FToastAlignment.bottomRight),
    ]) {
      testWidgets('$name motion', (tester) async {
        final sheet = autoDispose(AnimationSheetBuilder(frameSize: const Size(400, 600)));

        Widget build() => TestScaffold(
          child: FToaster(
            style: const .delta(expandBehavior: .always),
            child: Align(
              alignment: .topCenter,
              child: Row(
                mainAxisSize: .min,
                children: [small('1', alignment), big('2', alignment), small('3', alignment)],
              ),
            ),
          ),
        );

        await tester.pumpWidget(sheet.record(build(), recording: false));
        await tester.tap(find.text('1'));
        await tester.pumpAndSettle();

        for (final text in ['2', '3']) {
          await tester.tap(find.text(text));
          await tester.pump(); // Insert the toast and start the entrance.
          await tester.pumpFrames(sheet.record(build()), const Duration(milliseconds: 300));
          await tester.pumpWidget(sheet.record(build(), recording: false));
          await tester.pumpAndSettle();
        }

        await expectLater(sheet.collate(9), matchesGoldenFile('toast/different-widths-motion-$name.png'));

        // Unmount the toaster to cancel the toasts' pending auto-dismiss timers.
        await tester.pumpWidget(TestScaffold(child: const SizedBox()));
      });
    }
  });

  group('accessibility', () {
    for (final (name, features) in [
      ('full', const FakeAccessibilityFeatures()),
      ('reduced', const FakeAccessibilityFeatures(reduceMotion: true)),
      ('disabled', const FakeAccessibilityFeatures(disableAnimations: true)),
    ]) {
      testWidgets('$name motion', (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue = features;
        addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

        final sheet = autoDispose(AnimationSheetBuilder(frameSize: const Size(300, 240)));

        Widget build() => TestScaffold(
          child: FToaster(child: Center(child: small('1'))),
        );

        await tester.pumpWidget(sheet.record(build(), recording: false));
        await tester.tap(find.text('1'));
        await tester.pump(); // Insert the toast and start the entrance.
        await tester.pumpFrames(sheet.record(build()), const Duration(milliseconds: 300));

        await expectLater(sheet.collate(5), matchesGoldenFile('toast/motion-$name.png'));

        // Unmount the toaster to cancel the toast's pending auto-dismiss timer.
        await tester.pumpWidget(TestScaffold(child: const SizedBox()));
      });
    }

    // The stack fans open over time under full motion, and snaps open instantly under reduced and disabled motion.
    for (final (name, features) in [
      ('full', const FakeAccessibilityFeatures()),
      ('reduced', const FakeAccessibilityFeatures(reduceMotion: true)),
      ('disabled', const FakeAccessibilityFeatures(disableAnimations: true)),
    ]) {
      testWidgets('$name motion expand', (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue = features;
        addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

        final sheet = autoDispose(AnimationSheetBuilder(frameSize: const Size(300, 460)));

        Widget build() => TestScaffold(
          child: FToaster(
            child: Center(
              child: Column(mainAxisSize: .min, children: [small('1'), small('2'), small('3')]),
            ),
          ),
        );

        await tester.pumpWidget(sheet.record(build(), recording: false));
        await tester.tap(find.text('1'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('2'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('3'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('3').last); // Press the front toast to expand the stack.
        await tester.pump(); // Start the expand.
        await tester.pumpFrames(sheet.record(build()), const Duration(milliseconds: 300));

        await expectLater(sheet.collate(5), matchesGoldenFile('toast/expand-motion-$name.png'));

        // Unmount the toaster to cancel the toasts' pending auto-dismiss timers.
        await tester.pumpWidget(TestScaffold(child: const SizedBox()));
      });
    }
  });
}
