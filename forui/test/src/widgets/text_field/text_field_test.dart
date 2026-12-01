import 'dart:io';

import 'package:flutter/semantics.dart';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:forui/forui.dart';

import '../../test_scaffold.dart';

void main() {
  group('lifted', () {
    testWidgets('lifted', (tester) async {
      var value = const TextEditingValue(text: 'initial');
      late StateSetter setState;

      await tester.pumpWidget(
        TestScaffold.app(
          child: StatefulBuilder(
            builder: (context, set) {
              setState = set;
              return FTextField(
                control: .lifted(value: value, onChange: (v) => set(() => value = v)),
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
  });

  group('managed', () {
    testWidgets('onChange called', (tester) async {
      TextEditingValue? lastValue;

      await tester.pumpWidget(
        TestScaffold.app(
          child: FTextField(control: .managed(onChange: (value) => lastValue = value)),
        ),
      );

      await tester.enterText(find.byType(EditableText), 'hello');
      await tester.pumpAndSettle();

      expect(lastValue?.text, 'hello');
    });
  });

  group('embedding', () {
    testWidgets('embedded in CupertinoApp', (tester) async {
      await tester.pumpWidget(CupertinoApp(home: TestScaffold(child: const FTextField())));

      expect(tester.takeException(), null);
    });

    testWidgets('embedded in MaterialApp', (tester) async {
      await tester.pumpWidget(MaterialApp(home: TestScaffold(child: const FTextField())));

      expect(tester.takeException(), null);
    });

    testWidgets('not embedded in any App', (tester) async {
      await tester.pumpWidget(TestScaffold(child: const FTextField()));

      expect(tester.takeException(), null);
    });

    testWidgets('non-English Locale', (tester) async {
      await tester.pumpWidget(
        Localizations(
          locale: const Locale('fr', 'FR'),
          delegates: const [
            DefaultMaterialLocalizations.delegate,
            DefaultCupertinoLocalizations.delegate,
            DefaultWidgetsLocalizations.delegate,
          ],
          child: TestScaffold(theme: FTheme.neutral.light.touch, child: const FTextField()),
        ),
      );

      expect(tester.takeException(), null);
    });
  });

  group('clearable', () {
    testWidgets('no icon when clearable return false', (tester) async {
      await tester.pumpWidget(
        TestScaffold.app(
          theme: FTheme.neutral.light.touch,
          child: FTextField(clearable: (_) => false),
        ),
      );

      expect(find.bySemanticsLabel('Clear'), findsNothing);
    });

    testWidgets('no icon when disabled', (tester) async {
      await tester.pumpWidget(
        TestScaffold.app(
          theme: FTheme.neutral.light.touch,
          child: FTextField(enabled: false, clearable: (_) => true),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Clear'), findsNothing);
    });

    testWidgets('suffix & no icon when disabled', (tester) async {
      await tester.pumpWidget(
        TestScaffold.app(
          theme: FTheme.neutral.light.touch,
          child: FTextField(enabled: false, clearable: (_) => true, suffixBuilder: (_, _, _) => const SizedBox()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Clear'), findsNothing);
    });

    testWidgets('clears text-field', (tester) async {
      await tester.pumpWidget(
        TestScaffold.app(
          theme: FTheme.neutral.light.touch,
          child: FTextField(
            control: const .managed(initial: TextEditingValue(text: 'Testing')),
            clearable: (value) => value.text.isNotEmpty,
          ),
        ),
      );

      expect(find.text('Testing'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Clear'));
      await tester.pumpAndSettle();

      expect(find.text('Testing'), findsNothing);
    });

    testWidgets('shows clear icon when controller text changes while focused', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        TestScaffold.app(
          theme: FTheme.neutral.light.touch,
          child: FTextField(
            control: .managed(controller: controller),
            clearable: (value) => value.text.isNotEmpty,
          ),
        ),
      );

      // Focus the field first
      await tester.tap(find.byType(EditableText));
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Clear'), findsNothing);

      // Programmatically set text while already focused
      controller.text = 'hello';
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Clear'), findsOneWidget);
    });

    testWidgets('suffix & clears text-field', (tester) async {
      await tester.pumpWidget(
        TestScaffold.app(
          theme: FTheme.neutral.light.touch,
          child: FTextField(
            control: const .managed(initial: TextEditingValue(text: 'Testing')),
            clearable: (value) => value.text.isNotEmpty,
            suffixBuilder: (_, _, _) => const SizedBox(),
          ),
        ),
      );

      expect(find.text('Testing'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Clear'));
      await tester.pumpAndSettle();

      expect(find.text('Testing'), findsNothing);
    });
  });

  testWidgets('email - localized', (tester) async {
    await tester.pumpWidget(TestScaffold.app(locale: const Locale('zh'), child: const FTextField.email()));

    expect(find.text('电子邮件'), findsOneWidget);
  });

  testWidgets('password - localized', (tester) async {
    await tester.pumpWidget(TestScaffold.app(locale: const Locale('zh'), child: FTextField.password()));

    expect(find.text('密码'), findsOneWidget);
  });

  group('obscureText', () {
    testWidgets('disables contextual alternates', (tester) async {
      await tester.pumpWidget(TestScaffold.app(child: const FTextField(obscureText: true)));

      final style = tester.widget<EditableText>(find.byType(EditableText)).style;
      expect(style.fontFeatures, contains(const FontFeature.disable('calt')));
    });

    testWidgets('preserves other font features', (tester) async {
      await tester.pumpWidget(
        TestScaffold.app(
          child: FTextField(
            obscureText: true,
            style: .delta(
              contentTextStyle: .delta([
                .all(const .delta(fontFeatures: [FontFeature.tabularFigures(), FontFeature.enable('calt')])),
              ]),
            ),
          ),
        ),
      );

      final style = tester.widget<EditableText>(find.byType(EditableText)).style;
      expect(style.fontFeatures, [const FontFeature.disable('calt'), const FontFeature.tabularFigures()]);
    });

    testWidgets('does not modify font features when not obscured', (tester) async {
      await tester.pumpWidget(TestScaffold.app(child: const FTextField()));

      final style = tester.widget<EditableText>(find.byType(EditableText)).style;
      expect(style.fontFeatures, isNot(contains(const FontFeature.disable('calt'))));
    });
  });

  testWidgets('expands', (tester) async {
    await tester.pumpWidget(TestScaffold.app(child: const FTextField(maxLines: null, expands: true)));

    expect(tester.takeException(), null);
  });

  testWidgets('error does not cause overlay to fail', (tester) async {
    await tester.pumpWidget(
      TestScaffold.app(
        child: FTextField(
          builder: (_, _, _, child) => FPopover(
            control: const .managed(initial: true),
            popoverBuilder: (_, _) => Container(height: 100, width: 100, color: Colors.blue),
            child: child,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      TestScaffold.app(
        child: FTextField(
          error: Container(height: 100, width: 100, color: Colors.red),
          builder: (_, _, _, child) => FPopover(
            control: const .managed(initial: true),
            popoverBuilder: (_, _) => Container(height: 100, width: 100, color: Colors.blue),
            child: child,
          ),
        ),
      ),
    );

    expect(tester.takeException(), null);
  });

  testWidgets('updates error when error changes', (tester) async {
    await tester.pumpWidget(TestScaffold.app(child: const FTextField(error: Text('Error A'))));
    await tester.pumpAndSettle();

    expect(find.text('Error A'), findsOneWidget);
    expect(find.text('Error B'), findsNothing);

    await tester.pumpWidget(TestScaffold.app(child: const FTextField(error: Text('Error B'))));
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
        testWidgets('$themeName $name default text field has consistent height ($height)', (tester) async {
          await tester.pumpWidget(
            TestScaffold.app(
              theme: theme,
              child: FTextField(size: size),
            ),
          );

          expect(tester.getSize(find.byType(FTextField)).height, closeTo(height, 0.001));
        });

        testWidgets('$themeName $name email text field has consistent height ($height)', (tester) async {
          await tester.pumpWidget(
            TestScaffold.app(
              theme: theme,
              child: FTextField.email(size: size, label: null),
            ),
          );

          expect(tester.getSize(find.byType(FTextField)).height, closeTo(height, 0.001));
        });

        testWidgets('$themeName $name password text field has consistent height ($height)', (tester) async {
          await tester.pumpWidget(
            TestScaffold.app(
              theme: theme,
              child: FTextField.password(size: size, label: null, key: const Key('password')),
            ),
          );

          expect(tester.getSize(find.byKey(const Key('password'))).height, closeTo(height, 0.001));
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
        child: FTextField(focusNode: focus, label: const Text('Label')),
      ),
    );
    expect(focused(), false);

    focus.requestFocus();

    await tester.pumpAndSettle();

    expect(focused(), true);
  });

  group('accessibility', () {
    testWidgets('merges label, description and error into the text field node', (tester) async {
      final semantics = tester.ensureSemantics();

      await tester.pumpWidget(
        TestScaffold.app(
          child: FTextField(
            label: const Text('Email'),
            description: const Text('Work email'),
            error: const Text('Invalid'),
            clearable: (_) => true,
            control: const .managed(initial: TextEditingValue(text: 'abc')),
            prefixBuilder: (_, _, _) => const Text('@', semanticsLabel: 'at'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Work email'), findsNothing);
      expect(find.bySemanticsLabel('Invalid'), findsNothing);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Email')),
        isSemantics(
          label: 'Email',
          hint: 'Work email\nInvalid',
          value: 'abc',
          isTextField: true,
          validationResult: SemanticsValidationResult.invalid,
        ),
      );
      // Affixes stay separate so they remain independently focusable.
      expect(tester.getSemantics(find.bySemanticsLabel('at')), isSemantics(label: 'at', isTextField: false));
      expect(tester.getSemantics(find.bySemanticsLabel('Clear')), isSemantics(label: 'Clear', isButton: true));

      semantics.dispose();
    });
  });
}
