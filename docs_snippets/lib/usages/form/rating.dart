// ignore_for_file: avoid_redundant_argument_values

import 'package:flutter/widgets.dart';

import 'package:forui/forui.dart';

final rating = FRating(
  // {@category "Accessibility"}
  semanticsLabel: 'Your rating',
  autofocus: false,
  focusNode: null,
  onFocusChange: (focused) {},
  semanticValueFormatterCallback: (value) => '$value stars',
  // {@endcategory}
  // {@category "Core"}
  count: 5,
  divisions: 2,
  enabled: true,
  readOnly: false,
  clearable: true,
  fillSelectedOnly: false,
  size: .lg,
  onPreviewChange: (rating) {},
  onHoverChange: (hovered) {},
  style: const .delta(spacing: 8),
  filledIcon: const Icon(FLucideIcons.star),
  emptyIcon: const Icon(FLucideIcons.starOff),
  halfFilledIcon: const Icon(FLucideIcons.starHalf),
  emptyIconBuilder: null,
  filledIconBuilder: null,
  // {@endcategory}
  // {@category "Control"}
  control: .managed(initial: 2.5, onChange: (rating) {}),
  // {@endcategory}
);

// {@category "Control" ".managed()"}
final managed = FRating(control: .managed(initial: 2.5, onChange: (rating) {}));

// {@category "Control" ".lifted()"}
final lifted = FRating(control: .lifted(value: 2.5, onChange: (rating) {}));
