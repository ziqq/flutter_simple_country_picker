/*
 * Author: Anton Ustinoff <https://github.com/ziqq> | <a.a.ustinoff@gmail.com>
 * Date: 25 October 2024
 */

import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_simple_country_picker/flutter_simple_country_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() => group('CountryPickerTheme -', () {
  testWidgets('resolves Cupertino background pairs from a partial theme', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: brightness),
          home: InheritedCountryPickerTheme(
            data: CountryPickerTheme(),
            child: Builder(
              builder: (context) {
                final resolved = CountryPickerTheme.resolve(context);
                expect(
                  resolved.dividerColor,
                  CupertinoDynamicColor.resolve(
                    CupertinoColors.opaqueSeparator,
                    context,
                  ),
                );
                expect(
                  resolved.secondaryBackgroundColor,
                  CupertinoDynamicColor.resolve(
                    CupertinoColors.systemGroupedBackground,
                    context,
                  ),
                );
                expect(
                  resolved.onSecondaryBackgroundColor,
                  CupertinoDynamicColor.resolve(
                    CupertinoColors.secondarySystemGroupedBackground,
                    context,
                  ),
                );
                expect(
                  resolved.onBackgroundColor,
                  CupertinoDynamicColor.resolve(
                    CupertinoColors.secondarySystemBackground,
                    context,
                  ),
                );
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
    }
  });

  test('a barrier-only theme change notifies dependents', () {
    final first = CountryPickerTheme(barrierColor: Colors.black);
    final second = first.copyWith(barrierColor: Colors.red);
    const child = SizedBox.shrink();

    expect(first, isNot(second));
    expect(
      InheritedCountryPickerTheme(
        data: second,
        child: child,
      ).updateShouldNotify(
        InheritedCountryPickerTheme(data: first, child: child),
      ),
      isTrue,
    );
  });

  test('copyWith preserves the exact nullable values of a raw theme', () {
    const theme = CountryPickerTheme.raw(
      accentColor: null,
      backgroundColor: Colors.white,
      onBackgroundColor: null,
      secondaryBackgroundColor: Colors.blue,
      onSecondaryBackgroundColor: null,
      barrierColor: null,
      dividerColor: null,
      inputHeight: 56,
      secondaryTextStyle: null,
      searchTextStyle: null,
      textStyle: null,
      flagSize: null,
      padding: 16,
      baseCornerRadius: 12,
    );

    expect(theme.copyWith(), theme);
  });

  test('copyWith keeps the two background pairs independent', () {
    final theme = CountryPickerTheme().copyWith(
      secondaryBackgroundColor: Colors.red,
      backgroundColor: Colors.blue,
    );

    expect(theme.backgroundColor, Colors.blue);
    expect(theme.secondaryBackgroundColor, Colors.red);
    expect(theme.onBackgroundColor, isNull);
    expect(theme.onSecondaryBackgroundColor, isNull);
  });

  test('constructs with default values', () {
    final theme = CountryPickerTheme(
      accentColor: CupertinoColors.systemRed,
      backgroundColor: CupertinoColors.systemGrey,
      barrierColor: CupertinoColors.systemBlue,
      dividerColor: CupertinoColors.opaqueSeparator,
      secondaryBackgroundColor: CupertinoColors.systemBackground,
      textStyle: const TextStyle(fontSize: 16),
      searchTextStyle: const TextStyle(fontSize: 14),
      flagSize: 25,
      padding: 16,
      baseCornerRadius: 10,
    );

    expect(theme.accentColor, CupertinoColors.systemRed);
    expect(theme.backgroundColor, CupertinoColors.systemGrey);
    expect(theme.barrierColor, CupertinoColors.systemBlue);
    expect(theme.dividerColor, CupertinoColors.opaqueSeparator);
    expect(theme.secondaryBackgroundColor, CupertinoColors.systemBackground);
    expect(theme.textStyle?.fontSize, 16);
    expect(theme.searchTextStyle?.fontSize, 14);
    expect(theme.flagSize, 25.0);
    expect(theme.padding, 16.0);
    expect(theme.baseCornerRadius, 10.0);
  });

  test('copyWith updates properties', () {
    final theme = CountryPickerTheme(
      accentColor: CupertinoColors.systemRed,
      backgroundColor: CupertinoColors.systemGrey,
      barrierColor: CupertinoColors.systemBlue,
      dividerColor: CupertinoColors.opaqueSeparator,
      secondaryBackgroundColor: CupertinoColors.systemBackground,
      textStyle: const TextStyle(fontSize: 16),
      searchTextStyle: const TextStyle(fontSize: 14),
      flagSize: 25,
      padding: 16,
      baseCornerRadius: 10,
    );

    final updatedTheme = theme.copyWith(
      accentColor: CupertinoColors.systemYellow,
      backgroundColor: CupertinoColors.systemYellow,
      flagSize: 30,
    );

    expect(updatedTheme.accentColor, CupertinoColors.systemYellow);
    expect(updatedTheme.backgroundColor, CupertinoColors.systemYellow);
    expect(updatedTheme.flagSize, 30.0);
    expect(updatedTheme.barrierColor, theme.barrierColor);
  });

  test('lerp interpolates properties', () {
    final theme1 = CountryPickerTheme(
      accentColor: CupertinoColors.systemRed,
      backgroundColor: Colors.red,
      barrierColor: Colors.blue,
      dividerColor: Colors.green,
      secondaryBackgroundColor: Colors.yellow,
      textStyle: const TextStyle(fontSize: 16),
      searchTextStyle: const TextStyle(fontSize: 14),
      flagSize: 25,
      padding: 10,
      baseCornerRadius: 10,
    );

    final theme2 = CountryPickerTheme(
      accentColor: CupertinoColors.systemBlue,
      backgroundColor: Colors.blue,
      barrierColor: Colors.red,
      dividerColor: Colors.purple,
      secondaryBackgroundColor: Colors.orange,
      textStyle: const TextStyle(fontSize: 18),
      searchTextStyle: const TextStyle(fontSize: 16),
      flagSize: 35,
      padding: 20,
      baseCornerRadius: 20,
    );

    final lerpedTheme = switch (theme1.lerp(theme2, 0.5)) {
      CountryPickerTheme theme => theme,
      _ => throw StateError('Expected a picker theme.'),
    };

    expect(
      lerpedTheme.accentColor,
      Color.lerp(CupertinoColors.systemRed, CupertinoColors.systemBlue, 0.5),
    );
    expect(
      lerpedTheme.backgroundColor,
      Color.lerp(Colors.red, Colors.blue, 0.5),
    );
    expect(lerpedTheme.barrierColor, Color.lerp(Colors.blue, Colors.red, 0.5));
    expect(lerpedTheme.flagSize, ui.lerpDouble(25.0, 35.0, 0.5));
    expect(lerpedTheme.padding, ui.lerpDouble(10.0, 20.0, 0.5));
    expect(lerpedTheme.baseCornerRadius, ui.lerpDouble(10.0, 20.0, 0.5));
    expect(lerpedTheme.textStyle?.fontSize, 17.0);
  });

  test('equality and hashCode', () {
    final theme1 = CountryPickerTheme(
      accentColor: CupertinoColors.systemRed,
      backgroundColor: Colors.red,
      barrierColor: Colors.blue,
      dividerColor: Colors.green,
      secondaryBackgroundColor: Colors.yellow,
      textStyle: const TextStyle(fontSize: 16),
      searchTextStyle: const TextStyle(fontSize: 14),
      flagSize: 25,
      padding: 10,
      baseCornerRadius: 10,
    );

    final theme2 = CountryPickerTheme(
      accentColor: CupertinoColors.systemRed,
      backgroundColor: Colors.red,
      barrierColor: Colors.blue,
      dividerColor: Colors.green,
      secondaryBackgroundColor: Colors.yellow,
      textStyle: const TextStyle(fontSize: 16),
      searchTextStyle: const TextStyle(fontSize: 14),
      flagSize: 25,
      padding: 10,
      baseCornerRadius: 10,
    );

    expect(theme1, equals(theme2));
    expect(theme1.hashCode, equals(theme2.hashCode));
  });

  test('lerp with identical other returns same instance', () {
    final theme = CountryPickerTheme(
      accentColor: CupertinoColors.systemRed,
      backgroundColor: Colors.red,
      barrierColor: Colors.blue,
      dividerColor: Colors.green,
      secondaryBackgroundColor: Colors.yellow,
      textStyle: const TextStyle(fontSize: 16),
      searchTextStyle: const TextStyle(fontSize: 14),
      flagSize: 25,
      padding: 10,
      baseCornerRadius: 10,
    );
    expect(identical(theme.lerp(theme, 0.5), theme), isTrue);
  });

  test('lerp with non-CountryPickerTheme other returns this', () {
    final theme = CountryPickerTheme(
      accentColor: CupertinoColors.systemRed,
      backgroundColor: Colors.red,
      barrierColor: Colors.blue,
      dividerColor: Colors.green,
      secondaryBackgroundColor: Colors.yellow,
      textStyle: const TextStyle(fontSize: 16),
      searchTextStyle: const TextStyle(fontSize: 14),
      flagSize: 25,
      padding: 10,
      baseCornerRadius: 10,
    );
    // lerp(null, t) → other is! CountryPickerTheme → returns this
    expect(identical(theme.lerp(null, 0.5), theme), isTrue);
  });

  test('equality returns false for non-CountryPickerTheme object', () {
    final theme = CountryPickerTheme(
      accentColor: CupertinoColors.systemRed,
      backgroundColor: Colors.red,
      barrierColor: Colors.blue,
      dividerColor: Colors.green,
      secondaryBackgroundColor: Colors.yellow,
      textStyle: const TextStyle(fontSize: 16),
      searchTextStyle: const TextStyle(fontSize: 14),
      flagSize: 25,
      padding: 10,
      baseCornerRadius: 10,
    );
    // ignore: unrelated_type_equality_checks
    expect(theme == Object(), isFalse);
  });

  test('equality returns false when individual fields differ', () {
    final base = CountryPickerTheme(
      accentColor: CupertinoColors.systemRed,
      backgroundColor: Colors.red,
      onBackgroundColor: Colors.black,
      barrierColor: Colors.blue,
      dividerColor: Colors.green,
      secondaryBackgroundColor: Colors.yellow,
      onSecondaryBackgroundColor: Colors.purple,
      textStyle: const TextStyle(fontSize: 16),
      searchTextStyle: const TextStyle(fontSize: 14),
      flagSize: 25,
      padding: 10,
      baseCornerRadius: 10,
    );

    expect(
      base == base.copyWith(accentColor: CupertinoColors.systemBlue),
      isFalse,
    );
    expect(base == base.copyWith(backgroundColor: Colors.blue), isFalse);
    expect(base == base.copyWith(onBackgroundColor: Colors.white), isFalse);
    expect(base == base.copyWith(dividerColor: Colors.purple), isFalse);
    expect(
      base == base.copyWith(onSecondaryBackgroundColor: Colors.red),
      isFalse,
    );
    expect(
      base == base.copyWith(secondaryBackgroundColor: Colors.green),
      isFalse,
    );
    expect(base == base.copyWith(flagSize: 30), isFalse);
    expect(base == base.copyWith(padding: 20), isFalse);
    expect(base == base.copyWith(baseCornerRadius: 20), isFalse);
  });

  test('copyWith preserves optional fields (onBackgroundColor etc.)', () {
    final base = CountryPickerTheme(
      accentColor: CupertinoColors.systemRed,
      backgroundColor: Colors.red,
      onBackgroundColor: Colors.black,
      barrierColor: Colors.blue,
      dividerColor: Colors.green,
      secondaryBackgroundColor: Colors.yellow,
      onSecondaryBackgroundColor: Colors.purple,
      textStyle: const TextStyle(fontSize: 16),
      searchTextStyle: const TextStyle(fontSize: 14),
      secondaryTextStyle: const TextStyle(fontSize: 12),
      flagSize: 25,
      padding: 10,
      baseCornerRadius: 10,
      inputHeight: 56,
    );

    final updated = base.copyWith(accentColor: CupertinoColors.systemBlue);
    expect(updated.onBackgroundColor, Colors.black);
    expect(updated.onSecondaryBackgroundColor, Colors.purple);
    expect(updated.secondaryTextStyle?.fontSize, 12.0);
    expect(updated.inputHeight, 56.0);
  });

  test('debugFillProperties lists all expected property names', () {
    final theme = CountryPickerTheme(
      accentColor: CupertinoColors.systemRed,
      backgroundColor: Colors.red,
      onBackgroundColor: Colors.black,
      barrierColor: Colors.blue,
      dividerColor: Colors.green,
      secondaryBackgroundColor: Colors.yellow,
      onSecondaryBackgroundColor: Colors.purple,
      textStyle: const TextStyle(fontSize: 16),
      searchTextStyle: const TextStyle(fontSize: 14),
      secondaryTextStyle: const TextStyle(fontSize: 12),
      flagSize: 25,
      padding: 10,
      baseCornerRadius: 10,
    );

    final builder = DiagnosticPropertiesBuilder();
    theme.debugFillProperties(builder);
    final names = builder.properties.map((p) => p.name).toList();

    expect(
      names,
      containsAll(<String>[
        'accentColor',
        'backgroundColor',
        'onBackgroundColor',
        'barrierColor',
        'dividerColor',
        'inputHeight',
        'secondaryBackgroundColor',
        'onSecondaryBackgroundColor',
        'textStyle',
        'secondaryTextStyle',
        'searchTextStyle',
        'flagSize',
        'padding',
        'baseCornerRadius',
        'sheetCornerRadius',
      ]),
    );
  });

  group('corner radii -', () {
    test('defaults keep input and sheet corners independent', () {
      final theme = CountryPickerTheme();
      expect(theme.baseCornerRadius, 12);
      expect(theme.sheetCornerRadius, 38);
    });

    test(
      'sheet overrides allow square corners without changing input radius',
      () {
        final theme = CountryPickerTheme(sheetCornerRadius: 0);
        expect(theme.sheetCornerRadius, 0);
        expect(theme.baseCornerRadius, 12);
        expect(theme.copyWith(sheetCornerRadius: 24).sheetCornerRadius, 24);
        expect(theme.copyWith(sheetCornerRadius: 24).baseCornerRadius, 12);
      },
    );

    test('both radii participate in equality, hashing and interpolation', () {
      final start = CountryPickerTheme(
        baseCornerRadius: 8,
        sheetCornerRadius: 0,
      );
      final end = start.copyWith(baseCornerRadius: 16, sheetCornerRadius: 38);
      expect(start, isNot(end));
      expect(start.hashCode, isNot(end.hashCode));
      expect(start, start.copyWith());
      expect(start.hashCode, start.copyWith().hashCode);
      if (start.lerp(end, .5) case CountryPickerTheme middle) {
        expect(middle.baseCornerRadius, 12);
        expect(middle.sheetCornerRadius, 19);
      } else {
        fail('Expected an interpolated CountryPickerTheme.');
      }
    });

    test('diagnostics describe separate corner radii', () {
      final builder = DiagnosticPropertiesBuilder();
      CountryPickerTheme(
        baseCornerRadius: 8,
        sheetCornerRadius: 24,
      ).debugFillProperties(builder);
      final values = {
        for (final property in builder.properties)
          property.name: property.value,
      };
      expect(values['baseCornerRadius'], 8);
      expect(values['sheetCornerRadius'], 24);
      expect(values.containsKey('radius'), isFalse);
    });
  });
});
