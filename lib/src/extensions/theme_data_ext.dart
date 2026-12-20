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

import 'package:shadcn_flutter/shadcn_flutter.dart';

extension ThemeDataExt on ThemeData {
  static ThemeData fromJson(final Map<String, dynamic> json) => ThemeData(
    colorScheme: ColorScheme.fromMap(json['colorScheme']),
    radius: (json['radius'] as num).toDouble(),
    surfaceOpacity: (json['surfaceOpacity'] as num?)?.toDouble(),
    surfaceBlur: (json['surfaceBlur'] as num?)?.toDouble(),
  );
}
