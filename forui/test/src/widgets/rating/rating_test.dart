import 'dart:ui' show SemanticsAction;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:flutter_test/flutter_test.dart';

import 'package:forui/forui.dart';

import '../../test_scaffold.dart';

void main() {
  testWidgets('previews half steps and reports hover changes', (tester) async {
    final changes = <double>[];
    final hovering = <bool>[];
    await tester.pumpWidget(
      TestScaffold.app(
        child: FRating(
          value: 1,
          halfFilledIcon: const Icon(FLucideIcons.starHalf, size: 34),
          onChange: changes.add,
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
    expect(tester.getRect(find.byType(IndexedStack).at(2)), rect);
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
            value: 1.5,
            focusNode: focus,
            autofocus: true,
            halfFilledIcon: const Icon(FLucideIcons.starHalf),
            onChange: changes.add,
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
      child: FRating(value: 2, enabled: enabled, onChange: changes.add),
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
          value: 3,
          halfFilledIcon: const Icon(FLucideIcons.starHalf),
          onChange: changes.add,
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
