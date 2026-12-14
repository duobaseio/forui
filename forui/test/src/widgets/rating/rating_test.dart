import 'dart:ui' show SemanticsAction;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:flutter_test/flutter_test.dart';

import 'package:forui/forui.dart';

import '../../test_scaffold.dart';

void main() {
  testWidgets('switches external controllers and releases listeners', (tester) async {
    final first = ValueNotifier<double>(1);
    final second = ValueNotifier<double>(2);
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    final changes = <double>[];
    Widget app(ValueNotifier<double> controller) => TestScaffold.app(
      child: FRating(
        control: .managed(controller: controller, onChange: changes.add),
      ),
    );

    await tester.pumpWidget(app(first));
    first.value = 5;
    await tester.pump();
    expect(tester.widget<IndexedStack>(find.byType(IndexedStack).last).index, 1);

    await tester.pumpWidget(app(second));
    first.value = 3;
    await tester.tapAt(tester.getCenter(find.byType(IndexedStack).at(3)));
    await tester.pumpAndSettle();
    expect(second.value, 4);
    await tester.pumpWidget(const SizedBox());
    second.value = 1;
    expect(changes, [5, 4]);
  });

  testWidgets('a custom half icon leaves the default selection step unchanged', (tester) async {
    final changes = <double>[];
    await tester.pumpWidget(
      TestScaffold.app(
        child: FRating(
          control: .managed(onChange: changes.add),
          halfFilledIconBuilder: (_, _, _) => const Icon(FLucideIcons.starHalf),
        ),
      ),
    );
    final rect = tester.getRect(find.byType(IndexedStack).first);
    await tester.tapAt(rect.centerLeft + const Offset(2, 0));
    await tester.pumpAndSettle();
    expect(changes, [1]);
  });

  testWidgets('uses a percentage of the range for keyboard and accessibility actions', (tester) async {
    final changes = <double>[];
    await tester.pumpWidget(
      TestScaffold.app(
        child: FRating(
          control: .managed(initial: 2, step: 0.5, stepPercentage: 0.25, onChange: changes.add),
          count: 8,
          semanticsLabel: 'Rating',
          autofocus: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    final node = tester.getSemantics(find.bySemanticsLabel('Rating'));
    node.owner!.performAction(node.id, SemanticsAction.decrease);
    expect(changes, [4, 2]);
  });

  testWidgets('resolves icon size and colors from the theme', (tester) async {
    final theme = FTheme.neutral.light.desktop;
    await tester.pumpWidget(
      TestScaffold.app(
        theme: theme,
        child: const FRating(control: .lifted(value: 1), size: .xl),
      ),
    );

    final first = tester.widget<IndexedStack>(find.byType(IndexedStack).first);
    final empty = first.children[0] as IconTheme;
    final filled = first.children[1] as IconTheme;
    expect(empty.data.color, theme.colors.mutedForeground);
    expect(filled.data.color, theme.colors.primary);
    expect(empty.data.size, theme.typography.body.xl.fontSize);
    expect(filled.data.size, theme.typography.body.xl.fontSize);
  });

  testWidgets('manages fractional selection and clears a repeated selection', (tester) async {
    final changes = <double>[];
    final previews = <double?>[];
    await tester.pumpWidget(
      TestScaffold.app(
        child: FRating(
          control: .managed(initial: 1.5, step: 0.25, onChange: changes.add),
          clearable: true,
          onPreviewChange: previews.add,
        ),
      ),
    );

    final second = find.byType(IndexedStack).at(1);
    final rect = tester.getRect(second);
    final point = Offset(rect.left + rect.width * 0.6, rect.center.dy);
    final mouse = await tester.createPointerGesture();
    await mouse.moveTo(point);
    await tester.pumpAndSettle();
    expect(previews, [1.75]);

    await tester.tapAt(point);
    await tester.pumpAndSettle();
    expect(changes, [1.75]);
    expect(previews, [1.75, null]);
    await tester.tapAt(point);
    await tester.pumpAndSettle();
    expect(changes, [1.75, 0]);
    expect(tester.widgetList<IndexedStack>(find.byType(IndexedStack)).map((item) => item.index), [0, 0, 0, 0, 0]);
  });

  testWidgets('builds custom icons and ignores input when read-only', (tester) async {
    final changes = <double>[];
    await tester.pumpWidget(
      TestScaffold.app(
        child: FRating(
          control: .lifted(value: 3, onChange: changes.add),
          count: 4,
          readOnly: true,
          emptyIconBuilder: (_, _, position) => Text('Empty $position'),
          filledIconBuilder: (_, _, position) => Text('Filled $position'),
        ),
      ),
    );

    final items = tester.widgetList<IndexedStack>(find.byType(IndexedStack)).toList();
    expect(items.map((item) => item.index), [1, 1, 1, 0]);
    expect((items[2].children[1] as IconTheme).child, isA<Text>().having((text) => text.data, 'data', 'Filled 3'));
    await tester.tapAt(tester.getCenter(find.byType(IndexedStack).last));
    expect(changes, isEmpty);
  });

  testWidgets('uses fractional keyboard steps and custom semantics labels', (tester) async {
    final changes = <double>[];
    await tester.pumpWidget(
      TestScaffold.app(
        child: FRating(
          control: .managed(initial: 7 / 3, step: 1 / 3, onChange: changes.add),
          autofocus: true,
          semanticsLabel: 'Rating',
          semanticValueFormatterCallback: (value) => '${value.toStringAsFixed(2)} stars',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSemantics(find.bySemanticsLabel('Rating')), isSemantics(value: '2.33 stars'));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    expect(changes, [closeTo(8 / 3, 1e-12), closeTo(7 / 3, 1e-12)]);
  });

  testWidgets('shows the focus outline after keyboard traversal', (tester) async {
    final manager = FocusManager.instance;
    final strategy = manager.highlightStrategy;
    manager.highlightStrategy = .alwaysTraditional;
    addTearDown(() => manager.highlightStrategy = strategy);

    final changes = <double>[];
    await tester.pumpWidget(
      TestScaffold.app(
        child: FRating(control: .managed(onChange: changes.add)),
      ),
    );
    final outline = find.descendant(of: find.byType(FRating), matching: find.byType(FFocusedOutline));

    await tester.tapAt(tester.getCenter(find.byType(IndexedStack).last));
    await tester.pumpAndSettle();
    expect(changes, [5]);
    expect(tester.widget<FFocusedOutline>(outline).focused, isFalse);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(tester.widget<FFocusedOutline>(outline).focused, isTrue);
  });

  testWidgets('fills fractional values from the leading edge', (tester) async {
    for (final (direction, value, left, right) in [
      (TextDirection.ltr, 1.2, 0.0, 4.0),
      (TextDirection.rtl, 1.7, 6.0, 20.0),
    ]) {
      await tester.pumpWidget(
        TestScaffold.app(
          child: Directionality(
            textDirection: direction,
            child: FRating(control: .lifted(value: value), count: 3),
          ),
        ),
      );

      final items = tester.widgetList<IndexedStack>(find.byType(IndexedStack)).toList();
      expect(items.map((item) => item.index), [1, 2, 0]);
      final partial = items[1].children[2] as Stack;
      final empty = (partial.children.first as ClipRect).clipper!.getClip(const Size(20, 20));
      final filled = (partial.children.last as ClipRect).clipper!.getClip(const Size(20, 20));
      expect(empty.left, closeTo(direction == .rtl ? 0 : right, 0.001));
      expect(empty.right, closeTo(direction == .rtl ? left : 20, 0.001));
      expect(filled.left, closeTo(left, 0.001));
      expect(filled.right, closeTo(right, 0.001));
    }
  });

  testWidgets('previews half steps and reports hover changes', (tester) async {
    final changes = <double>[];
    final hovering = <bool>[];
    await tester.pumpWidget(
      TestScaffold.app(
        child: FRating(
          control: .lifted(value: 1, step: 0.5, onChange: changes.add),
          halfFilledIconBuilder: (_, _, _) => const Icon(FLucideIcons.starHalf, size: 34),
          onHoverChange: hovering.add,
        ),
      ),
    );

    List<int?> icons() => tester.widgetList<IndexedStack>(find.byType(IndexedStack)).map((item) => item.index).toList();
    final rect = tester.getRect(find.byType(IndexedStack).at(2));
    final mouse = await tester.createPointerGesture();

    await mouse.moveTo(rect.centerLeft + const Offset(2, 0));
    await tester.pumpAndSettle();
    expect(icons(), [1, 1, 2, 0, 0]);
    expect(tester.getSize(find.byType(IndexedStack).at(2)), rect.size);
    expect(hovering, [true]);
    expect(changes, isEmpty);

    await mouse.moveTo(rect.centerRight - const Offset(2, 0));
    await tester.pumpAndSettle();
    expect(icons(), [1, 1, 1, 0, 0]);

    await mouse.moveTo(.zero);
    await tester.pumpAndSettle();
    expect(icons(), [1, 0, 0, 0, 0]);
    expect(hovering, [true, false]);

    await tester.tapAt(rect.centerLeft + const Offset(2, 0));
    await tester.tapAt(rect.centerRight - const Offset(2, 0));
    await tester.pumpAndSettle();
    expect(changes, [2.5, 3]);
    expect(icons(), [1, 0, 0, 0, 0]);
  });

  testWidgets('follows right-to-left direction for half steps and horizontal arrow keys', (tester) async {
    final changes = <double>[];
    final focus = autoDispose(FocusNode());
    await tester.pumpWidget(
      TestScaffold.app(
        child: Directionality(
          textDirection: .rtl,
          child: FRating(
            control: .lifted(value: 1.5, step: 0.5, onChange: changes.add),
            focusNode: focus,
            autofocus: true,
            halfFilledIconBuilder: (_, _, _) => const Icon(FLucideIcons.starHalf),
          ),
        ),
      ),
    );

    final rect = tester.getRect(find.byType(IndexedStack).first);
    await tester.tapAt(rect.centerRight - const Offset(2, 0));
    await tester.tapAt(rect.centerLeft + const Offset(2, 0));
    await tester.pumpAndSettle();
    expect(focus.hasPrimaryFocus, true);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    expect(changes, [0.5, 1, 2, 1, 0, 5]);
  });

  testWidgets('clears preview and blocks input when disabled', (tester) async {
    final changes = <double>[];
    Widget app({required bool enabled}) => TestScaffold.app(
      child: FRating(
        control: .lifted(value: 2, onChange: changes.add),
        enabled: enabled,
      ),
    );

    await tester.pumpWidget(app(enabled: true));
    final last = find.byType(IndexedStack).last;
    final position = tester.getCenter(last);
    final mouse = await tester.createPointerGesture();
    await mouse.moveTo(position);
    await tester.pumpAndSettle();
    expect(tester.widget<IndexedStack>(last).index, 1);

    await tester.pumpWidget(app(enabled: false));
    await tester.tapAt(position);
    await tester.pumpWidget(app(enabled: true));
    expect(tester.widget<IndexedStack>(last).index, 0);
    expect(changes, isEmpty);
  });

  testWidgets('exposes the committed value and semantic adjustment steps', (tester) async {
    final changes = <double>[];
    await tester.pumpWidget(
      TestScaffold.app(
        child: FRating(
          semanticsLabel: 'Rating',
          count: 3,
          control: .lifted(value: 3, step: 0.5, onChange: changes.add),
          halfFilledIconBuilder: (_, _, _) => const Icon(FLucideIcons.starHalf),
        ),
      ),
    );

    final node = tester.getSemantics(find.bySemanticsLabel('Rating'));
    expect(
      node,
      isSemantics(
        label: 'Rating',
        value: '3.0 / 3',
        decreasedValue: '2.5 / 3',
        hasIncreaseAction: false,
        hasDecreaseAction: true,
        hasEnabledState: true,
        isEnabled: true,
        isSlider: true,
      ),
    );
    node.owner!.performAction(node.id, SemanticsAction.decrease);
    expect(changes, [2.5]);
  });
}
