import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:meta/meta.dart';

import 'package:forui/forui.dart';

part 'rating.design.dart';

/// Displays a rating as a row of icons and optionally lets the user change it.
///
/// See https://forui.dev/docs/widgets/form/rating for working examples.
class FRating extends StatefulWidget {
  /// The current rating, between zero and [count]. Defaults to 0.
  final double value;

  /// The number of rating icons. Defaults to 5.
  final int count;

  /// Called when the user selects a different rating. When null, the rating is read-only.
  final ValueChanged<double>? onChange;

  /// Whether the rating accepts input. Defaults to true.
  final bool enabled;

  /// The style. Defaults to [FThemeData.ratingStyle].
  ///
  /// To modify the current style, pass `style: .delta(...)`.
  final FRatingStyleDelta style;

  /// The icon for a full rating step.
  final Widget filledIcon;

  /// The icon for an empty rating step.
  final Widget emptyIcon;

  /// The icon for a half rating step. Providing it enables half-step selection.
  final Widget? halfFilledIcon;

  /// {@macro forui.foundation.doc_templates.semanticsLabel}
  final String? semanticsLabel;

  /// {@macro forui.foundation.doc_templates.autofocus}
  final bool autofocus;

  /// {@macro forui.foundation.doc_templates.focusNode}
  final FocusNode? focusNode;

  /// {@macro forui.foundation.doc_templates.onFocusChange}
  final ValueChanged<bool>? onFocusChange;

  /// {@macro forui.foundation.FTappable.onHoverChange}
  final ValueChanged<bool>? onHoverChange;

  /// Creates a [FRating].
  ///
  /// ## Contract
  /// Throws [AssertionError] if [count] is not positive or [value] is outside the range from zero to [count].
  const new({
    this.value = 0,
    this.count = 5,
    this.onChange,
    this.enabled = true,
    this.style = const .context(),
    this.filledIcon = const Icon(FLucideIcons.star),
    this.emptyIcon = const Icon(FLucideIcons.starOff),
    this.halfFilledIcon,
    this.semanticsLabel,
    this.autofocus = false,
    this.focusNode,
    this.onFocusChange,
    this.onHoverChange,
    super.key,
  }) : assert(count > 0, 'count must be positive'),
       assert(0 <= value && value <= count, 'value must be between zero and count');

  @override
  State<FRating> createState() => _FRatingState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(IntProperty('count', count))
      ..add(ObjectFlagProperty.has('onChange', onChange))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(DiagnosticsProperty('style', style))
      ..add(StringProperty('semanticsLabel', semanticsLabel))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DiagnosticsProperty('focusNode', focusNode))
      ..add(ObjectFlagProperty.has('onFocusChange', onFocusChange))
      ..add(ObjectFlagProperty.has('onHoverChange', onHoverChange));
  }
}

class _FRatingState extends State<FRating> {
  double? _preview;

  @override
  void didUpdateWidget(covariant FRating oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled ||
        widget.onChange == null ||
        oldWidget.count != widget.count ||
        (oldWidget.halfFilledIcon == null) != (widget.halfFilledIcon == null)) {
      _preview = null;
    }
  }

  void _change(double value) {
    if (_preview != null) {
      setState(() => _preview = null);
    }
    if (value != widget.value) {
      widget.onChange?.call(value);
    }
  }

  void _showPreview(double value) {
    if (_preview != value) {
      setState(() => _preview = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final interactive = widget.enabled && widget.onChange != null;
    final rtl = Directionality.of(context) == .rtl;
    final style = widget.style(context.theme.ratingStyle);
    final step = widget.halfFilledIcon == null ? 1.0 : 0.5;
    final value = widget.value;
    final increased = ((value / step).floor() + 1) * step;
    final decreased = ((value / step).ceil() - 1) * step;
    final displayed = _preview ?? value;

    final variants = {if (!widget.enabled) FTappableVariant.disabled};
    final empty = IconTheme(data: style.iconStyle.resolve(variants), child: widget.emptyIcon);
    final selected = style.iconStyle.resolve({...variants, FTappableVariant.selected});
    final filled = IconTheme(data: selected, child: widget.filledIcon);
    final half = widget.halfFilledIcon == null ? null : IconTheme(data: selected, child: widget.halfFilledIcon!);

    return Semantics(
      container: true,
      slider: interactive,
      enabled: widget.enabled,
      label: widget.semanticsLabel,
      value: '$value / ${widget.count}',
      increasedValue: interactive && increased <= widget.count ? '$increased / ${widget.count}' : null,
      decreasedValue: interactive && decreased >= 0 ? '$decreased / ${widget.count}' : null,
      onIncrease: interactive && increased <= widget.count ? () => _change(increased) : null,
      onDecrease: interactive && decreased >= 0 ? () => _change(decreased) : null,
      child: Focus(
        autofocus: interactive && widget.autofocus,
        canRequestFocus: interactive,
        descendantsAreFocusable: false,
        focusNode: widget.focusNode,
        onFocusChange: widget.onFocusChange,
        onKeyEvent: (node, event) {
          if (!interactive || event is KeyUpEvent) {
            return .ignored;
          }
          final next = switch (event.logicalKey) {
            LogicalKeyboardKey.arrowRight => rtl ? decreased : increased,
            LogicalKeyboardKey.arrowLeft => rtl ? increased : decreased,
            LogicalKeyboardKey.arrowUp => increased,
            LogicalKeyboardKey.arrowDown => decreased,
            LogicalKeyboardKey.home => 0.0,
            LogicalKeyboardKey.end => widget.count.toDouble(),
            _ => null,
          };
          if (next == null) {
            return .ignored;
          }
          _change(next.clamp(0, widget.count.toDouble()));
          return .handled;
        },
        child: Builder(
          builder: (context) {
            final focus = Focus.of(context);
            void select(double value) {
              focus.requestFocus();
              _change(value);
            }

            return FFocusedOutline(
              focused: interactive && focus.hasFocus && context.accessibility.focusHighlight,
              style: style.focusedOutlineStyle,
              child: MouseRegion(
                onEnter: (_) => widget.onHoverChange?.call(true),
                onExit: (_) {
                  if (_preview != null) {
                    setState(() => _preview = null);
                  }
                  widget.onHoverChange?.call(false);
                },
                child: ExcludeSemantics(
                  child: Row(
                    mainAxisSize: .min,
                    children: [
                      for (var index = 0; index < widget.count; index++)
                        _RatingItem(
                          value: index + 1.0,
                          rtl: rtl,
                          halfSteps: half != null,
                          spacing: index + 1 < widget.count ? style.spacing : 0,
                          onPreview: _showPreview,
                          onChange: interactive ? select : null,
                          // Keep the hit area stable when the preview switches between different icons.
                          child: IndexedStack(
                            alignment: .center,
                            index: index + 1 <= displayed
                                ? 1
                                : half != null && index + 0.5 <= displayed
                                ? 2
                                : 0,
                            children: [empty, filled, ?half],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class const _RatingItem({
  required final double value,
  required final bool rtl,
  required final bool halfSteps,
  required final double spacing,
  required final ValueChanged<double> onPreview,
  required final ValueChanged<double>? onChange,
  required final Widget child,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final icon = Padding(
      padding: EdgeInsetsDirectional.only(end: spacing),
      child: IgnorePointer(child: child),
    );
    final onChange = this.onChange;
    if (onChange == null) {
      return icon;
    }

    return Stack(
      children: [
        icon,
        Positioned.fill(
          child: LayoutBuilder(
            builder: (context, constraints) {
              double rating(Offset position) {
                final fromStart = rtl ? constraints.maxWidth - position.dx : position.dx;
                return halfSteps && fromStart < (constraints.maxWidth - spacing) / 2 ? value - 0.5 : value;
              }

              return MouseRegion(
                cursor: SystemMouseCursors.click,
                onEnter: (event) => onPreview(rating(event.localPosition)),
                onHover: (event) => onPreview(rating(event.localPosition)),
                child: FTappable.static(
                  behavior: .opaque,
                  onPressUp: (details) => onChange(rating(details.localPosition)),
                  child: const SizedBox.expand(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(FlagProperty('rtl', value: rtl, ifTrue: 'RTL'))
      ..add(FlagProperty('halfSteps', value: halfSteps, ifTrue: 'half steps'))
      ..add(DoubleProperty('spacing', spacing))
      ..add(ObjectFlagProperty.has('onPreview', onPreview))
      ..add(ObjectFlagProperty.has('onChange', onChange));
  }
}

/// The style of an [FRating].
class FRatingStyle({
  /// The icon theme for each rating icon. Full and half icons use [FTappableVariant.selected].
  @override
  required final FVariants<FTappableVariantConstraint, FTappableVariant, IconThemeData, IconThemeDataDelta> iconStyle,

  /// The outline displayed when the rating has keyboard focus.
  @override required final FFocusedOutlineStyle focusedOutlineStyle,

  /// The spacing between rating icons. Defaults to 4.
  @override final double spacing = 4,
}) with Diagnosticable, _$FRatingStyleFunctions {
  /// Creates an [FRatingStyle].
  this : assert(0 <= spacing && spacing < double.infinity, 'spacing must be finite and non-negative');

  /// Creates an [FRatingStyle] that inherits from the given theme.
  new inherit({required FColors colors, required FStyle style})
    : this(
        iconStyle: FVariants.from(
          IconThemeData(color: colors.mutedForeground, size: 24),
          variants: {
            [.selected]: .delta(color: colors.primary),
            [.disabled]: const .delta(opacity: 0.5),
            [.selected.and(.disabled)]: .delta(color: colors.primary, opacity: 0.5),
          },
        ),
        focusedOutlineStyle: style.focusedOutlineStyle,
      );
}
