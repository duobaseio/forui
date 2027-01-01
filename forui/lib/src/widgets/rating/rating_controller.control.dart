// GENERATED CODE - DO NOT MODIFY BY HAND

// dart format width=120
// coverage:ignore-file
// ignore_for_file: unnecessary_ignore
// ignore_for_file: avoid_positional_boolean_parameters
// ignore_for_file: unrelated_type_equality_checks

part of 'rating_controller.dart';

// **************************************************************************
// ControlGenerator
// **************************************************************************

@internal
extension InternalFRatingControl on FRatingControl {
  FRatingController create(VoidCallback callback) => createController()..addListener(callback);

  (FRatingController, bool) update(FRatingControl old, FRatingController controller, VoidCallback callback) =>
      _update(old, controller, callback);

  void dispose(FRatingController controller, VoidCallback callback) => _dispose(controller, callback);
}

mixin _$FRatingControlMixin {
  /// Creates a [FRatingController].
  ///
  /// Overriding managed subclasses should always return `controller` if it is non-null, e.g. `return controller ?? MyController();`
  @visibleForOverriding
  FRatingController createController();
  void _dispose(FRatingController controller, VoidCallback callback);
  FRatingController _default(FRatingControl old, FRatingController controller, VoidCallback callback) => controller;
}

mixin _$FRatingManagedControlMixin on Diagnosticable, FRatingControl {
  FRatingController? get controller;
  double? get initial;
  int? get max;
  int? get divisions;
  ValueChanged<double>? get onChange;
  @override
  (FRatingController, bool) _update(FRatingControl old, FRatingController controller, VoidCallback callback) {
    switch (old) {
      case _ when old == this:
        return (_default(old, controller, callback), false);

      // External (Controller A) -> External (Controller B)
      case FRatingManagedControl(controller: final old?) when this.controller != null && this.controller != old:
        controller.removeListener(callback);
        return (createController()..addListener(callback), true);

      // Internal -> External
      case FRatingManagedControl(controller: final old) when this.controller != null && old == null:
        controller.dispose();
        return (createController()..addListener(callback), true);

      // External -> Internal
      case FRatingManagedControl(controller: _?) when this.controller == null:
        controller.removeListener(callback);
        return (createController()..addListener(callback), true);

      // Lifted -> Managed
      case _Lifted():
        controller.dispose();
        return (createController()..addListener(callback), true);

      default:
        return (_default(old, controller, callback), false);
    }
  }

  @override
  void _dispose(FRatingController controller, VoidCallback callback) {
    if (this.controller != null) {
      controller.removeListener(callback);
    } else {
      controller.dispose();
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('controller', controller, level: .debug))
      ..add(DoubleProperty('initial', initial, level: .debug))
      ..add(IntProperty('max', max, level: .debug))
      ..add(IntProperty('divisions', divisions, level: .debug))
      ..add(DiagnosticsProperty('onChange', onChange, level: .debug));
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FRatingManagedControl &&
          runtimeType == other.runtimeType &&
          controller == other.controller &&
          initial == other.initial &&
          max == other.max &&
          divisions == other.divisions &&
          onChange == other.onChange);

  @override
  int get hashCode => controller.hashCode ^ initial.hashCode ^ max.hashCode ^ divisions.hashCode ^ onChange.hashCode;
}

mixin _$_LiftedMixin on Diagnosticable, FRatingControl {
  double get value;
  ValueChanged<double> get onChange;
  int get max;
  int get divisions;
  @override
  (FRatingController, bool) _update(FRatingControl old, FRatingController controller, VoidCallback callback) {
    switch (old) {
      case _ when old == this:
        return (_default(old, controller, callback), false);

      // Lifted (Value A) -> Lifted (Value B)
      case _Lifted() when old.runtimeType == runtimeType:
        _updateController(controller);
        return (controller, true);

      // LiftedFoo -> LiftedBar
      case _Lifted():
        controller.dispose();
        return (createController()..addListener(callback), true);

      // External -> Lifted
      case FRatingManagedControl(controller: _?):
        controller.removeListener(callback);
        return (createController()..addListener(callback), true);

      // Internal -> Lifted
      case FRatingManagedControl():
        controller.dispose();
        return (createController()..addListener(callback), true);

      default:
        return (_default(old, controller, callback), false);
    }
  }

  void _updateController(FRatingController controller);
  @override
  void _dispose(FRatingController controller, VoidCallback callback) {
    controller.dispose();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value, level: .debug))
      ..add(DiagnosticsProperty('onChange', onChange, level: .debug))
      ..add(IntProperty('max', max, level: .debug))
      ..add(IntProperty('divisions', divisions, level: .debug));
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is _Lifted &&
          runtimeType == other.runtimeType &&
          value == other.value &&
          onChange == other.onChange &&
          max == other.max &&
          divisions == other.divisions);

  @override
  int get hashCode => value.hashCode ^ onChange.hashCode ^ max.hashCode ^ divisions.hashCode;
}
