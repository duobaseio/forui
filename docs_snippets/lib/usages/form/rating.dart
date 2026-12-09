// ignore_for_file: avoid_redundant_argument_values

import 'package:flutter/widgets.dart';

import 'package:forui/forui.dart';

final rating = FRating(
  // {@category "Accessibility"}
  semanticsLabel: 'Your rating',
  autofocus: false,
  focusNode: null,
  onFocusChange: (focused) {},
  // {@endcategory}
  // {@category "Core"}
  value: 2.5,
  count: 5,
  enabled: true,
  onChange: (rating) {},
  onHoverChange: (hovered) {},
  style: const .delta(spacing: 8),
  filledIcon: const Icon(FLucideIcons.star),
  emptyIcon: const Icon(FLucideIcons.starOff),
  halfFilledIcon: const Icon(FLucideIcons.starHalf),
  // {@endcategory}
);
