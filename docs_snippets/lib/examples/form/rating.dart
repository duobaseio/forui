import 'package:flutter/widgets.dart';

import 'package:auto_route/auto_route.dart';
import 'package:forui/forui.dart';

import 'package:docs_snippets/example.dart';
import 'package:docs_snippets/main.dart';

@RoutePage()
class RatingPage extends Example {
  RatingPage({@queryParam super.theme});

  @override
  Widget example(BuildContext _) => const FRating(defaultValue: 2, semanticsLabel: 'Rating');
}

@RoutePage()
class DecimalRatingPage extends Example {
  DecimalRatingPage({@queryParam super.theme});

  @override
  Widget example(BuildContext _) => const FRating(value: 3.7, readOnly: true, semanticsLabel: 'Average rating');
}

@RoutePage()
@Options(include: [_RatingValue])
class ValueRatingPage extends Example {
  ValueRatingPage({@queryParam super.theme});

  @override
  Widget example(BuildContext _) =>
      const _RatingValue(value: 4.5, rating: FRating(value: 4.5, readOnly: true, semanticsLabel: 'Average rating'));
}

@RoutePage()
@Options(include: [_RatingValue])
class InteractiveRatingPage extends StatefulExample {
  InteractiveRatingPage({@queryParam super.theme});

  @override
  State<InteractiveRatingPage> createState() => _InteractiveRatingPageState();
}

class _InteractiveRatingPageState extends StatefulExampleState<InteractiveRatingPage> {
  double _value = 0;

  @override
  Widget example(BuildContext _) => _RatingValue(
    value: _value,
    rating: FRating(value: _value, semanticsLabel: 'Your rating', onChange: (value) => setState(() => _value = value)),
  );
}

@RoutePage()
class RatingOptionsPage extends Example {
  RatingOptionsPage({@queryParam super.theme});

  @override
  Widget example(BuildContext _) => const Column(
    mainAxisSize: .min,
    crossAxisAlignment: .start,
    spacing: 12,
    children: [
      FRating(defaultValue: 2, size: 14, semanticsLabel: 'Small rating'),
      FRating(defaultValue: 3, size: 20, count: 7, color: Color(0xFF15AABF), semanticsLabel: 'Seven-star rating'),
      FRating(defaultValue: 4, size: 32, highlightSelectedOnly: true, semanticsLabel: 'Selected star only'),
    ],
  );
}

@RoutePage()
class ClearRatingPage extends Example {
  ClearRatingPage({@queryParam super.theme});

  @override
  Widget example(BuildContext _) => const FRating(defaultValue: 3, allowClear: true, semanticsLabel: 'Your rating');
}

@RoutePage()
class FractionalRatingPage extends Example {
  FractionalRatingPage({@queryParam super.theme});

  @override
  Widget example(BuildContext _) => const Column(
    mainAxisSize: .min,
    spacing: 12,
    children: [
      FRating(defaultValue: 1.5, fractions: 2, semanticsLabel: 'Half-step rating'),
      FRating(defaultValue: 7 / 3, fractions: 3, semanticsLabel: 'Third-step rating'),
      FRating(defaultValue: 3.75, fractions: 4, semanticsLabel: 'Quarter-step rating'),
    ],
  );
}

@RoutePage()
class RatingSymbolsPage extends Example {
  RatingSymbolsPage({@queryParam super.theme});

  @override
  Widget example(BuildContext _) {
    const symbols = [FLucideIcons.angry, FLucideIcons.frown, FLucideIcons.meh, FLucideIcons.smile, FLucideIcons.laugh];
    const labels = ['Very poor', 'Poor', 'Fair', 'Good', 'Excellent'];

    return Column(
      mainAxisSize: .min,
      spacing: 16,
      children: [
        const FRating(
          defaultValue: 3,
          emptyIcon: Icon(FLucideIcons.sun),
          filledIcon: Icon(FLucideIcons.moon),
          semanticsLabel: 'Moon rating',
        ),
        FRating(
          defaultValue: 4,
          size: 24,
          highlightSelectedOnly: true,
          emptyIconBuilder: (position) => Icon(symbols[position - 1]),
          filledIconBuilder: (position) => Icon(symbols[position - 1]),
          getSymbolLabel: (value) => value == 0 ? 'Unrated' : labels[value.toInt() - 1],
          semanticsLabel: 'Satisfaction',
        ),
      ],
    );
  }
}

@RoutePage()
class RatingFormPage extends StatefulExample {
  RatingFormPage({@queryParam super.theme});

  @override
  State<RatingFormPage> createState() => _RatingFormPageState();
}

class _RatingFormPageState extends StatefulExampleState<RatingFormPage> {
  final _form = GlobalKey<FormState>();
  double? _saved;

  @override
  Widget example(BuildContext _) => Form(
    key: _form,
    child: Column(
      mainAxisSize: .min,
      spacing: 12,
      children: [
        FormField<double>(
          initialValue: 0,
          onSaved: (value) => setState(() => _saved = value),
          builder: (field) => FRating(value: field.value, semanticsLabel: 'Your rating', onChange: field.didChange),
        ),
        Row(
          mainAxisSize: .min,
          spacing: 8,
          children: [
            FButton(onPress: () => _form.currentState!.save(), child: const Text('Save')),
            FButton(variant: .outline, onPress: () => _form.currentState!.reset(), child: const Text('Reset')),
          ],
        ),
        if (_saved case final saved?) Text('Saved rating: ${saved.toStringAsFixed(1)}'),
      ],
    ),
  );
}

class const _RatingValue({required final double value, required final FRating rating}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Row(
      mainAxisSize: .min,
      spacing: 10,
      children: [
        rating,
        ExcludeSemantics(
          child: Text(
            value.toStringAsFixed(1),
            style: theme.typography.body.sm.copyWith(color: theme.colors.mutedForeground),
          ),
        ),
      ],
    );
  }
}
