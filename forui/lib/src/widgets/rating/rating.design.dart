// GENERATED CODE - DO NOT MODIFY BY HAND

// dart format width=120
// coverage:ignore-file

part of 'rating.dart';

// **************************************************************************
// DesignGenerator
// **************************************************************************

/// Represents a combination of variants.
///
/// See also:
/// * [FRatingSizeVariant], which represents individual variants.
extension type const FRatingSizeVariantConstraint._(FVariantConstraint _) implements FVariantConstraint {
  /// Creates a [FRatingSizeVariantConstraint] that negates [variant].
  factory not(FRatingSizeVariant variant) => FRatingSizeVariantConstraint._(Not(variant));

  /// The extra small rating size. Defaults to `typography.body.xs.fontSize`:
  /// * Desktop: 12.
  /// * Touch: 14.
  static const xs = FRatingSizeVariant.xs;

  /// The small rating size. Defaults to `typography.body.sm.fontSize`:
  /// * Desktop: 14.
  /// * Touch: 16.
  static const sm = FRatingSizeVariant.sm;

  /// The medium (default) rating size. Defaults to `typography.body.md.fontSize`:
  /// * Desktop: 16.
  /// * Touch: 18.
  static const md = FRatingSizeVariant.md;

  /// The large rating size. Defaults to `typography.body.lg.fontSize`:
  /// * Desktop: 18.
  /// * Touch: 20.
  static const lg = FRatingSizeVariant.lg;

  /// The extra large rating size. Defaults to `typography.body.xl.fontSize`:
  /// * Desktop: 20.
  /// * Touch: 22.
  static const xl = FRatingSizeVariant.xl;

  /// A platform variant that matches all touch-based platforms, [android], [iOS] and [fuchsia].
  static const touch = FRatingSizeVariant._(Touch());

  /// A platform variant that matches all desktop-based platforms, [windows], [macOS] and [linux].
  static const desktop = FRatingSizeVariant._(Desktop());

  /// The Android platform variant.
  static const android = FRatingSizeVariant.android;

  /// The iOS platform variant.
  static const iOS = FRatingSizeVariant.iOS;

  /// The Fuchsia platform variant.
  static const fuchsia = FRatingSizeVariant.fuchsia;

  /// The Windows platform variant.
  static const windows = FRatingSizeVariant.windows;

  /// The macOS platform variant.
  static const macOS = FRatingSizeVariant.macOS;

  /// The Linux platform variant.
  static const linux = FRatingSizeVariant.linux;

  /// The web platform variant.
  static const web = FRatingSizeVariant.web;

  /// Combines this with [other] using a logical AND operation.
  FRatingSizeVariantConstraint and(FRatingSizeVariantConstraint other) =>
      FRatingSizeVariantConstraint._(And(this, other));
}

/// Represents a variant.
///
/// Each variant has a tier that determines its specificity. Higher tiers take precedence during resolution.
///
/// See also:
/// * [FRatingSizeVariantConstraint], which represents combinations of variants.
extension type const FRatingSizeVariant._(FVariant _) implements FRatingSizeVariantConstraint, FVariant {
  /// The extra small rating size. Defaults to `typography.body.xs.fontSize`:
  /// * Desktop: 12.
  /// * Touch: 14.
  static const xs = FRatingSizeVariant._(.new(1, 'xs'));

  /// The small rating size. Defaults to `typography.body.sm.fontSize`:
  /// * Desktop: 14.
  /// * Touch: 16.
  static const sm = FRatingSizeVariant._(.new(1, 'sm'));

  /// The medium (default) rating size. Defaults to `typography.body.md.fontSize`:
  /// * Desktop: 16.
  /// * Touch: 18.
  static const md = FRatingSizeVariant._(.new(1, 'md'));

  /// The large rating size. Defaults to `typography.body.lg.fontSize`:
  /// * Desktop: 18.
  /// * Touch: 20.
  static const lg = FRatingSizeVariant._(.new(1, 'lg'));

  /// The extra large rating size. Defaults to `typography.body.xl.fontSize`:
  /// * Desktop: 20.
  /// * Touch: 22.
  static const xl = FRatingSizeVariant._(.new(1, 'xl'));

  /// The Android platform variant.
  static const android = FRatingSizeVariant._(FPlatformVariant.android);

  /// The iOS platform variant.
  static const iOS = FRatingSizeVariant._(FPlatformVariant.iOS);

  /// The Fuchsia platform variant.
  static const fuchsia = FRatingSizeVariant._(FPlatformVariant.fuchsia);

  /// The Windows platform variant.
  static const windows = FRatingSizeVariant._(FPlatformVariant.windows);

  /// The macOS platform variant.
  static const macOS = FRatingSizeVariant._(FPlatformVariant.macOS);

  /// The Linux platform variant.
  static const linux = FRatingSizeVariant._(FPlatformVariant.linux);

  /// The web platform variant.
  static const web = FRatingSizeVariant._(FPlatformVariant.web);
}

/// Provides [copyWith] and [lerp] methods.
extension $FRatingStyleTransformations on FRatingStyle {
  /// Returns a copy of this [FRatingStyle] with the given properties replaced.
  ///
  /// See [customizing widget styles](https://forui.dev/docs/guides/customizing-widget-styles).
  ///
  /// ## Parameters
  /// * [FRatingStyle.iconStyle] - The icon's style.
  /// * [FRatingStyle.focusedOutlineStyle] - The focused outline style.
  /// * [FRatingStyle.spacing] - The spacing between rating icons.
  @useResult
  FRatingStyle copyWith({
    FVariantsDelta<FTappableVariantConstraint, FTappableVariant, IconThemeData, IconThemeDataDelta>? iconStyle,
    FFocusedOutlineStyleDelta? focusedOutlineStyle,
    double? spacing,
  }) => .new(
    iconStyle: iconStyle?.call(this.iconStyle) ?? this.iconStyle,
    focusedOutlineStyle: focusedOutlineStyle?.call(this.focusedOutlineStyle) ?? this.focusedOutlineStyle,
    spacing: spacing ?? this.spacing,
  );

  /// Linearly interpolate between this and another [FRatingStyle] using the given factor [t].
  @useResult
  FRatingStyle lerp(FRatingStyle other, double t) => .new(
    iconStyle: .lerpIconThemeData(iconStyle, other.iconStyle, t),
    focusedOutlineStyle: focusedOutlineStyle.lerp(other.focusedOutlineStyle, t),
    spacing: lerpDouble(spacing, other.spacing, t) ?? spacing,
  );
}

mixin _$FRatingStyleFunctions on Diagnosticable implements FRatingStyleDelta {
  /// Returns itself.
  @override
  FRatingStyle call(Object _) => this as FRatingStyle;

  FVariants<FTappableVariantConstraint, FTappableVariant, IconThemeData, IconThemeDataDelta> get iconStyle;
  FFocusedOutlineStyle get focusedOutlineStyle;
  double get spacing;
  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('iconStyle', iconStyle, level: .debug))
      ..add(DiagnosticsProperty('focusedOutlineStyle', focusedOutlineStyle, level: .debug))
      ..add(DoubleProperty('spacing', spacing, level: .debug));
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FRatingStyle &&
          runtimeType == other.runtimeType &&
          iconStyle == other.iconStyle &&
          focusedOutlineStyle == other.focusedOutlineStyle &&
          spacing == other.spacing);

  @override
  int get hashCode => iconStyle.hashCode ^ focusedOutlineStyle.hashCode ^ spacing.hashCode;
}

/// A delta that applies modifications to a [FRatingStyle].
///
/// A [FRatingStyle] is itself a [FRatingStyleDelta].
abstract class FRatingStyleDelta with Delta {
  /// Creates a partial modification of a [FRatingStyle].
  ///
  /// ## Parameters
  /// * [FRatingStyle.iconStyle] - The icon's style.
  /// * [FRatingStyle.focusedOutlineStyle] - The focused outline style.
  /// * [FRatingStyle.spacing] - The spacing between rating icons.
  const factory delta({
    FVariantsDelta<FTappableVariantConstraint, FTappableVariant, IconThemeData, IconThemeDataDelta>? iconStyle,
    FFocusedOutlineStyleDelta? focusedOutlineStyle,
    double? spacing,
  }) = _FRatingStyleDelta;

  /// Creates a delta that returns the [FRatingStyle] in the current context.
  const factory context() = _FRatingStyleContext;

  @override
  FRatingStyle call(covariant FRatingStyle value);
}

class _FRatingStyleDelta implements FRatingStyleDelta {
  const new({this.iconStyle, this.focusedOutlineStyle, this.spacing});

  final FVariantsDelta<FTappableVariantConstraint, FTappableVariant, IconThemeData, IconThemeDataDelta>? iconStyle;

  final FFocusedOutlineStyleDelta? focusedOutlineStyle;

  final double? spacing;

  @override
  FRatingStyle call(FRatingStyle original) => FRatingStyle(
    iconStyle: iconStyle?.call(original.iconStyle) ?? original.iconStyle,
    focusedOutlineStyle: focusedOutlineStyle?.call(original.focusedOutlineStyle) ?? original.focusedOutlineStyle,
    spacing: spacing ?? original.spacing,
  );
}

class _FRatingStyleContext implements FRatingStyleDelta {
  const new();

  @override
  FRatingStyle call(FRatingStyle original) => original;
}
