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

import 'dart:async';

import 'package:jappeos_services/jappeos_services.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' hide ColorScheme, Theme;

import '../fallback_theme.dart';
import '../theme_loader.dart';
import '../model/theme.dart';

class ThemeProvider extends ChangeNotifier {
  final DesktopSettingsService _service;

  ThemeMode _mode = ThemeMode.system;
  ThemeMode get mode => _mode;

  String? _themePath;
  Theme _theme = FallbackTheme.getTheme();
  Theme get theme => _theme;

  bool _initialized = false;
  bool get initialized => _initialized;

  late final Timer _initTimer;

  ThemeProvider(this._service) {
    _initTimer = Timer(
      const Duration(milliseconds: 100),
      _finishInitialization,
    );

    _service.addListener(_onSettingsChanged);
    _onSettingsChanged();
  }

  void _onSettingsChanged() {
    switch (_service.status) {
      case ServiceStatus.ready:
        bool notify = false;

        // Theme mode

        final newMode = switch (_service.appearanceColorScheme) {
          ColorScheme.light => ThemeMode.light,
          ColorScheme.dark => ThemeMode.dark,
          null => ThemeMode.system,
        };

        if (_mode != newMode) {
          _mode = newMode;
          notify = true;
        }

        // Theme

        final newTheme = _service.appearanceTheme;

        if (_themePath != newTheme) {
          _themePath = newTheme;
          bool failed = false;

          if (_themePath != null) {
            try {
              _theme = ThemeLoader.loadSync(_themePath!);
            } catch (e) {
              debugPrint("Failed to load theme from `$_themePath`: $e");
              failed = true;
            }
          }

          if (_themePath == null || failed) {
            _theme = FallbackTheme.getTheme();
          }

          notify = true;
        }

        // Notify and finish

        if (notify) {
          notifyListeners();
        }

        _finishInitialization();

      case ServiceStatus.unavailable:
      case ServiceStatus.failed:
        _finishInitialization();

      case ServiceStatus.loading:
      case ServiceStatus.disposed:
        break;
    }
  }

  void _finishInitialization() {
    if (_initialized) return;

    _initTimer.cancel();
    _initialized = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _initTimer.cancel();
    _service.removeListener(_onSettingsChanged);
    super.dispose();
  }
}