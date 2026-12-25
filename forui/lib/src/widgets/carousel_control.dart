part of 'carousel.dart';

class _ProxyController extends ValueNotifier<int> {
  ValueChanged<int> _onChange;

  new(super._value, this._onChange);

  void update(int index, ValueChanged<int> onChange) {
    _onChange = onChange;
    super.value = index;
  }

  @override
  set value(int index) {
    if (super.value != index) {
      _onChange(index);
    }
  }
}

/// Defines how an [FCarousel] selects the first visible slide.
///
/// {@macro forui.foundation.doc_templates.control}
sealed class FCarouselControl with Diagnosticable, _$FCarouselControlMixin {
  /// Manages the slide index internally or through [controller].
  ///
  /// Provide either [initial] or [controller]. The initial index defaults to zero.
  const factory managed({
    ValueNotifier<int>? controller,
    int? initial,
    bool loop,
    Duration? autoplay,
    ValueChanged<int>? onChange,
  }) = FCarouselManagedControl;

  /// Lets the parent own the zero-based [index]. Update it in response to [onChange] to accept a slide change.
  const factory lifted({required int index, required ValueChanged<int> onChange, bool loop, Duration? autoplay}) =
      _Lifted;

  const new _();

  ({bool loop, Duration? autoplay}) get _options;

  (ValueNotifier<int>, bool) _update(FCarouselControl old, ValueNotifier<int> controller, VoidCallback callback);
}

/// Manages the slide index internally or through an external controller.
///
/// {@macro forui.foundation.doc_templates.managed}
final class FCarouselManagedControl extends FCarouselControl with _$FCarouselManagedControlMixin {
  /// The external slide index. The caller retains ownership.
  @override
  final ValueNotifier<int>? controller;

  /// The initial zero-based slide index. Defaults to zero.
  @override
  final int? initial;

  /// Whether navigation wraps around when there are more slides than visible slots. Defaults to false.
  @override
  final bool loop;

  /// The delay between automatic transitions. Must be positive. Null disables autoplay.
  ///
  /// Autoplay pauses during interaction and when motion is reduced. Without [loop], it stops at the last position.
  @override
  final Duration? autoplay;

  /// Called when the index of the first visible slide changes.
  @override
  final ValueChanged<int>? onChange;

  /// Creates a managed carousel control.
  const new({this.controller, this.initial, this.loop = false, this.autoplay, this.onChange})
    : assert(controller == null || initial == null, 'Cannot provide both controller and initial.'),
      assert(initial == null || initial >= 0),
      super._();

  @override
  ({bool loop, Duration? autoplay}) get _options => (loop: loop, autoplay: autoplay);

  @override
  ValueNotifier<int> createController() => controller ?? ValueNotifier(initial ?? 0);
}

final class _Lifted extends FCarouselControl with _$_LiftedMixin {
  @override
  final int index;
  @override
  final ValueChanged<int> onChange;
  @override
  final bool loop;
  @override
  final Duration? autoplay;

  const new({required this.index, required this.onChange, this.loop = false, this.autoplay})
    : assert(index >= 0),
      super._();

  @override
  ({bool loop, Duration? autoplay}) get _options => (loop: loop, autoplay: autoplay);

  @override
  ValueNotifier<int> createController() => _ProxyController(index, onChange);

  @override
  void _updateController(ValueNotifier<int> controller) => (controller as _ProxyController).update(index, onChange);
}
