import 'package:flutter/widgets.dart';

import 'package:forui/forui.dart';

final carousel = FCarousel(
  // {@category "Control"}
  control: .managed(initial: 1, onChange: (index) {}),
  // {@endcategory}
  // {@category "Core"}
  axis: .vertical,
  visibleSlides: 2,
  style: const .delta(slideSpacing: 12),
  children: const [Text('One'), Text('Two'), Text('Three')],
  // {@endcategory}
);

// {@category "Control" "`.managed()`"}
/// Manages the first visible slide internally.
final FCarouselControl managed = .managed(initial: 1, loop: true, onChange: (index) {});

// {@category "Control" "`.lifted()`"}
/// Lets the parent choose the first visible slide.
final FCarouselControl lifted = .lifted(index: 0, onChange: (index) {});
