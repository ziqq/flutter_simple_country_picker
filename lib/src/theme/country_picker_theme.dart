/*
 * Author: Anton Ustinoff <https://github.com/ziqq> | <a.a.ustinoff@gmail.com>
 * Date: 24 June 2024
 */

import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_simple_country_picker/src/constant/constants.dart';
import 'package:material_ui/material_ui.dart';

/// {@template country_picker_theme}
/// Visual configuration for all `flutter_simple_country_picker` widgets.
///
/// Register it as a [ThemeExtension] in your [MaterialApp]:
///
/// ```dart
/// MaterialApp(
///   theme: ThemeData(
///     extensions: [
///       CountryPickerTheme(
///         backgroundColor: Colors.white,
///         onBackgroundColor: const Color(0xFFF2F2F7),
///         accentColor: Colors.blue,
///         baseCornerRadius: 16,
///         flagSize: 22,
///         textStyle: const TextStyle(fontSize: 16),
///       ),
///     ],
///   ),
/// );
/// ```
///
/// Retrieve the active theme from any widget:
///
/// ```dart
/// final pickerTheme = CountryPickerTheme.of(context);
/// ```
///
/// Picker widgets resolve omitted properties from the package palette, ambient
/// text styles, and default dimensions.
///
/// [baseCornerRadius] controls input fields; [sheetCornerRadius] controls sheets.
/// {@endtemplate}
@immutable
class CountryPickerTheme extends ThemeExtension<CountryPickerTheme>
    with Diagnosticable {
  /// {@macro country_picker_theme}
  factory CountryPickerTheme({
    Color? accentColor,
    Color? backgroundColor,
    Color? onBackgroundColor,
    Color? secondaryBackgroundColor,
    Color? onSecondaryBackgroundColor,
    Color? barrierColor,
    Color? dividerColor,
    double? inputHeight,
    double? flagSize,
    double? padding,
    double? baseCornerRadius,
    double? sheetCornerRadius,
    TextStyle? textStyle,
    TextStyle? secondaryTextStyle,
    TextStyle? searchTextStyle,
  }) {
    inputHeight ??= kCountryPickerDefaultInputHeight;
    flagSize ??= kCountryPickerDefaultFlagSize;
    padding ??= kCountryPickerDefaultPadding;
    baseCornerRadius ??= kCountryPickerDefaultBaseCornerRadius;
    sheetCornerRadius ??= kCountryPickerDefaultSheetCornerRadius;
    return .raw(
      accentColor: accentColor,
      backgroundColor: backgroundColor,
      onBackgroundColor: onBackgroundColor,
      secondaryBackgroundColor: secondaryBackgroundColor,
      onSecondaryBackgroundColor: onSecondaryBackgroundColor,
      barrierColor: barrierColor,
      dividerColor: dividerColor,
      inputHeight: inputHeight,
      flagSize: flagSize,
      padding: padding,
      baseCornerRadius: baseCornerRadius,
      sheetCornerRadius: sheetCornerRadius,
      textStyle: textStyle,
      secondaryTextStyle: secondaryTextStyle,
      searchTextStyle: searchTextStyle,
    );
  }

  /// Create a [CountryPickerTheme] given a set of exact values.
  const CountryPickerTheme.raw({
    required this.accentColor,
    required this.backgroundColor,
    required this.onBackgroundColor,
    required this.secondaryBackgroundColor,
    required this.onSecondaryBackgroundColor,
    required this.barrierColor,
    required this.dividerColor,
    required this.inputHeight,
    required this.flagSize,
    required this.padding,
    required this.textStyle,
    required this.secondaryTextStyle,
    required this.searchTextStyle,
    this.baseCornerRadius = kCountryPickerDefaultBaseCornerRadius,
    this.sheetCornerRadius = kCountryPickerDefaultSheetCornerRadius,
  });

  /// Reads the nearest picker theme or creates defaults for [context].
  factory CountryPickerTheme.of(BuildContext context) =>
      maybeOf(context) ?? CountryPickerTheme.defaults(context);

  /// Creates default set of properties used to configure
  /// [CountryPickerTheme].
  @internal
  factory CountryPickerTheme.defaults(BuildContext context) =
      _CountryPickerTheme$Default;

  /// Resolves the picker theme using app defaults and explicit overrides.
  @internal
  factory CountryPickerTheme.resolve(
    BuildContext context, [
    CountryPickerTheme? other,
  ]) {
    final pickerTheme = CountryPickerTheme.maybeOf(context);
    final defaults = CountryPickerTheme.defaults(context);
    final defaultTextStyle =
        defaults.textStyle ?? DefaultTextStyle.of(context).style;
    var textStyle = defaultTextStyle
        .merge(pickerTheme?.textStyle)
        .merge(other?.textStyle);
    if (textStyle.color == null && textStyle.foreground == null) {
      final fallback =
          defaultTextStyle.color != null || defaultTextStyle.foreground != null
          ? defaultTextStyle
          : DefaultTextStyle.of(context).style;
      textStyle = textStyle.copyWith(
        color: fallback.color,
        foreground: fallback.foreground,
      );
    }
    return CountryPickerTheme(
      accentColor:
          other?.accentColor ??
          pickerTheme?.accentColor ??
          defaults.accentColor,
      backgroundColor:
          CupertinoDynamicColor.maybeResolve(
            other?.backgroundColor ?? pickerTheme?.backgroundColor,
            context,
          ) ??
          defaults.backgroundColor,
      onBackgroundColor:
          CupertinoDynamicColor.maybeResolve(
            other?.onBackgroundColor ?? pickerTheme?.onBackgroundColor,
            context,
          ) ??
          defaults.onBackgroundColor,
      secondaryBackgroundColor:
          CupertinoDynamicColor.maybeResolve(
            other?.secondaryBackgroundColor ??
                pickerTheme?.secondaryBackgroundColor,
            context,
          ) ??
          defaults.secondaryBackgroundColor,
      onSecondaryBackgroundColor:
          CupertinoDynamicColor.maybeResolve(
            other?.onSecondaryBackgroundColor ??
                pickerTheme?.onSecondaryBackgroundColor,
            context,
          ) ??
          defaults.onSecondaryBackgroundColor,
      barrierColor:
          other?.barrierColor ??
          pickerTheme?.barrierColor ??
          defaults.barrierColor,
      dividerColor:
          other?.dividerColor ??
          pickerTheme?.dividerColor ??
          defaults.dividerColor,
      inputHeight:
          other?.inputHeight ??
          pickerTheme?.inputHeight ??
          defaults.inputHeight,
      secondaryTextStyle: defaults.secondaryTextStyle
          ?.merge(pickerTheme?.secondaryTextStyle)
          .merge(other?.secondaryTextStyle),
      searchTextStyle: textStyle
          .merge(pickerTheme?.searchTextStyle)
          .merge(other?.searchTextStyle),
      textStyle: textStyle,
      flagSize: other?.flagSize ?? pickerTheme?.flagSize ?? defaults.flagSize,
      padding: other?.padding ?? pickerTheme?.padding ?? defaults.padding,
      baseCornerRadius:
          other?.baseCornerRadius ??
          pickerTheme?.baseCornerRadius ??
          defaults.baseCornerRadius,
      sheetCornerRadius:
          other?.sheetCornerRadius ??
          pickerTheme?.sheetCornerRadius ??
          defaults.sheetCornerRadius,
    );
  }

  /// The color of the alphabet index and the selected country checkmark.
  final Color? accentColor;

  /// The base background beneath ungrouped surfaces such as phone inputs.
  final Color? backgroundColor;

  /// The fill of phone inputs on the base [backgroundColor].
  final Color? onBackgroundColor;

  /// The background of the picker sheet, including the space between sections.
  final Color? secondaryBackgroundColor;

  /// The fill of list sections and floating controls on [secondaryBackgroundColor].
  final Color? onSecondaryBackgroundColor;

  /// The scrim color behind the modal sheet.
  final Color? barrierColor;

  /// The divider color.
  final Color? dividerColor;

  /// The height of the phone input.
  /// Default is `56.0`.
  final double inputHeight;

  /// Flag size in logical pixels. The default is `22.0`.
  final double? flagSize;

  /// Base spacing for picker and phone input layouts. Defaults to `16.0`.
  final double padding;

  /// The corner radius of phone input fields. Defaults to `12.0`.
  final double baseCornerRadius;

  /// The corner radius of the picker sheet.
  ///
  /// Defaults to `38.0`, matching the native UIKit sheet measured on iOS 26.5.
  /// Sheets use a superellipse; set this to zero for square corners.
  /// This property does not change the phone input [baseCornerRadius].
  final double sheetCornerRadius;

  /// Base text style.
  final TextStyle? textStyle;

  /// The style for secondary country names and section labels.
  final TextStyle? secondaryTextStyle;

  /// The style to use for search field text.
  final TextStyle? searchTextStyle;

  /// Reads the nearest inherited picker theme or the ambient theme extension.
  ///
  /// Returns `null` when neither contains a picker theme.
  static CountryPickerTheme? maybeOf(BuildContext context) =>
      InheritedCountryPickerTheme.maybeOf(context) ??
      switch (Theme.of(context).extensions[CountryPickerTheme]) {
        CountryPickerTheme pickerTheme => pickerTheme,
        _ => null,
      };

  @override
  CountryPickerTheme copyWith({
    Color? accentColor,
    Color? backgroundColor,
    Color? onBackgroundColor,
    Color? secondaryBackgroundColor,
    Color? onSecondaryBackgroundColor,
    Color? barrierColor,
    Color? dividerColor,
    double? inputHeight,
    double? flagSize,
    double? padding,
    double? baseCornerRadius,
    double? sheetCornerRadius,
    TextStyle? textStyle,
    TextStyle? secondaryTextStyle,
    TextStyle? searchTextStyle,
  }) => .raw(
    accentColor: accentColor ?? this.accentColor,
    backgroundColor: backgroundColor ?? this.backgroundColor,
    onBackgroundColor: onBackgroundColor ?? this.onBackgroundColor,
    secondaryBackgroundColor:
        secondaryBackgroundColor ?? this.secondaryBackgroundColor,
    onSecondaryBackgroundColor:
        onSecondaryBackgroundColor ?? this.onSecondaryBackgroundColor,
    barrierColor: barrierColor ?? this.barrierColor,
    dividerColor: dividerColor ?? this.dividerColor,
    inputHeight: inputHeight ?? this.inputHeight,
    flagSize: flagSize ?? this.flagSize,
    padding: padding ?? this.padding,
    baseCornerRadius: baseCornerRadius ?? this.baseCornerRadius,
    sheetCornerRadius: sheetCornerRadius ?? this.sheetCornerRadius,
    secondaryTextStyle: secondaryTextStyle ?? this.secondaryTextStyle,
    searchTextStyle: searchTextStyle ?? this.searchTextStyle,
    textStyle: textStyle ?? this.textStyle,
  );

  /// Interpolates colors, dimensions and text styles during theme transitions.
  @override
  ThemeExtension<CountryPickerTheme> lerp(
    ThemeExtension<CountryPickerTheme>? other,
    double t,
  ) {
    if (other is! CountryPickerTheme || identical(this, other)) return this;
    return CountryPickerTheme.raw(
      accentColor: .lerp(accentColor, other.accentColor, t),
      backgroundColor: .lerp(backgroundColor, other.backgroundColor, t),
      onBackgroundColor: .lerp(onBackgroundColor, other.onBackgroundColor, t),
      secondaryBackgroundColor: .lerp(
        secondaryBackgroundColor,
        other.secondaryBackgroundColor,
        t,
      ),
      onSecondaryBackgroundColor: .lerp(
        onSecondaryBackgroundColor,
        other.onSecondaryBackgroundColor,
        t,
      ),
      barrierColor: .lerp(barrierColor, other.barrierColor, t),
      dividerColor: .lerp(dividerColor, other.dividerColor, t),
      secondaryTextStyle: .lerp(
        secondaryTextStyle,
        other.secondaryTextStyle,
        t,
      ),
      searchTextStyle: .lerp(searchTextStyle, other.searchTextStyle, t),
      inputHeight:
          ui.lerpDouble(inputHeight, other.inputHeight, t) ?? inputHeight,
      textStyle: .lerp(textStyle, other.textStyle, t),
      flagSize: ui.lerpDouble(flagSize, other.flagSize, t),
      padding: ui.lerpDouble(padding, other.padding, t) ?? padding,
      baseCornerRadius:
          ui.lerpDouble(baseCornerRadius, other.baseCornerRadius, t) ??
          baseCornerRadius, // coverage:ignore-line
      // lerpDouble returns null only when both inputs are null.
      sheetCornerRadius:
          ui.lerpDouble(sheetCornerRadius, other.sheetCornerRadius, t) ??
          sheetCornerRadius, // coverage:ignore-line
    );
  }

  @override
  int get hashCode => Object.hashAll([
    accentColor,
    backgroundColor,
    onBackgroundColor,
    secondaryBackgroundColor,
    onSecondaryBackgroundColor,
    barrierColor,
    dividerColor,
    inputHeight,
    secondaryTextStyle,
    searchTextStyle,
    textStyle,
    flagSize,
    padding,
    baseCornerRadius,
    sheetCornerRadius,
  ]);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other.runtimeType != runtimeType) return false;
    return other is CountryPickerTheme &&
        other.accentColor == accentColor &&
        other.backgroundColor == backgroundColor &&
        other.onBackgroundColor == onBackgroundColor &&
        other.secondaryBackgroundColor == secondaryBackgroundColor &&
        other.onSecondaryBackgroundColor == onSecondaryBackgroundColor &&
        other.barrierColor == barrierColor &&
        other.dividerColor == dividerColor &&
        other.secondaryTextStyle == secondaryTextStyle &&
        other.searchTextStyle == searchTextStyle &&
        other.inputHeight == inputHeight &&
        other.textStyle == textStyle &&
        other.flagSize == flagSize &&
        other.padding == padding &&
        other.baseCornerRadius == baseCornerRadius &&
        other.sheetCornerRadius == sheetCornerRadius;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ColorProperty(
          'accentColor',
          accentColor,
          defaultValue: CupertinoColors.systemBlue,
        ),
      )
      ..add(
        ColorProperty(
          'backgroundColor',
          backgroundColor,
          defaultValue: CupertinoColors.systemBackground,
        ),
      )
      ..add(
        ColorProperty(
          'onBackgroundColor',
          onBackgroundColor,
          defaultValue: CupertinoColors.secondarySystemBackground,
        ),
      )
      ..add(
        ColorProperty(
          'secondaryBackgroundColor',
          secondaryBackgroundColor,
          defaultValue: CupertinoColors.systemGroupedBackground,
        ),
      )
      ..add(
        ColorProperty(
          'onSecondaryBackgroundColor',
          onSecondaryBackgroundColor,
          defaultValue: CupertinoColors.secondarySystemGroupedBackground,
        ),
      )
      ..add(
        ColorProperty(
          'barrierColor',
          barrierColor,
          defaultValue: kCupertinoModalBarrierColor,
        ),
      )
      ..add(
        ColorProperty(
          'dividerColor',
          dividerColor,
          defaultValue: CupertinoColors.opaqueSeparator,
        ),
      )
      ..add(
        DiagnosticsProperty<double>(
          'inputHeight',
          inputHeight,
          defaultValue: kCountryPickerDefaultInputHeight,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle?>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle?>(
          'secondaryTextStyle',
          secondaryTextStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextStyle?>(
          'searchTextStyle',
          searchTextStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<double>(
          'flagSize',
          flagSize,
          defaultValue: kCountryPickerDefaultFlagSize,
        ),
      )
      ..add(
        DiagnosticsProperty<double>(
          'padding',
          padding,
          defaultValue: kCountryPickerDefaultPadding,
        ),
      )
      ..add(
        DiagnosticsProperty<double>(
          'baseCornerRadius',
          baseCornerRadius,
          defaultValue: kCountryPickerDefaultBaseCornerRadius,
        ),
      )
      ..add(
        DiagnosticsProperty<double>(
          'sheetCornerRadius',
          sheetCornerRadius,
          defaultValue: kCountryPickerDefaultSheetCornerRadius,
        ),
      );
  }
}

/// Supplies a picker theme to a subtree, including picker routes it opens.
///
/// Example:
///
/// ```dart
/// MaterialApp(
///    builder: (context, child) => InheritedCountryPickerTheme(
///      data: CountryPickerTheme(
///        ...
///      ),
///      child: child ?? const SizedBox.shrink(),
///  ),
/// home: ...,
/// ```
@immutable
class InheritedCountryPickerTheme extends InheritedTheme {
  /// Creates a [InheritedCountryPickerTheme].
  const InheritedCountryPickerTheme({
    required this.data,
    required super.child,
    super.key,
  });

  /// The configuration of this theme.
  final CountryPickerTheme data;

  /// Returns the current [CountryPickerTheme] from the closest
  /// [InheritedCountryPickerTheme] ancestor.
  ///
  /// If there is no ancestor, it returns `null`.
  static CountryPickerTheme? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<InheritedCountryPickerTheme>()
      ?.data;

  @override
  bool updateShouldNotify(covariant InheritedCountryPickerTheme oldWidget) =>
      data != oldWidget.data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      InheritedCountryPickerTheme(data: data, child: child);
}

/// Default [CountryPickerTheme]
/// {@macro country_picker_theme}
@immutable
final class _CountryPickerTheme$Default extends CountryPickerTheme {
  /// Creates [_CountryPickerTheme$Default].
  /// {@macro country_picker_theme}
  _CountryPickerTheme$Default(
    this.context, {
    Color? accentColor,
    Color? backgroundColor,
    Color? onBackgroundColor,
    Color? barrierColor,
    Color? dividerColor,
    Color? secondaryBackgroundColor,
    Color? onSecondaryBackgroundColor,
    double? inputHeight,
    double? baseCornerRadius,
    double? sheetCornerRadius,
    double? padding,
    double? flagSize,
    TextStyle? textStyle,
    TextStyle? secondaryTextStyle,
    super.searchTextStyle,
  }) : super.raw(
         accentColor:
             accentColor ??
             CupertinoDynamicColor.resolve(CupertinoColors.systemBlue, context),
         secondaryBackgroundColor:
             secondaryBackgroundColor ??
             CupertinoDynamicColor.resolve(
               CupertinoColors.systemGroupedBackground,
               context,
             ),
         onSecondaryBackgroundColor:
             onSecondaryBackgroundColor ??
             CupertinoDynamicColor.resolve(
               CupertinoColors.secondarySystemGroupedBackground,
               context,
             ),
         backgroundColor:
             backgroundColor ??
             CupertinoDynamicColor.resolve(
               CupertinoColors.systemBackground,
               context,
             ),
         onBackgroundColor:
             onBackgroundColor ??
             CupertinoDynamicColor.resolve(
               CupertinoColors.secondarySystemBackground,
               context,
             ),
         barrierColor: barrierColor ?? kCupertinoModalBarrierColor,
         dividerColor:
             dividerColor ??
             CupertinoDynamicColor.resolve(
               CupertinoColors.opaqueSeparator,
               context,
             ),
         inputHeight: inputHeight ?? kCountryPickerDefaultInputHeight,
         baseCornerRadius:
             baseCornerRadius ?? kCountryPickerDefaultBaseCornerRadius,
         sheetCornerRadius:
             sheetCornerRadius ?? kCountryPickerDefaultSheetCornerRadius,
         padding: padding ?? kCountryPickerDefaultPadding,
         flagSize: flagSize ?? kCountryPickerDefaultFlagSize,
         textStyle:
             textStyle ??
             Theme.of(context).textTheme.bodyLarge?.copyWith(
               letterSpacing: defaultTargetPlatform == .iOS ? -.41 : .5,
               fontWeight: .normal,
               fontSize: 17,
             ),
         secondaryTextStyle:
             secondaryTextStyle ??
             Theme.of(context).textTheme.bodyLarge
                 ?.copyWith(fontWeight: .normal, fontSize: 12, height: 1.2),
       );

  /// A build context used to resolve [CupertinoDynamicColor]
  /// defined in this theme.
  final BuildContext context;
}
