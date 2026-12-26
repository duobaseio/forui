import 'dart:math';
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:meta/meta.dart';

import 'package:forui/forui.dart';
import 'package:forui/src/foundation/annotations.dart';
import 'package:forui/src/theme/variant.dart';
import 'package:forui/src/widgets/rating/rating_controller.dart';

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

/// A builder for a [FRating]'s icon.
typedef FRatingIconBuilder = Widget Function(BuildContext context, FRatingStyle style, int index);

/// A row of icons used to display and select a rating.
///
/// See:
/// * https://forui.dev/docs/widgets/form/rating for working examples.
/// * [FRatingStyle] for customizing a rating's appearance.
class FRating extends StatefulWidget {
  /// The default filled icon builder.
  static Widget defaultFilledIconBuilder(BuildContext _, FRatingStyle _, int _) => const _Star(true);

  /// The default empty icon builder.
  static Widget defaultEmptyIconBuilder(BuildContext _, FRatingStyle _, int _) => const _Star(false);

  /// Defines how the rating's value is controlled. Defaults to [FRatingControl.managed].
  ///
  /// Fractional values partially fill an icon.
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

  /// Whether this rating only displays a value. Defaults to false.
  final bool readOnly;

  /// Whether selecting the current rating again clears it to zero. Defaults to false.
  final bool clearable;

  /// The filled icon's builder. Defaults to [defaultFilledIconBuilder].
  final FRatingIconBuilder filledIconBuilder;

  /// The empty icon's builder. Defaults to [defaultEmptyIconBuilder].
  final FRatingIconBuilder emptyIconBuilder;

  /// The half-filled icon's builder. Defaults to clipping the filled icon over the empty icon.
  final FRatingIconBuilder? halfIconBuilder;

  /// {@macro forui.foundation.doc_templates.semanticsLabel}
  final String? semanticsLabel;

  /// Formats a rating for assistive technologies.
  final String Function(double value)? semanticValueFormatterCallback;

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

  /// Called when the preview changes. Receives null when the preview ends.
  final ValueChanged<double?>? onPreviewChange;

  /// Creates a [FRating].
  const new({
    this.control = const .managed(),
    this.size = .md,
    this.style = const .context(),
    this.readOnly = false,
    this.clearable = false,
    this.filledIconBuilder = defaultFilledIconBuilder,
    this.emptyIconBuilder = defaultEmptyIconBuilder,
    this.halfIconBuilder,
    this.semanticsLabel,
    this.semanticValueFormatterCallback,
    this.enabled = true,
    this.autofocus = false,
    this.focusNode,
    this.onFocusChange,
    this.onHoverChange,
    this.onPreviewChange,
    super.key,
  });

  @override
  State<FRating> createState() => _FRatingState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('control', control))
      ..add(DiagnosticsProperty('size', size))
      ..add(DiagnosticsProperty('style', style))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
      ..add(FlagProperty('clearable', value: clearable, ifTrue: 'clearable'))
      ..add(ObjectFlagProperty.has('filledIconBuilder', filledIconBuilder))
      ..add(ObjectFlagProperty.has('emptyIconBuilder', emptyIconBuilder))
      ..add(ObjectFlagProperty.has('halfIconBuilder', halfIconBuilder))
      ..add(StringProperty('semanticsLabel', semanticsLabel))
      ..add(ObjectFlagProperty.has('semanticValueFormatterCallback', semanticValueFormatterCallback))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DiagnosticsProperty('focusNode', focusNode))
      ..add(ObjectFlagProperty.has('onFocusChange', onFocusChange))
      ..add(ObjectFlagProperty.has('onHoverChange', onHoverChange))
      ..add(ObjectFlagProperty.has('onPreviewChange', onPreviewChange));
  }
}

class _FRatingState extends State<FRating> {
  late FRatingController _controller;
  double? _preview;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.control.create(_handleOnChange);
  }

  @override
  void didUpdateWidget(covariant FRating old) {
    super.didUpdateWidget(old);
    _controller = widget.control.update(old.control, _controller, _handleOnChange).$1;
    if (!widget.enabled || widget.readOnly) {
      _preview = null;
    }
  }

  @override
  void dispose() {
    widget.control.dispose(_controller, _handleOnChange);
    super.dispose();
  }

  void _handleOnChange() {
    if (widget.control case FRatingManagedControl(:final onChange?)) {
      onChange(_controller.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final interactive = widget.enabled && !widget.readOnly;
    final ltr = Directionality.of(context) == .ltr;
    final style = widget.style(context.theme.ratingStyles.resolve({widget.size, context.platformVariant}));
    final animate = context.accessibility.motion == .all;
    final variants = {if (!widget.enabled) FTappableVariant.disabled};
    final emptyTheme = style.iconStyle.resolve(variants);
    final filledTheme = style.iconStyle.resolve({...variants, FTappableVariant.selected});

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final max = _controller.max;
        final divisions = _controller.divisions;
        final value = _controller.value;
        final increased = _adjacent(value, increase: true);
        final decreased = _adjacent(value, increase: false);
        final displayed = min(_preview ?? value, max.toDouble());
        final whole = displayed.floor();
        final fraction = displayed - whole;
        final target = displayed.ceil() - 1;

        Widget item(int index) {
          final position = index + 1;
          final empty = IconTheme(data: emptyTheme, child: widget.emptyIconBuilder(context, style, index));
          final filled = IconTheme(data: filledTheme, child: widget.filledIconBuilder(context, style, index));
          final half = switch (widget.halfIconBuilder) {
            final builder? => IconTheme(data: filledTheme, child: builder(context, style, index)),
            null => null,
          };
          final isPartial = index == whole && fraction > 0;
          final partial = !isPartial || (fraction == 0.5 && half != null)
              ? half
              : Stack(
                  alignment: .center,
                  children: [
                    ClipRect(clipper: _Clip(1 - fraction, !ltr), child: empty),
                    ClipRect(clipper: _Clip(fraction, ltr), child: filled),
                  ],
                );
          final selected = index < whole;

          final icon = AnimatedScale(
            // Keep the hit area stable when the preview switches between different icons.
            scale: _preview != null && index == target && animate ? 1.1 : 1,
            duration: animate ? const Duration(milliseconds: 100) : .zero,
            child: IndexedStack(
              alignment: .center,
              index: isPartial ? 2 : (selected ? 1 : 0),
              children: [empty, filled, ?partial, if (partial != half) ?half],
            ),
          );

          if (!interactive) {
            return icon;
          }

          return _Rating(
            ltr: ltr,
            divisions: divisions,
            position: position,
            onChange: _select,
            onPreview: _showPreview,
            child: icon,
          );
        }

        return Semantics(
          container: true,
          slider: interactive,
          enabled: widget.enabled,
          label: widget.semanticsLabel,
          value: describe(value),
          increasedValue: interactive && increased <= max ? describe(increased) : null,
          decreasedValue: interactive && decreased >= 0 ? describe(decreased) : null,
          onIncrease: interactive && increased <= max ? () => _change(increased) : null,
          onDecrease: interactive && decreased >= 0 ? () => _change(decreased) : null,
          child: Focus(
            autofocus: interactive && widget.autofocus,
            canRequestFocus: interactive,
            descendantsAreFocusable: false,
            focusNode: widget.focusNode,
            onFocusChange: (focused) {
              setState(() => _focused = focused);
              widget.onFocusChange?.call(focused);
            },
            onKeyEvent: (node, event) {
              if (!interactive || event is KeyUpEvent) {
                return .ignored;
              }

              final next = switch (event.logicalKey) {
                .arrowRight => _adjacent(_controller.value, increase: ltr),
                .arrowLeft => _adjacent(_controller.value, increase: !ltr),
                .arrowUp => _adjacent(_controller.value, increase: true),
                .arrowDown => _adjacent(_controller.value, increase: false),
                .home => 0.0,
                .end => max.toDouble(),
                .enter || .space when widget.clearable => 0.0,
                _ => null,
              };

              if (next == null) {
                return .ignored;
              }

              _change(next.clamp(0, max.toDouble()));
              return .handled;
            },
            child: FFocusedOutline(
              style: style.focusedOutlineStyle,
              focused: interactive && _focused && context.accessibility.focusHighlight,
              child: MouseRegion(
                onEnter: (_) => widget.onHoverChange?.call(true),
                onExit: (_) {
                  _showPreview(null);
                  widget.onHoverChange?.call(false);
                },
                child: ExcludeSemantics(
                  child: Row(
                    mainAxisSize: .min,
                    spacing: style.spacing,
                    children: [for (var index = 0; index < max; index++) item(index)],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String describe(double value) => widget.semanticValueFormatterCallback?.call(value) ?? '$value / ${_controller.max}';

  double _adjacent(double value, {required bool increase}) {
    final divisions = _controller.divisions;
    final steps = value * divisions;
    final rounded = steps.round();
    final aligned = rounded / divisions == value;
    if (increase) {
      return ((aligned ? rounded : steps.floor()) + 1) / divisions;
    }
    return ((aligned ? rounded : steps.ceil()) - 1) / divisions;
  }

  void _select(double value) {
    final divisions = _controller.divisions;
    final currentStep = (_controller.value * divisions).round() / divisions;
    _change(widget.clearable && value == currentStep ? 0 : value);
  }

  void _change(double value) {
    final changed = value != _controller.value;
    _showPreview(null);
    if (changed) {
      _controller.value = value;
    }
  }

  void _showPreview(double? value) {
    if (_preview != value) {
      setState(() => _preview = value);
      widget.onPreviewChange?.call(value);
    }
  }
}

class const _Rating({
  required final bool ltr,
  required final int divisions,
  required final int position,
  required final ValueChanged<double> onChange,
  required final ValueChanged<double> onPreview,
  required final Widget child,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    double rating(Offset offset) {
      final width = context.size!.width;
      final fromStart = ltr ? offset.dx : width - offset.dx;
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
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('ltr', value: ltr, ifTrue: 'LTR', ifFalse: 'RTL'))
      ..add(IntProperty('divisions', divisions))
      ..add(IntProperty('position', position))
      ..add(ObjectFlagProperty.has('onChange', onChange))
      ..add(ObjectFlagProperty.has('onPreview', onPreview));
  }
}

class const _Clip(final double fraction, final bool ltr) extends CustomClipper<Rect> {
  @override
  Rect getClip(Size size) {
    final width = size.width * fraction;
    return .fromLTWH(ltr ? 0 : size.width - width, 0, width, size.height);
  }

  @override
  bool shouldReclip(covariant _Clip old) => fraction != old.fraction || ltr != old.ltr;
}

class const _Star(final bool filled) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final IconThemeData(:color, :size, :opacity) = IconTheme.of(context);
    return CustomPaint(
      size: .square(size!),
      painter: _Painter(color!.withValues(alpha: color.a * (opacity ?? 1)), filled),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('filled', value: filled, ifTrue: 'filled'));
  }
}

class const _Painter(final Color color, final bool filled) extends CustomPainter {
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
  bool shouldRepaint(covariant _Painter old) => color != old.color || filled != old.filled;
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
