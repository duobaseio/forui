import 'package:flutter/foundation.dart';

import 'package:forui/forui.dart';

part 'rating_controller.control.dart';

/// A controller that manages a [FRating]'s value.
class FRatingController extends ValueNotifier<double> {
  int _max;
  int _divisions;

  /// Creates a [FRatingController].
  ///
  /// [value] is clamped to the range `0 <= value <= max`.
  ///
  /// ## Contract
  /// * Throws [AssertionError] if [max] <= 0.
  /// * Throws [AssertionError] if [divisions] <= 0.
  /// * Throws [AssertionError] if [value] is NaN.
  new({double value = 0, int max = 5, int divisions = 1})
    : assert(0 < max, 'max ($max) must be > 0'),
      assert(0 < divisions, 'divisions ($divisions) must be > 0'),
      assert(!value.isNaN, 'value must not be NaN'),
      _max = max,
      _divisions = divisions,
      super(value.clamp(0, max).toDouble());

  /// The maximum rating. Defaults to 5.
  ///
  /// Setting this clamps [value] to `max` if it would otherwise be out of range.
  ///
  /// ## Contract
  /// Throws [AssertionError] if [max] <= 0.
  int get max => _max;

  set max(int max) {
    assert(0 < max, 'max ($max) must be > 0');
    if (_max == max) {
      return;
    }

    _max = max;
    if (max < super.value) {
      // This already notifies listeners, so we don't need to call notifyListeners again.
      super.value = max.toDouble();
    } else {
      notifyListeners();
    }
  }

  /// The number of selectable steps per icon. Defaults to 1.
  ///
  /// For example, 2 allows half ratings. [value] does not have to align to a step.
  ///
  /// ## Contract
  /// Throws [AssertionError] if [divisions] <= 0.
  int get divisions => _divisions;

  set divisions(int divisions) {
    assert(0 < divisions, 'divisions ($divisions) must be > 0');
    if (_divisions == divisions) {
      return;
    }

    _divisions = divisions;
    notifyListeners();
  }

  /// The rating, clamped to the range `0 <= value <= max`.
  ///
  /// ## Contract
  /// Throws [AssertionError] if [value] is NaN.
  @override
  set value(double value) {
    assert(!value.isNaN, 'value must not be NaN');
    super.value = value.clamp(0, max).toDouble();
  }
}

class _ProxyController extends FRatingController {
  double _unsynced;
  ValueChanged<double> _onChange;

  new(double value, this._onChange, int max, int divisions)
    : _unsynced = value.clamp(0, max).toDouble(),
      super(value: value, max: max, divisions: divisions);

  void update(double value, ValueChanged<double> onChange, int max, int divisions) {
    assert(!value.isNaN, 'value must not be NaN');
    assert(0 < max, 'max ($max) must be > 0');
    assert(0 < divisions, 'divisions ($divisions) must be > 0');
    final changed = _max != max || _divisions != divisions;
    _onChange = onChange;
    _max = max;
    _divisions = divisions;

    final newValue = value.clamp(0, max).toDouble();
    if (super.value != newValue) {
      _unsynced = newValue;
      super.value = newValue;
    } else if (_unsynced != newValue || changed) {
      _unsynced = newValue;
      notifyListeners();
    }
  }

  @override
  set value(double value) {
    if (super.value != value) {
      _unsynced = value;
      _onChange(value);
    }
  }
}

/// A [FRatingControl] defines how a [FRating] is controlled.
///
/// {@macro forui.foundation.doc_templates.control}
sealed class FRatingControl with Diagnosticable, _$FRatingControlMixin {
  /// Creates a [FRatingControl].
  const factory managed({
    FRatingController? controller,
    double? initial,
    int? max,
    int? divisions,
    ValueChanged<double>? onChange,
  }) = FRatingManagedControl;

  /// Creates a [FRatingControl] for controlling a rating using lifted state.
  const factory lifted({required double value, required ValueChanged<double> onChange, int max, int divisions}) =
      _Lifted;

  const new _();

  (FRatingController, bool) _update(FRatingControl old, FRatingController controller, VoidCallback callback);
}

/// A [FRatingManagedControl] enables widgets to manage their own controller internally while exposing parameters for
/// common configurations.
///
/// {@macro forui.foundation.doc_templates.managed}
class FRatingManagedControl extends FRatingControl with _$FRatingManagedControlMixin {
  /// The controller.
  @override
  final FRatingController? controller;

  /// The initial value. Defaults to 0.
  ///
  /// ## Contract
  /// Throws [AssertionError] if [initial] and [controller] are both provided.
  @override
  final double? initial;

  /// The maximum rating. Defaults to 5.
  ///
  /// ## Contract
  /// Throws [AssertionError] if [max] and [controller] are both provided.
  @override
  final int? max;

  /// The number of selectable steps per icon. Defaults to 1.
  ///
  /// ## Contract
  /// Throws [AssertionError] if [divisions] and [controller] are both provided.
  @override
  final int? divisions;

  /// Called when the value changes.
  @override
  final ValueChanged<double>? onChange;

  /// Creates a [FRatingControl].
  const new({this.controller, this.initial, this.max, this.divisions, this.onChange})
    : assert(
        controller == null || initial == null,
        'Cannot provide both controller and initial value. Pass initial value to the controller instead.',
      ),
      assert(controller == null || max == null, 'Cannot provide both controller and max. Pass max to the controller.'),
      assert(
        controller == null || divisions == null,
        'Cannot provide both controller and divisions. Pass divisions to the controller.',
      ),
      super._();

  @override
  FRatingController createController() =>
      controller ?? .new(value: initial ?? 0, max: max ?? 5, divisions: divisions ?? 1);
}

class _Lifted extends FRatingControl with _$_LiftedMixin {
  @override
  final double value;
  @override
  final ValueChanged<double> onChange;
  @override
  final int max;
  @override
  final int divisions;

  const new({required this.value, required this.onChange, this.max = 5, this.divisions = 1}) : super._();

  @override
  FRatingController createController() => _ProxyController(value, onChange, max, divisions);

  @override
  void _updateController(FRatingController controller) =>
      (controller as _ProxyController).update(value, onChange, max, divisions);
}
