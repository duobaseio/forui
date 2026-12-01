import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:forui/forui.dart';

import '../../test_scaffold.dart';

void main() {
  testWidgets('lifted', (tester) async {
    var value = const TextEditingValue(text: 'initial');
    late StateSetter setState;

    await tester.pumpWidget(
      TestScaffold.app(
        child: StatefulBuilder(
          builder: (context, set) {
            setState = set;
            return Form(
              child: FTextFormField.password(
                control: .lifted(value: value, onChange: (v) => set(() => value = v)),
              ),
            );
          },
        ),
      ),
    );

    expect(find.text('initial'), findsOneWidget);

    await tester.enterText(find.byType(EditableText), 'typed');
    await tester.pumpAndSettle();
    expect(value.text, 'typed');
    expect(find.text('typed'), findsOneWidget);

    // The field is focused and the external value has no selection.
    setState(() => value = const TextEditingValue(text: 'external'));
    await tester.pumpAndSettle();
    expect(find.text('external'), findsOneWidget);
  });

  testWidgets('hide', (tester) async {
    await tester.pumpWidget(
      TestScaffold.app(child: FTextFormField.password(obscureTextControl: const .managed(initial: false))),
    );

    expect(find.bySemanticsLabel('Hide password'), findsOne);
    expect(find.byIcon(FLucideIcons.eyeClosed), findsOne);

    expect(tester.widget<EditableText>(find.byType(EditableText)).obscureText, false);

    await tester.tap(find.byIcon(FLucideIcons.eyeClosed));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.bySemanticsLabel('Show password'), findsOne);
    expect(find.byIcon(FLucideIcons.eye), findsOne);
    expect(find.bySemanticsLabel('Hide password'), findsNothing);
    expect(find.byIcon(FLucideIcons.eyeClosed), findsNothing);

    expect(tester.widget<EditableText>(find.byType(EditableText)).obscureText, true);
  });

  testWidgets('multiple fields', (tester) async {
    final controller = autoDispose(ValueNotifier(true));

    await tester.pumpWidget(
      TestScaffold.app(
        child: Column(
          children: [
            FTextFormField.password(obscureTextControl: .managed(controller: controller)),
            FTextFormField.password(obscureTextControl: .managed(controller: controller), suffixBuilder: null),
          ],
        ),
      ),
    );

    var fields = tester.widgetList<EditableText>(find.byType(EditableText)).toList();
    expect(fields[0].obscureText, true);
    expect(fields[1].obscureText, true);

    expect(find.byIcon(FLucideIcons.eye), findsOneWidget);

    controller.value = false;
    await tester.pumpAndSettle();

    fields = tester.widgetList<EditableText>(find.byType(EditableText)).toList();
    expect(fields[0].obscureText, false);
    expect(fields[1].obscureText, false);
  });

  testWidgets('lifted obscureTextControl', (tester) async {
    var value = true;
    bool? received;

    Widget buildWidget() => TestScaffold.app(
      child: FTextFormField.password(
        obscureTextControl: .lifted(value: value, onChange: (v) => received = v),
      ),
    );

    await tester.pumpWidget(buildWidget());

    expect(tester.widget<EditableText>(find.byType(EditableText)).obscureText, true);

    await tester.tap(find.byIcon(FLucideIcons.eye));
    await tester.pumpAndSettle();
    expect(received, false);

    value = false;
    await tester.pumpWidget(buildWidget());
    await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(find.byType(EditableText)).obscureText, false);
  });

  testWidgets('custom suffix disables toggle', (tester) async {
    await tester.pumpWidget(
      TestScaffold.app(child: FTextFormField.password(suffixBuilder: (_, _, _, _) => const Icon(Icons.lock))),
    );

    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Show password'), findsNothing);
    expect(find.bySemanticsLabel('Hide password'), findsNothing);
    expect(find.byIcon(FLucideIcons.eye), findsNothing);
    expect(find.byIcon(FLucideIcons.eyeClosed), findsNothing);
    expect(find.byIcon(Icons.lock), findsOneWidget);

    expect(tester.widget<EditableText>(find.byType(EditableText)).obscureText, true);
  });

  testWidgets('reset preserves obscured state', (tester) async {
    final key = GlobalKey<FormState>();

    await tester.pumpWidget(
      TestScaffold.app(
        child: Form(
          key: key,
          child: FTextFormField.password(
            control: const .managed(initial: TextEditingValue(text: 'initial')),
            obscureTextControl: const .managed(initial: false),
          ),
        ),
      ),
    );

    var field = tester.widget<EditableText>(find.byType(EditableText));
    expect(find.bySemanticsLabel('Hide password'), findsOneWidget);
    expect(field.obscureText, false);
    expect(field.controller.text, 'initial');

    await tester.enterText(find.byType(EditableText), 'changed');
    await tester.tap(find.bySemanticsLabel('Hide password'));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    field = tester.widget<EditableText>(find.byType(EditableText));
    expect(find.bySemanticsLabel('Show password'), findsOneWidget);
    expect(field.obscureText, true);
    expect(field.controller.text, 'changed');

    key.currentState!.reset();
    await tester.pumpAndSettle();

    field = tester.widget<EditableText>(find.byType(EditableText));
    expect(find.bySemanticsLabel('Show password'), findsOneWidget);
    expect(field.obscureText, true);
    expect(field.controller.text, 'initial');
  });
}
