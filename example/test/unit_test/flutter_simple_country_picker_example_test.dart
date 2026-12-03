import 'package:example/src/common/theme/theme.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppThemeData -', () {
    for (final brightness in Brightness.values) {
      test(
        'applies the platform text scale and palette in ${brightness.name}',
        () {
          final theme = switch (brightness) {
            Brightness.light => AppThemeData.light(),
            Brightness.dark => AppThemeData.dark(),
          };
          final isiOS = defaultTargetPlatform == TargetPlatform.iOS;
          expect(theme.textTheme.bodyLarge?.fontSize, isiOS ? 17 : 16);
          expect(theme.textTheme.bodyLarge?.height, 1.45);
          expect(theme.textTheme.titleSmall?.letterSpacing, isiOS ? -.41 : .15);
          expect(theme.textTheme.bodyLarge?.color, theme.colorScheme.onSurface);
          expect(
            theme.textTheme.bodySmall?.color,
            theme.colorScheme.onSurfaceVariant,
          );
        },
      );
    }
  });
}
