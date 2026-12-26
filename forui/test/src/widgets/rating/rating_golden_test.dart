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
        control: const .managed(initial: 2.5, divisions: 2),
        halfIconBuilder: (_, _, _) => const Icon(FLucideIcons.starHalf),
      ),
      'full': const FRating(control: .managed(initial: 5)),
      'custom-icons': FRating(
        control: const .managed(initial: 2, max: 3),
        size: .xl,
        filledIconBuilder: (_, _, _) => const Icon(FLucideIcons.heart),
        emptyIconBuilder: (_, _, _) => const Icon(FLucideIcons.heartOff),
        style: const .delta(spacing: 8),
      ),
      'disabled': const FRating(control: .managed(initial: 2, max: 3), enabled: false),
    };

    for (final MapEntry(key: configuration, value: rating) in ratings.entries) {
      testWidgets('$name $configuration', (tester) async {
        await tester.pumpWidget(TestScaffold(theme: theme, child: rating));
        await expectLater(find.byType(TestScaffold), matchesGoldenFile('rating/$name/$configuration.png'));
      });
    }
  }
}
