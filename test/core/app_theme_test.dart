import 'package:flutter_test/flutter_test.dart';
import 'package:scale_s400_local/core/theme/app_theme.dart';

void main() {
  group('AppThemePreset & AppTheme', () {
    test('defines exactly 8 distinct curated themes (4 dark, 4 light)', () {
      expect(AppThemePreset.values.length, 8);
      expect(AppThemePreset.values.where((p) => p.isDark).length, 4);
      expect(AppThemePreset.values.where((p) => !p.isDark).length, 4);

      final ids = AppThemePreset.values.map((p) => p.id).toSet();
      final names = AppThemePreset.values.map((p) => p.name).toSet();
      expect(ids.length, 8);
      expect(names.length, 8);
    });

    test('fromId round-trips every preset and falls back cleanly', () {
      for (final preset in AppThemePreset.values) {
        expect(AppThemePreset.fromId(preset.id), preset);
        final theme = AppTheme.fromPreset(preset);
        expect(theme.brightness, preset.brightness);
        expect(theme.colorScheme.primary, preset.primary);
        expect(theme.scaffoldBackgroundColor, preset.canvas);
      }

      expect(AppThemePreset.fromId(null), AppThemePreset.instrumentS400);
      expect(AppThemePreset.fromId('unknown'), AppThemePreset.instrumentS400);
    });
  });
}
