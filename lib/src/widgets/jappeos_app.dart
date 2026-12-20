//  jappeos_app_base, Contains base widgets and tools used by JappeOS apps.
//  Copyright (C) 2026  The JappeOS team.
//
//  This program is free software: you can redistribute it and/or modify
//  it under the terms of the GNU Affero General Public License as
//  published by the Free Software Foundation, either version 3 of the
//  License, or (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU Affero General Public License for more details.
//
//  You should have received a copy of the GNU Affero General Public License
//  along with this program.  If not, see <https://www.gnu.org/licenses/>.

import 'package:jappeos_services/jappeos_services.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../provider/theme_provider.dart';

Future<void> runJappeosApp(final Widget app) async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  binding.deferFirstFrame();

  final window = await WindowHeaderBar.ensureInitialized();
  await window.setBackground(Colors.transparent);

  runApp(app);
}

class JappeosApp extends StatefulWidget {
  final List<SingleChildWidget> providers;
  final Widget? home;
  final String title;
  final bool debugShowMaterialGrid;
  final bool showPerformanceOverlay;
  final bool showSemanticsDebugger;
  final bool debugShowCheckedModeBanner;
  final bool enableThemeAnimation;
  final Map<ShortcutActivator, Intent>? shortcuts;
  final Map<Type, Action<Intent>>? actions;

  const JappeosApp({
    super.key,
    this.providers = const [],
    this.home,
    this.title = '',
    this.debugShowMaterialGrid = false,
    this.showPerformanceOverlay = false,
    this.showSemanticsDebugger = false,
    this.debugShowCheckedModeBanner = true,
    this.enableThemeAnimation = true,
    this.shortcuts,
    this.actions,
  });

  @override
  State<JappeosApp> createState() => _JappeosAppState();
}

class _JappeosAppState extends State<JappeosApp> {
  bool _firstFrameAllowed = false;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    return JappeosServiceProvider(
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (context) => ThemeProvider(
              context.read<DesktopSettingsService>(),
            ),
          ),
          ...widget.providers,
        ],
        builder: (context, _) {
          final themeProvider = context.watch<ThemeProvider>();

          // Deferred frames still build widgets. Mount the animated theme only
          // once its initial value is known, so it never tweens from the placeholder.
          if (!themeProvider.initialized) {
            return const SizedBox.shrink();
          }

          if (!_firstFrameAllowed) {
            WidgetsBinding.instance.allowFirstFrame();
            _firstFrameAllowed = true;
          }

          return MediaQuery(
            // TODO: Correctly integrate system text scaling by changing scales of icons and other UI elements with text.
            data: mediaQuery.copyWith(textScaler: const TextScaler.linear(1.0)),
            child: ShadcnApp(
              title: widget.title,
              debugShowMaterialGrid: widget.debugShowMaterialGrid,
              showPerformanceOverlay: widget.showPerformanceOverlay,
              showSemanticsDebugger: widget.showSemanticsDebugger,
              debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
              theme: themeProvider.theme.light,
              darkTheme: themeProvider.theme.dark,
              themeMode: themeProvider.mode,
              enableThemeAnimation: widget.enableThemeAnimation,
              shortcuts: widget.shortcuts,
              actions: widget.actions,
              home: widget.home,
            ),
          );
        },
      ),
    );
  }
}
