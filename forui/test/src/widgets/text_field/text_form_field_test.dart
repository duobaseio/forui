import 'dart:io';

import 'package:flutter/widgets.dart';

import 'package:flutter_test/flutter_test.dart';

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
              child: FTextFormField(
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

  testWidgets('onChange', (tester) async {
    TextEditingValue? lastValue;

    await tester.pumpWidget(
      TestScaffold.app(
        child: FTextFormField(control: .managed(onChange: (value) => lastValue = value)),
      ),
    );

    await tester.enterText(find.byType(EditableText), 'hello');
    await tester.pumpAndSettle();

    expect(lastValue?.text, 'hello');
  });

  group('form', () {
    for (final (type, field) in [
      (
        'normal',
        (text, controller, autovalidate, validator, saved) => FTextFormField(
          control: .managed(controller: controller, initial: text),
          autovalidateMode: autovalidate ?? .disabled,
          validator: validator,
          onSaved: saved,
        ),
      ),
      (
        'email',
        (text, controller, autovalidate, validator, saved) => FTextFormField.email(
          control: .managed(controller: controller, initial: text),
          autovalidateMode: autovalidate ?? .disabled,
          validator: validator,
          onSaved: saved,
        ),
      ),
      (
        'password',
        (text, controller, autovalidate, validator, saved) => FTextFormField.password(
          control: .managed(controller: controller, initial: text),
          autovalidateMode: autovalidate ?? .disabled,
          validator: validator,
          onSaved: saved,
        ),
      ),
      (
        'multiline',
        (text, controller, autovalidate, validator, saved) => FTextFormField.multiline(
          control: .managed(controller: controller, initial: text),
          autovalidateMode: autovalidate ?? .disabled,
          validator: validator,
          onSaved: saved,
        ),
      ),
    ]) {
      testWidgets('$type - set initial text using initial', (tester) async {
        final key = GlobalKey<FormState>();

        String? initial;
        await tester.pumpWidget(
          TestScaffold.app(
            child: Form(
              key: key,
              child: field(const TextEditingValue(text: 'initial'), null, null, null, (value) => initial = value),
            ),
          ),
        );

        key.currentState!.save();
        await tester.pumpAndSettle(const Duration(seconds: 5));

        expect(initial, 'initial');
      });

      testWidgets('$type - controller provided', (tester) async {
        final key = GlobalKey<FormState>();

        String? initial;
        await tester.pumpWidget(
          TestScaffold.app(
            child: Form(
              key: key,
              child: field(
                null,
                autoDispose(TextEditingController(text: 'initial')),
                null,
                null,
                (value) => initial = value,
              ),
            ),
          ),
        );

        key.currentState!.save();
        await tester.pumpAndSettle(const Duration(seconds: 5));

        expect(initial, 'initial');
      });

      testWidgets('$type - with controller, validator called with correct value', (tester) async {
        await tester.pumpWidget(
          TestScaffold.app(
            child: Form(
              child: field(
                null,
                autoDispose(TextEditingController(text: 'initial')),
                AutovalidateMode.always,
                (value) => value == 'some-value' ? null : 'Invalid value',
                null,
              ),
            ),
          ),
        );

        await tester.enterText(find.byType(EditableText), 'other-value');
        await tester.pumpAndSettle();

        expect(find.text('Invalid value'), findsOneWidget);

        await tester.enterText(find.byType(EditableText), 'some-value');
        await tester.pumpAndSettle();

        expect(find.text('Invalid value'), findsNothing);
      });

      testWidgets('$type - without controller, validator called with correct value', (tester) async {
        await tester.pumpWidget(
          TestScaffold.app(
            child: Form(
              child: field(
                null,
                null,
                AutovalidateMode.always,
                (value) => value == 'some-value' ? null : 'Invalid value',
                null,
              ),
            ),
          ),
        );

        await tester.enterText(find.byType(EditableText), 'other-value');
        await tester.pumpAndSettle();

        expect(find.text('Invalid value'), findsOneWidget);

        await tester.enterText(find.byType(EditableText), 'some-value');
        await tester.pumpAndSettle();

        expect(find.text('Invalid value'), findsNothing);
      });
    }

    testWidgets('reset', (tester) async {
      final key = GlobalKey<FormState>();
      final controller = autoDispose(TextEditingController(text: 'initial'));
      var count = 0;

      await tester.pumpWidget(
        TestScaffold.app(
          child: Form(
            key: key,
            child: FTextFormField(
              control: .managed(controller: controller, onChange: (value) => count++),
            ),
          ),
        ),
      );

      controller.text = 'other';

      key.currentState!.reset();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      expect(count, 2);
    });
  });

  testWidgets('email - localized', (tester) async {
    await tester.pumpWidget(TestScaffold.app(locale: const Locale('zh'), child: const FTextFormField.email()));

    expect(find.text('电子邮件'), findsOneWidget);
  });

  testWidgets('password - localized', (tester) async {
    await tester.pumpWidget(TestScaffold.app(locale: const Locale('zh'), child: FTextFormField.password()));

    expect(find.text('密码'), findsOneWidget);
  });

  testWidgets('updates error when forceErrorText changes', (tester) async {
    await tester.pumpWidget(TestScaffold.app(child: const FTextFormField(forceErrorText: 'Error A')));
    await tester.pumpAndSettle();

    expect(find.text('Error A'), findsOneWidget);
    expect(find.text('Error B'), findsNothing);

    await tester.pumpWidget(TestScaffold.app(child: const FTextFormField(forceErrorText: 'Error B')));
    await tester.pumpAndSettle();

    expect(find.text('Error A'), findsNothing);
    expect(find.text('Error B'), findsOneWidget);
  });

  group('design system', skip: !Platform.isMacOS, () {
    for (final (theme, themeName, sizes) in [
      (
        FTheme.neutral.light.desktop,
        'desktop',
        [
          (FTextFieldSizeVariant.sm, 'sm', FTheme.neutral.light.desktop.style.sizes.field.sm),
          (FTextFieldSizeVariant.md, 'md', FTheme.neutral.light.desktop.style.sizes.field.md),
          (FTextFieldSizeVariant.lg, 'lg', FTheme.neutral.light.desktop.style.sizes.field.lg),
        ],
      ),
      (
        FTheme.neutral.light.touch,
        'touch',
        [
          (FTextFieldSizeVariant.sm, 'sm', FTheme.neutral.light.touch.style.sizes.field.sm),
          (FTextFieldSizeVariant.md, 'md', FTheme.neutral.light.touch.style.sizes.field.md),
          (FTextFieldSizeVariant.lg, 'lg', FTheme.neutral.light.touch.style.sizes.field.lg),
        ],
      ),
    ]) {
      for (final (size, name, height) in sizes) {
        testWidgets('$themeName $name default text form field has consistent height ($height)', (tester) async {
          await tester.pumpWidget(
            TestScaffold.app(
              theme: theme,
              child: FTextFormField(size: size),
            ),
          );

          expect(tester.getSize(find.byType(FTextFormField)).height, closeTo(height, 0.001));
        });

        testWidgets('$themeName $name email text form field has consistent height ($height)', (tester) async {
          await tester.pumpWidget(
            TestScaffold.app(
              theme: theme,
              child: FTextFormField.email(size: size, label: null),
            ),
          );

          expect(tester.getSize(find.byType(FTextFormField)).height, closeTo(height, 0.001));
        });

        testWidgets('$themeName $name password text form field has consistent height ($height)', (tester) async {
          await tester.pumpWidget(
            TestScaffold.app(
              theme: theme,
              child: FTextFormField.password(size: size, label: null, key: const Key('password')),
            ),
          );

          expect(tester.getSize(find.byKey(const Key('password')).first).height, closeTo(height, 0.001));
        });
      }
    }
  });

  testWidgets('forwards focus to label', (tester) async {
    final focus = autoDispose(FocusNode());
    bool focused() => tester
        .widget<FLabel>(find.ancestor(of: find.text('Label'), matching: find.byType(FLabel)))
        .variants
        .contains(FFormFieldVariant.focused);

    await tester.pumpWidget(
      TestScaffold.app(
        child: FTextFormField(focusNode: focus, label: const Text('Label')),
      ),
    );
    expect(focused(), false);

    focus.requestFocus();

    await tester.pumpAndSettle();

    expect(focused(), true);
  });
}
