import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'palette.dart';

class ThemePrefs {
  const ThemePrefs({required this.mode});

  final ThemeMode mode;

  AppPalette paletteFor(Brightness brightness) => Palettes.of(brightness);

  ThemePrefs copyWith({ThemeMode? mode}) => ThemePrefs(mode: mode ?? this.mode);
}

/// Holds the palette and the light/dark choice, and keeps them on the device.
class ThemeCubit extends Cubit<ThemePrefs> {
  ThemeCubit(this._prefs, ThemePrefs initial) : super(initial);

  final SharedPreferences _prefs;

  static const _modeKey = 'theme.mode';

  /// The palette key is gone with the palette choice; a device that still
  /// holds it has it removed on the next start rather than left behind.
  static const _deadPaletteKey = 'theme.palette';

  static Future<ThemeCubit> load() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_deadPaletteKey);
    final mode = switch (prefs.getString(_modeKey)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      // Dark is the app's own default, not the device's choice: the brand is
      // built for it, and a first run on a light phone should still open dark.
      _ => ThemeMode.dark,
    };
    return ThemeCubit(prefs, ThemePrefs(mode: mode));
  }

  Future<void> setMode(ThemeMode mode) async {
    emit(state.copyWith(mode: mode));
    await _prefs.setString(_modeKey, switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    });
  }
}
