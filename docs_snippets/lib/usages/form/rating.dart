// ignore_for_file: avoid_redundant_argument_values

import 'package:flutter/widgets.dart';

import 'package:forui/forui.dart';

final rating = FRating(
  // {@category "Accessibility"}
  autofocus: false,
  focusNode: null,
  onFocusChange: (focused) {},
  semanticsLabel: 'Your rating',
  semanticValueFormatterCallback: (value) => '$value stars',
  // {@endcategory}
  // {@category "Core"}
  count: 5,
  enabled: true,
  readOnly: false,
  clearable: true,
  size: .lg,
  onPreviewChange: (rating) {},
  onHoverChange: (hovered) {},
  style: const .delta(spacing: 8),
  filledIconBuilder: (_, _, _) => const Icon(FLucideIcons.star),
  emptyIconBuilder: (_, _, _) => const Icon(FLucideIcons.starOff),
  halfFilledIconBuilder: (_, _, _) => const Icon(FLucideIcons.starHalf),
  // {@endcategory}
  // {@category "Control"}
  control: .managed(initial: 2.5, step: 0.5, onChange: (rating) {}),
  // {@endcategory}
);

// {@category "Control" ".managed()"}
final managed = FRating(control: .managed(initial: 2.5, step: 0.5, onChange: (rating) {}));

// {@category "Control" ".lifted()"}
final lifted = FRating(control: .lifted(value: 2.5, step: 0.5, onChange: (rating) {}));
