import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:material_ui/material_ui.dart';

/// {@template theme}
/// The light and dark Material themes used by the example app.
/// {@endtemplate}
extension type AppThemeData._(ThemeData data) implements ThemeData {
  /// Returns the light theme with a light Cupertino override.
  factory AppThemeData.light() => AppThemeData._(_appLightTheme);

  /// Returns the dark theme with a dark Cupertino override.
  factory AppThemeData.dark() => AppThemeData._(_appDarkTheme);
}

/// Uses the example primary color at different opacities for Material swatches.
MaterialColor _$getMaterialColor(Color color) {
  final red = color.r.toInt();
  final green = color.g.toInt();
  final blue = color.b.toInt();

  final shades = <int, Color>{
    50: Color.fromRGBO(red, green, blue, .1),
    100: Color.fromRGBO(red, green, blue, .2),
    200: Color.fromRGBO(red, green, blue, .3),
    300: Color.fromRGBO(red, green, blue, .4),
    400: Color.fromRGBO(red, green, blue, .5),
    500: Color.fromRGBO(red, green, blue, .6),
    600: Color.fromRGBO(red, green, blue, .7),
    700: Color.fromRGBO(red, green, blue, .8),
    800: Color.fromRGBO(red, green, blue, .9),
    900: Color.fromRGBO(red, green, blue, 1),
  };

  return MaterialColor(color.toARGB32(), shades);
}

/// App accent color.
const _primaryColor = Color(0xFF4a5cec);

final _lightColorScheme = ColorScheme.fromSwatch(
  primarySwatch: _$getMaterialColor(_primaryColor),
  accentColor: _$getMaterialColor(const Color(0xFF16b5e4)),
  brightness: Brightness.light,
);

/// App light theme.
final ThemeData _appLightTheme = ThemeData.light().copyWith(
  cupertinoOverrideTheme: const CupertinoThemeData(
    primaryColor: CupertinoColors.black,
    primaryContrastingColor: CupertinoColors.white,
  ),
  scaffoldBackgroundColor: CupertinoColors.systemBackground,
  appBarTheme: const AppBarTheme(
    backgroundColor: CupertinoColors.systemBackground,
  ),
  colorScheme: _lightColorScheme,
  textTheme: _createTextTheme(_lightColorScheme),
  buttonTheme: const ButtonThemeData(
    height: 56,
    buttonColor: Color(0xFF4a5cec),
    textTheme: ButtonTextTheme.primary,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(10)),
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ButtonStyle(
      elevation: WidgetStateProperty.all<double>(0),
      backgroundColor: WidgetStateProperty.all<Color>(_primaryColor),
      foregroundColor: WidgetStateProperty.all<Color>(Colors.white),
      shape: WidgetStateProperty.all<OutlinedBorder>(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      textStyle: WidgetStateProperty.all<TextStyle>(
        const TextStyle(
          fontSize: 17,
          color: Colors.white,
          fontWeight: FontWeight.normal,
        ),
      ),
    ),
  ),
);

final _darkColorScheme = ColorScheme.fromSwatch(
  primarySwatch: _$getMaterialColor(_primaryColor),
  accentColor: _$getMaterialColor(const Color(0xFF16b5e4)),
  brightness: Brightness.dark,
);

/// App dark theme.
final ThemeData _appDarkTheme = ThemeData.dark().copyWith(
  cupertinoOverrideTheme: const CupertinoThemeData(
    primaryColor: CupertinoColors.white,
    primaryContrastingColor: CupertinoColors.black,
  ),
  scaffoldBackgroundColor: CupertinoColors.systemBackground.darkColor,
  appBarTheme: AppBarTheme(
    backgroundColor: CupertinoColors.systemBackground.darkColor,
  ),
  colorScheme: _darkColorScheme,
  textTheme: _createTextTheme(_darkColorScheme),
  buttonTheme: const ButtonThemeData(
    height: 56,
    buttonColor: Color(0xFF4a5cec),
    textTheme: ButtonTextTheme.primary,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(10)),
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ButtonStyle(
      elevation: WidgetStateProperty.all<double>(0),
      backgroundColor: WidgetStateProperty.all<Color>(_primaryColor),
      foregroundColor: WidgetStateProperty.all<Color>(Colors.white),
      shape: WidgetStateProperty.all<OutlinedBorder>(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      textStyle: WidgetStateProperty.all<TextStyle>(
        const TextStyle(
          fontSize: 17,
          color: Colors.white,
          fontWeight: FontWeight.normal,
        ),
      ),
    ),
  ),
);

/// Creates a [TextTheme] based on the given [ColorScheme].
TextTheme _createTextTheme(ColorScheme colors) {
  final isiOS = defaultTargetPlatform == .iOS;
  final displayLetterSpacing = isiOS ? .36 : .0;
  final titleLargeLetterSpacing = isiOS ? .38 : .0;
  final titleMediumLetterSpacing = isiOS ? -.45 : .15;
  final titleSmallLetterSpacing = isiOS ? -.41 : .15;
  final labelSmallLetterSpacing = isiOS ? -.08 : .5;
  return TextTheme(
    displayLarge: TextStyle(
      debugLabel: 'UI Theme displayLarge',
      letterSpacing: displayLetterSpacing,
      color: colors.onSurface,
      fontWeight: .bold,
      fontSize: isiOS ? 24 : 23,
    ),
    displayMedium: TextStyle(
      debugLabel: 'UI Theme displayMedium',
      letterSpacing: displayLetterSpacing,
      color: colors.onSurface,
      fontWeight: .bold,
      fontSize: isiOS ? 22 : 21,
    ),
    displaySmall: TextStyle(
      debugLabel: 'UI Theme displaySmall',
      letterSpacing: displayLetterSpacing,
      color: colors.onSurface,
      fontWeight: .w600,
      fontSize: isiOS ? 20 : 19,
    ),
    headlineLarge: TextStyle(
      debugLabel: 'UI Theme headlineLarge',
      letterSpacing: titleLargeLetterSpacing,
      color: colors.onSurface,
      fontWeight: isiOS ? .w700 : .w600,
      fontSize: isiOS ? 20 : 19,
      height: 1.1,
    ),
    headlineMedium: TextStyle(
      debugLabel: 'UI Theme headlineMedium',
      letterSpacing: titleMediumLetterSpacing,
      color: colors.onSurface,
      fontWeight: isiOS ? .w600 : .w500,
      fontSize: isiOS ? 18 : 17,
      height: 1.1,
    ),
    headlineSmall: TextStyle(
      debugLabel: 'UI Theme headlineSmall',
      letterSpacing: titleSmallLetterSpacing,
      color: colors.onSurface,
      fontWeight: .w500,
      fontSize: isiOS ? 17 : 16,
      height: 1.2,
    ),
    titleLarge: TextStyle(
      debugLabel: 'UI Theme titleLarge',
      letterSpacing: titleLargeLetterSpacing,
      color: colors.onSurface,
      fontWeight: isiOS ? .w700 : .w600,
      fontSize: isiOS ? 20 : 19,
      height: 1.1,
    ),
    titleMedium: TextStyle(
      debugLabel: 'UI Theme titleMedium',
      letterSpacing: titleMediumLetterSpacing,
      color: colors.onSurface,
      fontWeight: isiOS ? .w600 : .w500,
      fontSize: isiOS ? 18 : 17,
      height: 1.1,
    ),
    titleSmall: TextStyle(
      debugLabel: 'UI Theme titleSmall',
      letterSpacing: titleSmallLetterSpacing,
      color: colors.onSurface,
      fontWeight: .w500,
      fontSize: isiOS ? 17 : 16,
      height: 1.2,
    ),
    bodyLarge: TextStyle(
      debugLabel: 'UI Theme bodyLarge',
      letterSpacing: isiOS ? -.41 : .5,
      color: colors.onSurface,
      fontWeight: .w400,
      fontSize: isiOS ? 17 : 16,
      height: 1.45,
    ),
    bodyMedium: TextStyle(
      debugLabel: 'UI Theme bodyMedium',
      letterSpacing: isiOS ? -.24 : .25,
      color: colors.onSurface,
      fontWeight: .w400,
      fontSize: isiOS ? 15 : 14,
      height: 1.35,
    ),
    bodySmall: TextStyle(
      debugLabel: 'UI Theme bodySmall',
      letterSpacing: isiOS ? -.08 : .4,
      color: colors.onSurfaceVariant,
      fontWeight: .w400,
      fontSize: isiOS ? 14 : 13,
      height: 1.25,
    ),
    labelLarge: TextStyle(
      debugLabel: 'UI Theme labelLarge',
      letterSpacing: isiOS ? -.08 : .1,
      color: colors.onSurface,
      fontWeight: isiOS ? .w600 : .w500,
      fontSize: isiOS ? 14 : 13,
      height: 1.15,
    ),
    labelMedium: TextStyle(
      debugLabel: 'UI Theme labelMedium',
      letterSpacing: labelSmallLetterSpacing,
      color: colors.onSurface,
      fontWeight: .w400,
      fontSize: isiOS ? 13 : 12,
      height: 1.1,
    ),
    labelSmall: TextStyle(
      debugLabel: 'UI Theme labelSmall',
      letterSpacing: labelSmallLetterSpacing,
      color: colors.onSurfaceVariant,
      fontWeight: .w400,
      fontSize: isiOS ? 13 : 12,
      height: 1.1,
    ),
  );
}
