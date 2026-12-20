import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jappeos_app_base/jappeos_app_base.dart';
import 'package:jappeos_app_base/src/fallback_theme.dart';
import 'package:jappeos_app_base/src/provider/theme_provider.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shad;

class _TestThemeProvider extends ChangeNotifier implements ThemeProvider {
  @override
  final theme = FallbackTheme.getTheme();

  @override
  bool initialized = false;

  @override
  shad.ThemeMode mode = shad.ThemeMode.light;

  void select(shad.ThemeMode value) {
    initialized = true;
    mode = value;
    notifyListeners();
  }
}

void main() {
  testWidgets('only subsequent theme changes animate', (tester) async {
    final provider = _TestThemeProvider();
    addTearDown(provider.dispose);
    tester.binding.deferFirstFrame();
    const home = SizedBox(key: ValueKey('home'));
    await tester.pumpWidget(JappeosApp(
      providers: [ChangeNotifierProvider<ThemeProvider>.value(value: provider)],
      home: home,
    ));
    expect(find.byType(shad.ShadcnApp), findsNothing);

    Color background() => shad.Theme.of(tester.element(find.byWidget(home)))
        .colorScheme
        .background;

    provider.select(shad.ThemeMode.dark);
    await tester.pump();
    expect(background(), provider.theme.dark.colorScheme.background);

    provider.select(shad.ThemeMode.light);
    await tester.pump();
    expect(background(), provider.theme.dark.colorScheme.background);
    await tester.pumpAndSettle();
    expect(background(), provider.theme.light.colorScheme.background);
  });
}
