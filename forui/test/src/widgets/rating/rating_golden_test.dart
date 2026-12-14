@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';

import 'package:flutter_test/flutter_test.dart';

import 'package:forui/forui.dart';

import '../../test_scaffold.dart';

void main() {
  for (final (name, theme) in [('light', FTheme.neutral.light.desktop), ('dark', FTheme.neutral.dark.desktop)]) {
    final ratings = {
      'empty': const FRating(),
      'fractional': FRating(
        control: const .lifted(value: 2.5),
        halfFilledIconBuilder: (_, _, _) => const Icon(FLucideIcons.starHalf),
      ),
      'full': const FRating(control: .lifted(value: 5)),
      'custom-icons': FRating(
        count: 3,
        control: const .lifted(value: 2),
        size: .xl,
        filledIconBuilder: (_, _, _) => const Icon(FLucideIcons.heart),
        emptyIconBuilder: (_, _, _) => const Icon(FLucideIcons.heartOff),
        style: const .delta(spacing: 8),
      ),
      'disabled': const FRating(count: 3, control: .lifted(value: 2), enabled: false),
    };

    for (final MapEntry(key: configuration, value: rating) in ratings.entries) {
      testWidgets('$name $configuration', (tester) async {
        await tester.pumpWidget(TestScaffold(theme: theme, child: rating));
        await expectLater(find.byType(TestScaffold), matchesGoldenFile('rating/$name/$configuration.png'));
      });
    }
  }
}
