import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';

/// Creates a [FRatingController] that is automatically disposed.
FRatingController useFRatingController({double value = 0, int max = 5, int divisions = 1, List<Object?>? keys}) =>
    use(_RatingControllerHook(value: value, max: max, divisions: divisions, keys: keys));

class const _RatingControllerHook({
  required final double value,
  required final int max,
  required final int divisions,
  super.keys,
}) extends Hook<FRatingController> {
  @override
  _RatingControllerHookState createState() => .new();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(IntProperty('max', max))
      ..add(IntProperty('divisions', divisions));
  }
}

class _RatingControllerHookState extends HookState<FRatingController, _RatingControllerHook> {
  late final _controller = FRatingController(value: hook.value, max: hook.max, divisions: hook.divisions);

  @override
  FRatingController build(BuildContext context) => _controller;

  @override
  void dispose() => _controller.dispose();

  @override
  bool get debugHasShortDescription => false;

  @override
  String get debugLabel => 'useFRatingController';
}
