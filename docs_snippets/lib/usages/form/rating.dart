// ignore_for_file: avoid_redundant_argument_values

import 'package:flutter/widgets.dart';

import 'package:forui/forui.dart';

final rating = FRating(
  // {@category "Control"}
  control: const .managed(),
  // {@endcategory}
  // {@category "Accessibility"}
  autofocus: false,
  focusNode: null,
  onFocusChange: (focused) {},
  semanticsLabel: 'Your rating',
  semanticValueFormatterCallback: (value) => '$value stars',
  // {@endcategory}
  // {@category "Core"}
  enabled: true,
  readOnly: false,
  clearable: true,
  size: .lg,
  onHoverChange: (hovered) {},
  onPreviewChange: (rating) {},
  style: const .delta(spacing: 8),
  filledIconBuilder: FRating.defaultFilledIconBuilder,
  emptyIconBuilder: FRating.defaultEmptyIconBuilder,
  halfIconBuilder: (context, style, index) => const Icon(FLucideIcons.starHalf),
  // {@endcategory}
);

// {@category "Control" "`.lifted()`"}
/// Externally controls the rating's value.
final FRatingControl lifted = .lifted(value: 2.5, onChange: (value) {}, max: 5, divisions: 2);

// {@category "Control" "`.managed()` with internal controller"}
/// Manages the rating's value internally.
final FRatingControl internal = .managed(initial: 2.5, max: 5, divisions: 2, onChange: (value) {});

// {@category "Control" "`.managed()` with external controller"}
/// Uses an external `FRatingController` to control the rating's value.
final FRatingControl external = .managed(
  // For demonstration purposes only. Don't create a controller inline, store in a State instead.
  controller: FRatingController(value: 2.5, max: 5, divisions: 2),
  onChange: (value) {},
);
