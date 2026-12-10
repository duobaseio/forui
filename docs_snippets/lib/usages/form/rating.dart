// ignore_for_file: avoid_redundant_argument_values

import 'package:flutter/widgets.dart';

import 'package:forui/forui.dart';

final rating = FRating(
  // {@category "Accessibility"}
  semanticsLabel: 'Your rating',
  autofocus: false,
  focusNode: null,
  onFocusChange: (focused) {},
  getSymbolLabel: (value) => '$value stars',
  // {@endcategory}
  // {@category "Core"}
  count: 5,
  fractions: 2,
  enabled: true,
  readOnly: false,
  allowClear: true,
  highlightSelectedOnly: false,
  size: 20,
  color: const Color(0xFFFAB005),
  onHover: (rating) {},
  onHoverChange: (hovered) {},
  style: const .delta(spacing: 8),
  filledIcon: const Icon(FLucideIcons.star),
  emptyIcon: const Icon(FLucideIcons.starOff),
  halfFilledIcon: const Icon(FLucideIcons.starHalf),
  emptyIconBuilder: null,
  filledIconBuilder: null,
  // {@endcategory}
  // {@category "Control"}
  value: 2.5,
  defaultValue: 0,
  onChange: (rating) {},
  // {@endcategory}
);

// {@category "Control" "Managed"}
final managed = FRating(defaultValue: 2.5, onChange: (rating) {});

// {@category "Control" "Controlled"}
final controlled = FRating(value: 2.5, onChange: (rating) {});
