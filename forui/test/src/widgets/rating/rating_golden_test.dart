@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';

import 'package:flutter_test/flutter_test.dart';

import 'package:forui/forui.dart';

import '../../test_scaffold.dart';

void main() {
  for (final (name, theme) in [('light', FTheme.neutral.light.desktop), ('dark', FTheme.neutral.dark.desktop)]) {
    testWidgets(name, (tester) async {
      await tester.pumpWidget(
        TestScaffold(
          theme: theme,
          child: Column(
            mainAxisSize: .min,
            spacing: 16,
            children: [
              const FRating(),
              const FRating(value: 2.5, halfFilledIcon: Icon(FLucideIcons.starHalf)),
              const FRating(value: 5),
              FRating(
                count: 3,
                value: 2,
                filledIcon: const Icon(FLucideIcons.heart),
                emptyIcon: const Icon(FLucideIcons.heartOff),
                style: .delta(spacing: 8, iconStyle: .delta([.all(const .delta(size: 32))])),
              ),
              const FRating(count: 3, value: 2, enabled: false),
            ],
          ),
        ),
      );

      await expectLater(find.byType(TestScaffold), matchesGoldenFile('rating/$name.png'));
    });
  }
}
