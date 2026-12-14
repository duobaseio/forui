import 'package:flutter/foundation.dart';

part 'rating_control.control.dart';

class _ProxyController extends ValueNotifier<double> {
  ValueChanged<double>? _onChange;

  new(super._value, this._onChange);

  void update(double value, ValueChanged<double>? onChange) {
    _onChange = onChange;
    super.value = value;
  }

  @override
  set value(double value) {
    if (super.value != value) {
      _onChange?.call(value);
    }
  }
}

/// A [FRatingControl] defines how a rating is controlled.
///
/// {@macro forui.foundation.doc_templates.control}
sealed class FRatingControl with Diagnosticable, _$FRatingControlMixin {
  /// Creates a managed rating with an optional external [controller].
  ///
  /// The [step] defaults to 1. Set [stepPercentage] to override keyboard and accessibility steps with a fraction
  /// of the full rating range.
  const factory managed({
    ValueNotifier<double>? controller,
    double? initial,
    double step,
    double? stepPercentage,
    ValueChanged<double>? onChange,
  }) = FRatingManagedControl;

  /// Stores the rating in the parent. Omit [onChange] to display a fixed value.
  ///
  /// The [step] defaults to 1. Set [stepPercentage] to override keyboard and accessibility steps with a fraction
  /// of the full rating range.
  const factory lifted({required double value, double step, double? stepPercentage, ValueChanged<double>? onChange}) =
      _Lifted;

  const new _(double step, double? stepPercentage)
    : assert(step > 0 && step < double.infinity),
      assert(stepPercentage == null || (stepPercentage > 0 && stepPercentage <= 1));

  /// Whether this control accepts input.
  @internal
  bool isInteractive() => switch (this) {
    _Lifted(onChange: null) => false,
    _ => true,
  };

  (double, double?) get _steps;

  /// Resolves the pointer step or, given [keyboardRange], the keyboard and accessibility step.
  @internal
  double selectionStep({int? keyboardRange}) {
    final (step, percentage) = _steps;
    return keyboardRange == null || percentage == null ? step : keyboardRange * percentage;
  }

  (ValueNotifier<double>, bool) _update(FRatingControl old, ValueNotifier<double> controller, VoidCallback callback);
}

/// A rating managed internally or by an external controller.
///
/// {@macro forui.foundation.doc_templates.managed}
final class FRatingManagedControl extends FRatingControl with _$FRatingManagedControlMixin {
  /// The external rating controller.
  @override
  final ValueNotifier<double>? controller;

  /// The initial rating. Defaults to zero. Cannot be provided together with [controller].
  @override
  final double? initial;

  /// The selection step in rating units. Defaults to 1. Use 0.5 for half stars.
  @override
  final double step;

  /// The fraction of the full rating range to move with the keyboard or accessibility actions.
  /// Must be greater than 0 and at most 1. Defaults to using [step] in rating units.
  @override
  final double? stepPercentage;

  /// Called when the rating changes.
  @override
  final ValueChanged<double>? onChange;

  /// Creates a managed rating.
  const new({this.controller, this.initial, this.step = 1, this.stepPercentage, this.onChange})
    : assert(controller == null || initial == null, 'Cannot provide both controller and initial.'),
      assert(initial == null || (initial >= 0 && initial < double.infinity)),
      super._(step, stepPercentage);

  @override
  (double, double?) get _steps => (step, stepPercentage);

  @override
  ValueNotifier<double> createController() => controller ?? ValueNotifier(initial ?? 0);
}

final class _Lifted extends FRatingControl with _$_LiftedMixin {
  @override
  final double value;
  @override
  final double step;
  @override
  final double? stepPercentage;
  @override
  final ValueChanged<double>? onChange;

  const new({required this.value, this.step = 1, this.stepPercentage, this.onChange})
    : assert(value >= 0 && value < double.infinity),
      super._(step, stepPercentage);

  @override
  (double, double?) get _steps => (step, stepPercentage);

  @override
  ValueNotifier<double> createController() => _ProxyController(value, onChange);

  @override
  void _updateController(ValueNotifier<double> controller) => (controller as _ProxyController).update(value, onChange);
}
