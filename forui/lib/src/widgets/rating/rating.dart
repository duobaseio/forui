import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:meta/meta.dart';

import 'package:forui/forui.dart';
import 'package:forui/src/foundation/annotations.dart';
import 'package:forui/src/theme/variant.dart';
import 'package:forui/src/widgets/rating/rating_control.dart';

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

/// Builds a rating icon at a one-based position.
typedef FRatingIconBuilder = Widget Function(BuildContext context, FRatingStyle style, int position);

/// A row of icons used to display and select a rating.
///
/// See:
/// * https://forui.dev/docs/widgets/form/rating for working examples.
/// * [FRatingStyle] for customizing a rating's appearance.
class FRating extends StatefulWidget {
  /// Builds a filled star.
  static Widget defaultFilledIconBuilder(BuildContext context, FRatingStyle style, int position) =>
      const _RatingStar(true);

  /// Builds an outlined star.
  static Widget defaultEmptyIconBuilder(BuildContext context, FRatingStyle style, int position) =>
      const _RatingStar(false);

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

  /// Whether this rating only displays a value. Defaults to false.
  final bool readOnly;

  /// Whether selecting the current rating again clears it to zero. Defaults to false.
  final bool clearable;

  /// Builds the filled icon. Defaults to [defaultFilledIconBuilder].
  final FRatingIconBuilder filledIconBuilder;

  /// Builds the empty icon. Defaults to [defaultEmptyIconBuilder].
  final FRatingIconBuilder emptyIconBuilder;

  /// Builds an exactly half-filled icon. By default, fractional values clip the filled and empty icons.
  final FRatingIconBuilder? halfFilledIconBuilder;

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
  /// Throws [AssertionError] if [count] is not positive.
  const new({
    this.control = const .managed(),
    this.size = .md,
    this.style = const .context(),
    this.count = 5,
    this.readOnly = false,
    this.clearable = false,
    this.filledIconBuilder = defaultFilledIconBuilder,
    this.emptyIconBuilder = defaultEmptyIconBuilder,
    this.halfFilledIconBuilder,
    this.semanticsLabel,
    this.semanticValueFormatterCallback,
    this.onPreviewChange,
    this.enabled = true,
    this.autofocus = false,
    this.focusNode,
    this.onFocusChange,
    this.onHoverChange,
    super.key,
  }) : assert(count > 0, 'count must be positive');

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
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'read-only'))
      ..add(FlagProperty('clearable', value: clearable, ifTrue: 'allows clearing'))
      ..add(ObjectFlagProperty.has('filledIconBuilder', filledIconBuilder))
      ..add(ObjectFlagProperty.has('emptyIconBuilder', emptyIconBuilder))
      ..add(ObjectFlagProperty.has('halfFilledIconBuilder', halfFilledIconBuilder))
      ..add(StringProperty('semanticsLabel', semanticsLabel))
      ..add(ObjectFlagProperty.has('semanticValueFormatterCallback', semanticValueFormatterCallback))
      ..add(ObjectFlagProperty.has('onPreviewChange', onPreviewChange))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DiagnosticsProperty('focusNode', focusNode))
      ..add(ObjectFlagProperty.has('onFocusChange', onFocusChange))
      ..add(ObjectFlagProperty.has('onHoverChange', onHoverChange));
  }
}

class _FRatingState extends State<FRating> {
  late ValueNotifier<double> _controller;
  double? _preview;

  double get _rating => _controller.value.clamp(0, widget.count.toDouble());

  bool get _interactive => widget.enabled && !widget.readOnly && widget.control.isInteractive();

  @override
  void initState() {
    super.initState();
    _controller = widget.control.create(_handleChange);
  }

  @override
  void didUpdateWidget(covariant FRating oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller = widget.control.update(oldWidget.control, _controller, _handleChange).$1;
    if (!_interactive ||
        oldWidget.count != widget.count ||
        oldWidget.control.selectionStep() != widget.control.selectionStep()) {
      _preview = null;
    }
  }

  @override
  void dispose() {
    widget.control.dispose(_controller, _handleChange);
    super.dispose();
  }

  void _handleChange() {
    setState(() {});
    if (widget.control case FRatingManagedControl(:final onChange?)) {
      onChange(_controller.value);
    }
  }

  void _change(double value) {
    _showPreview(null);
    if (value != _rating) {
      _controller.value = value;
    }
  }

  void _select(double value) =>
      _change(widget.clearable && (value - _rating).abs() < precisionErrorTolerance ? 0 : value);

  void _showPreview(double? value) {
    if (_preview != value) {
      setState(() => _preview = value);
      widget.onPreviewChange?.call(value);
    }
  }

  double _adjacent(double value, {required bool increase}) {
    final step = widget.control.selectionStep(keyboardRange: widget.count);
    final steps = value / step;
    final next = increase
        ? (steps + precisionErrorTolerance).floor() + 1
        : (steps - precisionErrorTolerance).ceil() - 1;
    return (next * step).clamp(0, widget.count.toDouble());
  }

  @override
  Widget build(BuildContext context) {
    final interactive = _interactive;
    final rtl = Directionality.of(context) == .rtl;
    final style = widget.style(context.theme.ratingStyles.resolve({widget.size, context.platformVariant}));
    final animate = context.accessibility.motion == .all;
    final step = widget.control.selectionStep();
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

    String describe(double value) => widget.semanticValueFormatterCallback?.call(value) ?? '$value / ${widget.count}';

    Widget item(int index) {
      final position = index + 1;
      final empty = IconTheme(data: emptyTheme, child: widget.emptyIconBuilder(context, style, position));
      final filled = IconTheme(data: filledTheme, child: widget.filledIconBuilder(context, style, position));
      final half = switch (widget.halfFilledIconBuilder) {
        final builder? => IconTheme(data: filledTheme, child: builder(context, style, position)),
        null => null,
      };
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

      return _RatingItem(
        position: position,
        rtl: rtl,
        step: step,
        count: widget.count,
        spacing: position < widget.count ? style.spacing : 0,
        onPreview: _showPreview,
        onChange: interactive ? _select : null,
        child: AnimatedScale(
          // Keep the hit area stable when the preview switches between different icons.
          scale: _preview != null && index == target && animate ? 1.1 : 1,
          duration: animate ? const Duration(milliseconds: 100) : .zero,
          child: IndexedStack(
            alignment: .center,
            index: isPartial ? 2 : (index < whole ? 1 : 0),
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
      increasedValue: interactive && increased > value ? describe(increased) : null,
      decreasedValue: interactive && decreased < value ? describe(decreased) : null,
      onIncrease: interactive && increased > value ? () => _change(increased) : null,
      onDecrease: interactive && decreased < value ? () => _change(decreased) : null,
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
          _change(next);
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
  required final double step,
  required final int count,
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
                final fraction = width <= 0 ? 1.0 : (fromStart / width).clamp(0.0, 1.0);
                final value = position - 1 + fraction;
                final steps = fraction == 1 ? (value / step).ceil() : (value / step).floor() + 1;
                return (steps * step).clamp(0, count.toDouble());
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
      ..add(DoubleProperty('step', step))
      ..add(IntProperty('count', count))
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
    final IconThemeData(color: color!, size: size!, :opacity) = IconTheme.of(context);
    return CustomPaint(
      size: Size.square(size),
      painter: _RatingStarPainter(color.withValues(alpha: color.a * (opacity ?? 1)), filled),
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
