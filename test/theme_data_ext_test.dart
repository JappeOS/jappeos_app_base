import 'package:flutter_test/flutter_test.dart';
import 'package:jappeos_app_base/src/extensions/theme_data_ext.dart';
import 'package:jappeos_app_base/src/fallback_theme.dart';

void main() {
  test('theme numbers accept integers and decimals', () {
    final scheme = FallbackTheme.getTheme().light.colorScheme.toMap();
    final theme = ThemeDataExt.fromJson({
      'colorScheme': scheme,
      'radius': 0.9,
      'surfaceOpacity': 0.6,
      'surfaceBlur': 30,
    });

    expect(theme.radius, 0.9);
    expect(theme.surfaceOpacity, 0.6);
    expect(theme.surfaceBlur, 30.0);
  });
}
