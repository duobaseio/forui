import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:meta/meta.dart';

import 'package:forui/forui.dart';
import 'package:forui/src/foundation/annotations.dart';
import 'package:forui/src/theme/variant.dart';

@Variants('FRatingSize', {
  'xs': (1, 'The extra small rating size. Defaults to `typography.body.xs.fontSize`:\n* Desktop: 12.\n* Touch: 14.'),
  'sm': (1, 'The small rating size. Defaults to `typography.body.sm.fontSize`:\n* Desktop: 14.\n* Touch: 16.'),
  'md': (
    1,
    'The medium (default) rating size. Defaults to `typography.body.md.fontSize`:\n* Desktop: 16.\n* Touch: 18.',
  ),
  'lg': (1, 'The large rating size. Defaults to `typography.body.lg.fontSize`:\n* Desktop: 18.\n* Touch: 20.'),
  'xl': (1, 'The extra large rating size. Defaults to `typography.body.xl.fontSize`:\n* Desktop: 20.\n* Touch: 22.'),
})
part 'rating.design.dart';

/// A [FRatingControl] defines how a [FRating] is controlled.
///
/// {@macro forui.foundation.doc_templates.control}
sealed class FRatingControl with Diagnosticable {
  /// Stores the rating in the widget, starting from [initial].
  const factory managed({double initial, ValueChanged<double>? onChange}) = _Managed;

  /// Stores the rating in the parent and reports updates through [onChange].
  ///
  /// Omitting [onChange] allows the rating to be displayed without accepting input.
  const factory lifted({required double value, ValueChanged<double>? onChange}) = _Lifted;

  final double _initial;
  final ValueChanged<double>? _onChange;

  const new _(this._initial, this._onChange)
    : assert(0 <= _initial && _initial < double.infinity, 'Rating values must be finite and non-negative.');

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty(this is _Managed ? 'initial' : 'value', _initial))
      ..add(ObjectFlagProperty.has('onChange', _onChange));
  }
}

class _Managed extends FRatingControl {
  const new({double initial = 0, ValueChanged<double>? onChange}) : super._(initial, onChange);
}

class _Lifted extends FRatingControl {
  const new({required double value, ValueChanged<double>? onChange}) : super._(value, onChange);
}

/// A row of icons used to display and select a rating.
///
/// See:
/// * https://forui.dev/docs/widgets/form/rating for working examples.
/// * [FRatingStyle] for customizing a rating's appearance.
class FRating extends StatefulWidget {
  /// The control that manages the rating. Defaults to [FRatingControl.managed].
  ///
  /// Fractional values partially fill an icon. Values above [count] are clamped for display.
  final FRatingControl control;

  /// The rating size. Defaults to [FRatingSizeVariant.md].
  ///
  /// The current platform variant is automatically included during style resolution. To change the platform variant,
  /// update the enclosing [FTheme.platform]/[FAdaptiveScope.platform].
  ///
  /// For example, to create a small rating:
  /// ```dart
  /// FRating(
  ///   size: .sm,
  /// )
  /// ```
  final FRatingSizeVariant size;

  /// The style delta applied to the style resolved by [size].
  ///
  /// ```dart
  /// FRating(
  ///   size: .sm,
  ///   style: .delta(spacing: 4),
  /// )
  /// ```
  ///
  /// ## CLI
  /// To generate and customize this style:
  ///
  /// ```shell
  /// dart run forui style create rating-sizes
  /// ```
  final FRatingStyleDelta style;

  /// The number of rating icons. Defaults to 5.
  final int count;

  /// The number of selectable steps per icon. Defaults to one, or two when [halfFilledIcon] is provided.
  final int divisions;

  /// Whether this rating only displays a value. Defaults to false.
  final bool readOnly;

  /// Whether selecting the current rating again clears it to zero. Defaults to false.
  final bool clearable;

  /// Whether to highlight only the icon at the current rating. Defaults to false.
  final bool fillSelectedOnly;

  /// The icon for a full rating step.
  final Widget filledIcon;

  /// The icon for an empty rating step.
  final Widget emptyIcon;

  /// A custom icon for exactly half a rating step. Providing it enables half-step selection.
  final Widget? halfFilledIcon;

  /// Builds the filled icon for each one-based position, overriding [filledIcon].
  final Widget Function(int position)? filledIconBuilder;

  /// Builds the empty icon for each one-based position, overriding [emptyIcon].
  final Widget Function(int position)? emptyIconBuilder;

  /// {@macro forui.foundation.doc_templates.semanticsLabel}
  final String? semanticsLabel;

  /// Formats a rating for assistive technologies.
  final String Function(double value)? semanticValueFormatterCallback;

  /// Called when the preview changes. Receives null when the preview ends.
  final ValueChanged<double?>? onPreviewChange;

  /// Whether the rating accepts input. Defaults to true.
  final bool enabled;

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
  /// Throws [AssertionError] if [count] or [divisions] is not positive.
  const new({
    this.control = const .managed(),
    this.size = .md,
    this.style = const .context(),
    this.count = 5,
    int? divisions,
    this.readOnly = false,
    this.clearable = false,
    this.fillSelectedOnly = false,
    this.filledIcon = const _RatingStar(true),
    this.emptyIcon = const _RatingStar(false),
    this.halfFilledIcon,
    this.filledIconBuilder,
    this.emptyIconBuilder,
    this.semanticValueFormatterCallback,
    this.semanticsLabel,
    this.onPreviewChange,
    this.enabled = true,
    this.autofocus = false,
    this.focusNode,
    this.onFocusChange,
    this.onHoverChange,
    super.key,
  }) : assert(count > 0, 'count must be positive'),
       assert(divisions == null || divisions > 0, 'divisions must be positive'),
       divisions = divisions ?? (halfFilledIcon == null ? 1 : 2);

  @override
  State<FRating> createState() => _FRatingState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('control', control))
      ..add(DiagnosticsProperty('size', size))
      ..add(DiagnosticsProperty('style', style))
      ..add(IntProperty('count', count))
      ..add(IntProperty('divisions', divisions))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'read-only'))
      ..add(FlagProperty('clearable', value: clearable, ifTrue: 'allows clearing'))
      ..add(FlagProperty('fillSelectedOnly', value: fillSelectedOnly, ifTrue: 'highlights selected only'))
      ..add(ObjectFlagProperty.has('filledIconBuilder', filledIconBuilder))
      ..add(ObjectFlagProperty.has('emptyIconBuilder', emptyIconBuilder))
      ..add(ObjectFlagProperty.has('semanticValueFormatterCallback', semanticValueFormatterCallback))
      ..add(StringProperty('semanticsLabel', semanticsLabel))
      ..add(ObjectFlagProperty.has('onPreviewChange', onPreviewChange))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DiagnosticsProperty('focusNode', focusNode))
      ..add(ObjectFlagProperty.has('onFocusChange', onFocusChange))
      ..add(ObjectFlagProperty.has('onHoverChange', onHoverChange));
  }
}

class _FRatingState extends State<FRating> {
  late double _value;
  double? _preview;

  double get _rating => (switch (widget.control) {
    _Lifted(:final _initial) => _initial,
    _Managed() => _value,
  }).clamp(0, widget.count.toDouble());

  bool get _interactive =>
      widget.enabled && !widget.readOnly && (widget.control is _Managed || widget.control._onChange != null);

  @override
  void initState() {
    super.initState();
    _value = widget.control._initial;
  }

  @override
  void didUpdateWidget(covariant FRating oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.control is _Managed) {
      if (oldWidget.control case _Lifted(:final _initial)) {
        _value = _initial;
      }
      _value = _value.clamp(0, widget.count.toDouble());
    }
    if (!_interactive || oldWidget.count != widget.count || oldWidget.divisions != widget.divisions) {
      _preview = null;
    }
  }

  void _change(double value) {
    final changed = value != _rating;
    _showPreview(null);
    if (changed) {
      if (widget.control is _Managed) {
        setState(() => _value = value);
      }
      widget.control._onChange?.call(value);
    }
  }

  void _select(double value) {
    final currentStep = (_rating * widget.divisions).round() / widget.divisions;
    _change(widget.clearable && value == currentStep ? 0 : value);
  }

  void _showPreview(double? value) {
    if (_preview != value) {
      setState(() => _preview = value);
      widget.onPreviewChange?.call(value);
    }
  }

  double _adjacent(double value, {required bool increase}) {
    final divisions = widget.divisions;
    final steps = value * divisions;
    final rounded = steps.round();
    final aligned = rounded / divisions == value;
    if (increase) {
      return ((aligned ? rounded : steps.floor()) + 1) / divisions;
    }
    return ((aligned ? rounded : steps.ceil()) - 1) / divisions;
  }

  @override
  Widget build(BuildContext context) {
    final interactive = _interactive;
    final rtl = Directionality.of(context) == .rtl;
    final style = widget.style(context.theme.ratingStyles.resolve({widget.size, context.platformVariant}));
    final animate = context.accessibility.motion == .all;
    final divisions = widget.divisions;
    final value = _rating;
    final increased = _adjacent(value, increase: true);
    final decreased = _adjacent(value, increase: false);
    final displayed = _preview ?? value;
    final whole = displayed.floor();
    final fraction = displayed - whole;
    final target = displayed.ceil() - 1;
    final variants = {if (!widget.enabled) FTappableVariant.disabled};
    final emptyTheme = style.iconStyle.resolve(variants);
    final filledTheme = style.iconStyle.resolve({...variants, FTappableVariant.selected});
    final half = widget.halfFilledIcon == null ? null : IconTheme(data: filledTheme, child: widget.halfFilledIcon!);

    String describe(double value) => widget.semanticValueFormatterCallback?.call(value) ?? '$value / ${widget.count}';

    Widget item(int index) {
      final position = index + 1;
      final empty = IconTheme(data: emptyTheme, child: widget.emptyIconBuilder?.call(position) ?? widget.emptyIcon);
      final filled = IconTheme(data: filledTheme, child: widget.filledIconBuilder?.call(position) ?? widget.filledIcon);
      final isPartial = index == whole && fraction > 0;
      final partial = !isPartial || (fraction == 0.5 && half != null)
          ? half
          : Stack(
              alignment: .center,
              children: [
                ClipRect(clipper: _RatingFillClip(1 - fraction, !rtl), child: empty),
                ClipRect(clipper: _RatingFillClip(fraction, rtl), child: filled),
              ],
            );
      final selected = index < whole && (!widget.fillSelectedOnly || index == target);

      return _RatingItem(
        position: position,
        rtl: rtl,
        divisions: divisions,
        spacing: position < widget.count ? style.spacing : 0,
        onPreview: _showPreview,
        onChange: interactive ? _select : null,
        child: AnimatedScale(
          // Keep the hit area stable when the preview switches between different icons.
          scale: _preview != null && index == target && animate ? 1.1 : 1,
          duration: animate ? const Duration(milliseconds: 100) : .zero,
          child: IndexedStack(
            alignment: .center,
            index: isPartial ? 2 : (selected ? 1 : 0),
            children: [empty, filled, ?partial, if (partial != half) ?half],
          ),
        ),
      );
    }

    return Semantics(
      container: true,
      slider: interactive,
      enabled: widget.enabled,
      label: widget.semanticsLabel,
      value: describe(value),
      increasedValue: interactive && increased <= widget.count ? describe(increased) : null,
      decreasedValue: interactive && decreased >= 0 ? describe(decreased) : null,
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
            LogicalKeyboardKey.arrowRight => _adjacent(_rating, increase: !rtl),
            LogicalKeyboardKey.arrowLeft => _adjacent(_rating, increase: rtl),
            LogicalKeyboardKey.arrowUp => _adjacent(_rating, increase: true),
            LogicalKeyboardKey.arrowDown => _adjacent(_rating, increase: false),
            LogicalKeyboardKey.home => 0.0,
            LogicalKeyboardKey.end => widget.count.toDouble(),
            LogicalKeyboardKey.enter || LogicalKeyboardKey.space when widget.clearable => 0.0,
            _ => null,
          };
          if (next == null) {
            return .ignored;
          }
          _change(next.clamp(0, widget.count.toDouble()));
          return .handled;
        },
        child: Builder(
          builder: (context) => FFocusedOutline(
            focused: interactive && Focus.of(context).hasFocus && context.accessibility.focusHighlight,
            style: style.focusedOutlineStyle,
            child: MouseRegion(
              onEnter: (_) => widget.onHoverChange?.call(true),
              onExit: (_) {
                _showPreview(null);
                widget.onHoverChange?.call(false);
              },
              child: ExcludeSemantics(
                child: Row(
                  mainAxisSize: .min,
                  children: [for (var index = 0; index < widget.count; index++) item(index)],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class const _RatingItem({
  required final int position,
  required final bool rtl,
  required final int divisions,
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
              double rating(Offset offset) {
                final fromStart = rtl ? constraints.maxWidth - offset.dx : offset.dx;
                final width = constraints.maxWidth - spacing;
                final step = width <= 0 ? divisions : (fromStart / width * divisions).floor() + 1;
                return ((position - 1) * divisions + step.clamp(1, divisions)) / divisions;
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
      ..add(IntProperty('position', position))
      ..add(FlagProperty('rtl', value: rtl, ifTrue: 'RTL'))
      ..add(IntProperty('divisions', divisions))
      ..add(DoubleProperty('spacing', spacing))
      ..add(ObjectFlagProperty.has('onPreview', onPreview))
      ..add(ObjectFlagProperty.has('onChange', onChange));
  }
}

class const _RatingFillClip(final double fraction, final bool rtl) extends CustomClipper<Rect> {
  @override
  Rect getClip(Size size) {
    final width = size.width * fraction;
    return Rect.fromLTWH(rtl ? size.width - width : 0, 0, width, size.height);
  }

  @override
  bool shouldReclip(covariant _RatingFillClip oldClipper) => fraction != oldClipper.fraction || rtl != oldClipper.rtl;
}

class const _RatingStar(final bool filled) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final color = theme.color!;
    return CustomPaint(
      size: Size.square(theme.size!),
      painter: _RatingStarPainter(color.withValues(alpha: color.a * (theme.opacity ?? 1)), filled),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('filled', value: filled, ifTrue: 'filled'));
  }
}

class const _RatingStarPainter(final Color color, final bool filled) extends CustomPainter {
  static final _path = Path()
    ..moveTo(12, 2)
    ..lineTo(15, 8.5)
    ..lineTo(22, 9.5)
    ..lineTo(17, 14.5)
    ..lineTo(18.2, 21.5)
    ..lineTo(12, 18)
    ..lineTo(5.8, 21.5)
    ..lineTo(7, 14.5)
    ..lineTo(2, 9.5)
    ..lineTo(9, 8.5)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 24, size.height / 24);
    final paint = Paint()..color = color;
    if (filled) {
      canvas.drawPath(_path, paint);
    }

    canvas
      ..drawPath(
        _path,
        paint
          ..style = .stroke
          ..strokeJoin = .round
          ..strokeWidth = 1.8,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _RatingStarPainter oldDelegate) =>
      color != oldDelegate.color || filled != oldDelegate.filled;
}

/// [FRatingStyle]'s size styles.
extension type FRatingSizeStyles(
  FVariants<FRatingSizeVariantConstraint, FRatingSizeVariant, FRatingStyle, FRatingStyleDelta> _,
) implements FVariants<FRatingSizeVariantConstraint, FRatingSizeVariant, FRatingStyle, FRatingStyleDelta> {
  /// Creates [FRatingSizeStyles] that inherit their properties.
  factory inherit({required FColors colors, required FTypography typography, required FStyle style}) {
    final md = FRatingStyle.inherit(colors: colors, style: style, iconSize: typography.body.md.fontSize!);
    return FRatingSizeStyles(
      FVariants(
        md,
        variants: {
          [.xs]: FRatingStyle.inherit(colors: colors, style: style, iconSize: typography.body.xs.fontSize!),
          [.sm]: FRatingStyle.inherit(colors: colors, style: style, iconSize: typography.body.sm.fontSize!),
          [.md]: md,
          [.lg]: FRatingStyle.inherit(colors: colors, style: style, iconSize: typography.body.lg.fontSize!),
          [.xl]: FRatingStyle.inherit(colors: colors, style: style, iconSize: typography.body.xl.fontSize!),
        },
      ),
    );
  }

  /// The extra small rating style.
  FRatingStyle get xs => resolve({FRatingSizeVariant.xs});

  /// The small rating style.
  FRatingStyle get sm => resolve({FRatingSizeVariant.sm});

  /// The medium (default) rating style.
  FRatingStyle get md => resolve({FRatingSizeVariant.md});

  /// The large rating style.
  FRatingStyle get lg => resolve({FRatingSizeVariant.lg});

  /// The extra large rating style.
  FRatingStyle get xl => resolve({FRatingSizeVariant.xl});
}

/// The [FRating]'s style.
class FRatingStyle({
  /// The icon's style.
  @override
  required final FVariants<FTappableVariantConstraint, FTappableVariant, IconThemeData, IconThemeDataDelta> iconStyle,

  /// The focused outline style.
  @override required final FFocusedOutlineStyle focusedOutlineStyle,

  /// The spacing between rating icons. Defaults to zero.
  @override final double spacing = 0,
}) with Diagnosticable, _$FRatingStyleFunctions {
  /// Creates an [FRatingStyle].
  this : assert(0 <= spacing && spacing < double.infinity, 'spacing must be >= 0');

  /// Creates an [FRatingStyle] that inherits its properties.
  new inherit({required FColors colors, required FStyle style, required double iconSize})
      : this(
    iconStyle: FVariants.from(
      IconThemeData(color: colors.mutedForeground, size: iconSize),
      variants: {
        [.selected]: .delta(color: colors.primary),
        [.disabled]: .delta(color: colors.disable(colors.mutedForeground)),
        [.selected.and(.disabled)]: .delta(color: colors.disable(colors.primary)),
      },
    ),
    focusedOutlineStyle: style.focusedOutlineStyle,
  );
}
