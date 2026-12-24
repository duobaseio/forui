import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:forui/forui.dart';

import '../test_scaffold.dart';

void main() {
  group('FLocalizations', () {
    testWidgets('no localization provided', (tester) async {
      await tester.pumpWidget(
        TestScaffold(
          child: Builder(
            builder: (context) {
              final localizations = FLocalizations.of(context);
              expect(localizations, null);
              return const Placeholder();
            },
          ),
        ),
      );
    });

    testWidgets('correct localization', (tester) async {
      await tester.pumpWidget(
        TestScaffold.app(
          locale: const Locale('de'),
          child: Builder(
            builder: (context) {
              final localizations = FLocalizations.of(context) ?? FDefaultLocalizations();
              expect(localizations.localeName, 'de');
              return const Placeholder();
            },
          ),
        ),
      );

      await expectLater(tester.takeException(), null);
    });

    testWidgets('ar locale', (tester) async {
      await tester.pumpWidget(
        TestScaffold.app(
          locale: const Locale('ar'),
          child: Builder(
            builder: (context) {
              final localizations = FLocalizations.of(context) ?? FDefaultLocalizations();
              expect(localizations.barrierOnTapHint('بطاقة'), 'إغلاق "بطاقة"');
              expect(localizations.paginationPreviousSemanticsLabel, 'الصفحة السابقة');
              expect(localizations.paginationNextSemanticsLabel, 'الصفحة التالية');
              expect(localizations.selectNoResults, 'لا توجد نتائج مطابقة.');
              expect(localizations.textFieldClearButtonSemanticsLabel, 'مسح');
              expect(localizations.selectResults(1), 'نتيجة واحدة متوفرة');
              expect(localizations.selectResults(2), 'نتيجتان متوفرتان');
              expect(localizations.selectResults(3), '3 نتائج متوفرة');
              expect(localizations.selectResults(11), '11 نتيجة متوفرة');
              return const Placeholder();
            },
          ),
        ),
      );

      await expectLater(tester.takeException(), null);
    });
  });

  group('FDateTimeLocalizations', () {
    group('firstDayOfWeek', () {
      test('default implementation', () => expect(FDefaultLocalizations().firstDayOfWeek, 7));

      testWidgets('monday', (tester) async {
        await tester.pumpWidget(
          TestScaffold.app(
            locale: const Locale('de'),
            child: Builder(
              builder: (context) {
                final localizations = FLocalizations.of(context) ?? FDefaultLocalizations();
                expect(localizations.firstDayOfWeek, 1);
                return const Placeholder();
              },
            ),
          ),
        );

        await expectLater(tester.takeException(), null);
      });

      testWidgets('sunday', (tester) async {
        await tester.pumpWidget(
          TestScaffold.app(
            locale: const Locale('en'),
            child: Builder(
              builder: (context) {
                final localizations = FLocalizations.of(context) ?? FDefaultLocalizations();
                expect(localizations.firstDayOfWeek, 7);
                return const Placeholder();
              },
            ),
          ),
        );

        await expectLater(tester.takeException(), null);
      });
    });

    group('shortWeekdays', () {
      test('default implementation', () {
        expect(FDefaultLocalizations().shortWeekDays, ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']);
      });

      testWidgets('de locale', (tester) async {
        await tester.pumpWidget(
          TestScaffold.app(
            locale: const Locale('de'),
            child: Builder(
              builder: (context) {
                final localizations = FLocalizations.of(context) ?? FDefaultLocalizations();
                expect(localizations.shortWeekDays, ['So.', 'Mo.', 'Di.', 'Mi.', 'Do.', 'Fr.', 'Sa.']);
                return const Placeholder();
              },
            ),
          ),
        );

        await expectLater(tester.takeException(), null);
      });
    });

    group('narrowWeekDays', () {
      test('default implementation', () {
        expect(FDefaultLocalizations().narrowWeekDays, ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa']);
      });

      testWidgets('de locale', (tester) async {
        await tester.pumpWidget(
          TestScaffold.app(
            locale: const Locale('de'),
            child: Builder(
              builder: (context) {
                final localizations = FLocalizations.of(context) ?? FDefaultLocalizations();
                expect(localizations.narrowWeekDays, ['S', 'M', 'D', 'M', 'D', 'F', 'S']);
                return const Placeholder();
              },
            ),
          ),
        );

        await expectLater(tester.takeException(), null);
      });

      testWidgets('en_SG locale', (tester) async {
        await tester.pumpWidget(
          TestScaffold.app(
            locale: const Locale('en', 'SG'),
            child: Builder(
              builder: (context) {
                final localizations = FLocalizations.of(context) ?? FDefaultLocalizations();
                expect(localizations.narrowWeekDays, ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa']);
                return const Placeholder();
              },
            ),
          ),
        );

        await expectLater(tester.takeException(), null);
      });
    });
  });
}
