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
  /// The controlled rating, between zero and [count]. A null value lets this widget manage the rating.
  ///
  /// Fractional values partially fill an icon.
  final double? value;

  /// The initial rating when [value] is null. Defaults to zero.
  final double defaultValue;

  /// The number of rating icons. Defaults to 5.
  final int count;

  /// Called when the user selects a different rating.
  final ValueChanged<double>? onChange;

  /// The number of selectable steps per icon. Defaults to one, or two when [halfFilledIcon] is provided.
  final int fractions;

  /// Whether this rating only displays a value. Defaults to false.
  final bool readOnly;

  /// Whether selecting the current rating again clears it to zero. Defaults to false.
  final bool allowClear;

  /// Whether to highlight only the icon at the current rating. Defaults to false.
  final bool highlightSelectedOnly;

  /// The icon size in logical pixels. Defaults to the size specified by [style].
  final double? size;

  /// The color of filled symbols. Defaults to the color specified by [style].
  final Color? color;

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

  /// A custom icon for exactly half a rating step. Providing it enables half-step selection.
  final Widget? halfFilledIcon;

  /// Builds the empty icon for each one-based position, overriding [emptyIcon].
  final Widget Function(int position)? emptyIconBuilder;

  /// Builds the filled icon for each one-based position, overriding [filledIcon].
  final Widget Function(int position)? filledIconBuilder;

  /// Formats a rating for assistive technologies.
  final String Function(double value)? getSymbolLabel;

  /// Called when the preview changes. Receives null when the preview ends.
  final ValueChanged<double?>? onHover;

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
  /// Throws [AssertionError] if [count], [fractions], or [size] is invalid, or a rating is outside zero to [count].
  const new({
    this.value,
    this.defaultValue = 0,
    this.count = 5,
    int? fractions,
    this.onChange,
    this.onHover,
    this.enabled = true,
    this.readOnly = false,
    this.allowClear = false,
    this.highlightSelectedOnly = false,
    this.size,
    this.color,
    this.style = const .context(),
    this.filledIcon = const _RatingStar(true),
    this.emptyIcon = const _RatingStar(false),
    this.halfFilledIcon,
    this.emptyIconBuilder,
    this.filledIconBuilder,
    this.getSymbolLabel,
    this.semanticsLabel,
    this.autofocus = false,
    this.focusNode,
    this.onFocusChange,
    this.onHoverChange,
    super.key,
  }) : assert(count > 0, 'count must be positive'),
       assert(fractions == null || fractions > 0, 'fractions must be positive'),
       assert(size == null || (0 < size && size < double.infinity), 'size must be finite and positive'),
       assert(value == null || (0 <= value && value <= count), 'value must be between zero and count'),
       assert(0 <= defaultValue && defaultValue <= count, 'defaultValue must be between zero and count'),
       fractions = fractions ?? (halfFilledIcon == null ? 1 : 2);

  @override
  State<FRating> createState() => _FRatingState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('defaultValue', defaultValue))
      ..add(IntProperty('count', count))
      ..add(IntProperty('fractions', fractions))
      ..add(ObjectFlagProperty.has('onChange', onChange))
      ..add(ObjectFlagProperty.has('onHover', onHover))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'read-only'))
      ..add(FlagProperty('allowClear', value: allowClear, ifTrue: 'allows clearing'))
      ..add(FlagProperty('highlightSelectedOnly', value: highlightSelectedOnly, ifTrue: 'highlights selected only'))
      ..add(DoubleProperty('size', size))
      ..add(ColorProperty('color', color))
      ..add(DiagnosticsProperty('style', style))
      ..add(ObjectFlagProperty.has('emptyIconBuilder', emptyIconBuilder))
      ..add(ObjectFlagProperty.has('filledIconBuilder', filledIconBuilder))
      ..add(ObjectFlagProperty.has('getSymbolLabel', getSymbolLabel))
      ..add(StringProperty('semanticsLabel', semanticsLabel))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DiagnosticsProperty('focusNode', focusNode))
      ..add(ObjectFlagProperty.has('onFocusChange', onFocusChange))
      ..add(ObjectFlagProperty.has('onHoverChange', onHoverChange));
  }
}

class _FRatingState extends State<FRating> {
  late double _value;
  double? _preview;

  double get _rating => (widget.value ?? _value).clamp(0, widget.count.toDouble());

  bool get _interactive => widget.enabled && !widget.readOnly && (widget.value == null || widget.onChange != null);

  @override
  void initState() {
    super.initState();
    _value = widget.defaultValue;
  }

  @override
  void didUpdateWidget(covariant FRating oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value == null) {
      _value = (oldWidget.value ?? _value).clamp(0, widget.count.toDouble());
    }
    if (!_interactive || oldWidget.count != widget.count || oldWidget.fractions != widget.fractions) {
      _preview = null;
    }
  }

  void _change(double value) {
    final changed = value != _rating;
    _showPreview(null);
    if (changed) {
      if (widget.value == null) {
        setState(() => _value = value);
      }
      widget.onChange?.call(value);
    }
  }

  void _select(double value) {
    final currentStep = (_rating * widget.fractions).round() / widget.fractions;
    _change(widget.allowClear && value == currentStep ? 0 : value);
  }

  void _showPreview(double? value) {
    if (_preview != value) {
      setState(() => _preview = value);
      widget.onHover?.call(value);
    }
  }

  double _adjacent(double value, {required bool increase}) {
    final fractions = widget.fractions;
    final steps = value * fractions;
    final rounded = steps.round();
    final aligned = rounded / fractions == value;
    if (increase) {
      return ((aligned ? rounded : steps.floor()) + 1) / fractions;
    }
    return ((aligned ? rounded : steps.ceil()) - 1) / fractions;
  }

  @override
  Widget build(BuildContext context) {
    final interactive = _interactive;
    final rtl = Directionality.of(context) == .rtl;
    final style = widget.style(context.theme.ratingStyle);
    final animate = context.accessibility.motion == .all;
    final fractions = widget.fractions;
    final value = _rating;
    final increased = _adjacent(value, increase: true);
    final decreased = _adjacent(value, increase: false);
    final displayed = _preview ?? value;
    final whole = displayed.floor();
    final fraction = displayed - whole;
    final target = displayed.ceil() - 1;
    final variants = {if (!widget.enabled) FTappableVariant.disabled};
    final emptyTheme = style.iconStyle.resolve(variants).copyWith(size: widget.size);
    final filledTheme = style.iconStyle
        .resolve({...variants, FTappableVariant.selected})
        .copyWith(color: widget.color, size: widget.size);
    final half = widget.halfFilledIcon == null ? null : IconTheme(data: filledTheme, child: widget.halfFilledIcon!);

    String describe(double value) => widget.getSymbolLabel?.call(value) ?? '$value / ${widget.count}';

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
      final selected = index < whole && (!widget.highlightSelectedOnly || index == target);

      return _RatingItem(
        position: position,
        rtl: rtl,
        fractions: fractions,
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
            LogicalKeyboardKey.enter || LogicalKeyboardKey.space when widget.allowClear => 0.0,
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
  required final int fractions,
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
                final step = width <= 0 ? fractions : (fromStart / width * fractions).floor() + 1;
                return ((position - 1) * fractions + step.clamp(1, fractions)) / fractions;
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
      ..add(IntProperty('fractions', fractions))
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

/// The style of an [FRating].
class FRatingStyle({
  /// The icon theme for each rating icon. The filled portion uses [FTappableVariant.selected].
  @override
  required final FVariants<FTappableVariantConstraint, FTappableVariant, IconThemeData, IconThemeDataDelta> iconStyle,

  /// The outline displayed when the rating has keyboard focus.
  @override required final FFocusedOutlineStyle focusedOutlineStyle,

  /// The spacing between rating icons. Defaults to zero.
  @override final double spacing = 0,
}) with Diagnosticable, _$FRatingStyleFunctions {
  /// Creates an [FRatingStyle].
  this : assert(0 <= spacing && spacing < double.infinity, 'spacing must be finite and non-negative');

  /// Creates an [FRatingStyle] that inherits from the given theme.
  new inherit({required FColors colors, required FStyle style})
    : this(
        iconStyle: FVariants.from(
          IconThemeData(
            color: colors.brightness == .light ? const Color(0xFFD4D4D4) : colors.mutedForeground,
            size: 18,
          ),
          variants: {
            [.selected]: const .delta(color: Color(0xFFFAB005)),
            [.disabled]: const .delta(opacity: 0.5),
            [.selected.and(.disabled)]: const .delta(color: Color(0xFFFAB005), opacity: 0.5),
          },
        ),
        focusedOutlineStyle: style.focusedOutlineStyle,
      );
}
