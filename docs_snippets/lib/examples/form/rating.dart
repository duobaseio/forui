import 'package:flutter/widgets.dart';

import 'package:auto_route/auto_route.dart';
import 'package:forui/forui.dart';

import 'package:docs_snippets/example.dart';

@RoutePage()
class RatingPage extends Example {
  RatingPage({@queryParam super.theme});

  @override
  Widget example(BuildContext _) => const FRating(control: .managed(initial: 2), semanticsLabel: 'Rating');
}

@RoutePage()
class SizesRatingPage extends Example {
  SizesRatingPage({@queryParam super.theme});

  @override
  Widget example(BuildContext _) => const Column(
    mainAxisSize: .min,
    spacing: 12,
    children: [
      FRating(control: .managed(initial: 3), size: .xs),
      FRating(control: .managed(initial: 3), size: .sm),
      FRating(control: .managed(initial: 3)),
      FRating(control: .managed(initial: 3), size: .lg),
      FRating(control: .managed(initial: 3), size: .xl),
    ],
  );
}

@RoutePage()
class DisabledRatingPage extends Example {
  DisabledRatingPage({@queryParam super.theme});

  @override
  Widget example(BuildContext _) => const FRating(control: .managed(initial: 3), enabled: false);
}

@RoutePage()
class ReadOnlyRatingPage extends Example {
  ReadOnlyRatingPage({@queryParam super.theme});

  @override
  Widget example(BuildContext _) => const FRating(control: .managed(initial: 3.7), readOnly: true);
}

@RoutePage()
class ClearableRatingPage extends Example {
  ClearableRatingPage({@queryParam super.theme});

  @override
  Widget example(BuildContext _) => const FRating(control: .managed(initial: 3), clearable: true);
}

@RoutePage()
class MaxRatingPage extends Example {
  MaxRatingPage({@queryParam super.theme});

  @override
  Widget example(BuildContext _) => const FRating(control: .managed(initial: 3, max: 7));
}

@RoutePage()
class DivisionsRatingPage extends Example {
  DivisionsRatingPage({@queryParam super.theme});

  @override
  Widget example(BuildContext _) => const FRating(control: .managed(initial: 3.7, divisions: 10));
}

@RoutePage()
class CustomIconsRatingPage extends Example {
  CustomIconsRatingPage({@queryParam super.theme});

  @override
  Widget example(BuildContext _) => FRating(
    control: const .managed(initial: 2.5, divisions: 2),
    filledIconBuilder: (_, _, _) => const Icon(FLucideIcons.heart),
    emptyIconBuilder: (_, _, _) => const Icon(FLucideIcons.heartOff),
    halfIconBuilder: (_, _, _) => const Icon(FLucideIcons.heartCrack),
  );
}

@RoutePage()
class SentimentRatingPage extends Example {
  SentimentRatingPage({@queryParam super.theme});

  @override
  Widget example(BuildContext _) {
    const icons = [FLucideIcons.angry, FLucideIcons.frown, FLucideIcons.meh, FLucideIcons.smile, FLucideIcons.laugh];
    const labels = ['Very poor', 'Poor', 'Fair', 'Good', 'Excellent'];

    return FRating(
      control: const .managed(initial: 4),
      filledIconBuilder: (_, _, index) => Icon(icons[index]),
      emptyIconBuilder: (_, _, index) => Icon(icons[index]),
      semanticValueFormatterCallback: (value) => value == 0 ? 'Unrated' : labels[value.ceil() - 1],
    );
  }
}
