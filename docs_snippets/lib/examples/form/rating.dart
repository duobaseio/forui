import 'package:flutter/widgets.dart';

import 'package:auto_route/auto_route.dart';
import 'package:forui/forui.dart';

import 'package:docs_snippets/example.dart';

@RoutePage()
class RatingPage extends Example {
  RatingPage({@queryParam super.theme});

  @override
  Widget example(BuildContext _) => const FRating(value: 3, semanticsLabel: 'Average rating');
}

@RoutePage()
class InteractiveRatingPage extends StatefulExample {
  InteractiveRatingPage({@queryParam super.theme});

  @override
  State<InteractiveRatingPage> createState() => _InteractiveRatingPageState();
}

class _InteractiveRatingPageState extends StatefulExampleState<InteractiveRatingPage> {
  double _value = 2.5;

  @override
  Widget example(BuildContext _) => FRating(
    value: _value,
    halfFilledIcon: const Icon(FLucideIcons.starHalf),
    semanticsLabel: 'Your rating',
    onChange: (value) => setState(() => _value = value),
  );
}
