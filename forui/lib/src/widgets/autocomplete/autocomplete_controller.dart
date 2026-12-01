import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'package:forui/forui.dart';
import 'package:forui/src/foundation/debug.dart';
import 'package:forui/src/widgets/autocomplete/autocomplete.dart';

part 'autocomplete_controller.control.dart';

/// A controller for managing autocomplete functionality in a text field.
class FAutocompleteController extends FTypeaheadController {
  /// Creates a [FAutocompleteController] with an optional initial text and suggestions.
  new({super.text, super.suggestions})
    : super(
        textStyles: (context) {
          final AutocompleteFieldScope(:style, :variants) = .of(context);
          return (
            style.contentTextStyle.resolve(variants),
            style.composingTextStyle.resolve(variants),
            style.typeaheadTextStyle.resolve(variants),
          );
        },
      );

  /// Creates a [FAutocompleteController] from a [TextEditingValue].
  new fromValue(super.value, {super.suggestions = const []})
    : super.fromValue(
        textStyles: (context) {
          final AutocompleteFieldScope(:style, :variants) = .of(context);
          return (
            style.contentTextStyle.resolve(variants),
            style.composingTextStyle.resolve(variants),
            style.typeaheadTextStyle.resolve(variants),
          );
        },
      );
}

class _ProxyController extends FAutocompleteController {
  TextEditingValue? _unsynced;
  ValueChanged<TextEditingValue> _onChange;
  bool _updating = false;

  new(super.value, this._onChange) : _unsynced = value, super.fromValue();

  void update(TextEditingValue newValue, ValueChanged<TextEditingValue> onChange) {
    _onChange = onChange;
    _updating = true;
    try {
      if (super.rawValue != newValue) {
        _unsynced = newValue;
        super.rawValue = newValue;
      } else if (_unsynced != newValue) {
        _unsynced = newValue;
        notifyListeners();
      }
    } finally {
      _updating = false;
    }
  }

  @override
  set rawValue(TextEditingValue value) {
    if (_updating) {
      // A listener reacting to update(...), e.g. a focused EditableText fixing an invalid selection. update(...) runs
      // during build, so the change is applied locally rather than reported.
      super.rawValue = value;
    } else if (super.value != value) {
      _unsynced = value;
      _onChange(value);
    }
  }
}

@internal
class InheritedAutocompleteController<T> extends InheritedWidget {
  static InheritedAutocompleteController<T> of<T>(BuildContext context) {
    assert(debugCheckHasAncestor<InheritedAutocompleteController<T>>('$FAutocomplete', context));
    return context.dependOnInheritedWidgetOfExactType<InheritedAutocompleteController<T>>()!;
  }

  final FPopoverController popover;
  final String Function(T option) format;
  final void Function(T option) onPress;
  final void Function(T option) onFocus;

  const new({
    required this.popover,
    required this.format,
    required this.onPress,
    required this.onFocus,
    required super.child,
    super.key,
  });

  @override
  bool updateShouldNotify(InheritedAutocompleteController<T> old) =>
      popover != old.popover || format != old.format || onPress != old.onPress || onFocus != old.onFocus;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('popover', popover))
      ..add(ObjectFlagProperty.has('format', format))
      ..add(ObjectFlagProperty.has('onPress', onPress))
      ..add(ObjectFlagProperty.has('onFocus', onFocus));
  }
}

/// A [FAutocompleteControl] defines how a [FAutocomplete] is controlled.
///
/// {@macro forui.foundation.doc_templates.control}
sealed class FAutocompleteControl with Diagnosticable, _$FAutocompleteControlMixin {
  /// Creates a [FAutocompleteControl].
  const factory managed({
    FAutocompleteController? controller,
    TextEditingValue? initial,
    ValueChanged<TextEditingValue>? onChange,
  }) = FAutocompleteManagedControl;

  /// Creates a [FAutocompleteControl] for controlling an autocomplete using lifted state.
  const factory lifted({required TextEditingValue value, required ValueChanged<TextEditingValue> onChange}) = _Lifted;

  const new _();

  (FAutocompleteController, bool) _update(
    FAutocompleteControl old,
    FAutocompleteController controller,
    VoidCallback callback,
  );
}

/// A [FAutocompleteManagedControl] enables widgets to manage their own controller internally while exposing parameters
/// for common configurations.
///
/// {@macro forui.foundation.doc_templates.managed}
class FAutocompleteManagedControl extends FAutocompleteControl with _$FAutocompleteManagedControlMixin {
  /// The controller.
  @override
  final FAutocompleteController? controller;

  /// The initial value. Defaults to null.
  ///
  /// ## Contract
  /// Throws [AssertionError] if [initial] and [controller] are both provided.
  @override
  final TextEditingValue? initial;

  /// Called when the value changes.
  @override
  final ValueChanged<TextEditingValue>? onChange;

  /// Creates a [FAutocompleteControl].
  const new({this.controller, this.initial, this.onChange})
    : assert(
        controller == null || initial == null,
        'Cannot provide both controller and initial value. Pass initial value to the controller instead.',
      ),
      super._();

  @override
  FAutocompleteController createController() => controller ?? .fromValue(initial);
}

class _Lifted extends FAutocompleteControl with _$_LiftedMixin {
  @override
  final TextEditingValue value;
  @override
  final ValueChanged<TextEditingValue> onChange;

  const new({required this.value, required this.onChange}) : super._();

  @override
  FAutocompleteController createController() => _ProxyController(value, onChange);

  @override
  void _updateController(FAutocompleteController controller) {
    // Suggestions are reloaded by the widget's state when the proxy controller's value notifies listeners.
    (controller as _ProxyController).update(value, onChange);
  }
}
