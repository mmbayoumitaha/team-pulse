import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'palette.dart';

class ThemePrefs {
  const ThemePrefs({required this.paletteId, required this.mode});

  final String paletteId;
  final ThemeMode mode;

  AppPalette paletteFor(Brightness brightness) =>
      Palettes.of(paletteId, brightness);

  ThemePrefs copyWith({String? paletteId, ThemeMode? mode}) => ThemePrefs(
    paletteId: paletteId ?? this.paletteId,
    mode: mode ?? this.mode,
  );
}

/// Holds the palette and the light/dark choice, and keeps them on the device.
class ThemeCubit extends Cubit<ThemePrefs> {
  ThemeCubit(this._prefs, ThemePrefs initial) : super(initial);

  final SharedPreferences _prefs;

  static const _paletteKey = 'theme.palette';
  static const _modeKey = 'theme.mode';

  static Future<ThemeCubit> load() async {
    final prefs = await SharedPreferences.getInstance();
    final paletteId = prefs.getString(_paletteKey) ?? Palettes.ids.first;
    final mode = switch (prefs.getString(_modeKey)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    return ThemeCubit(prefs, ThemePrefs(paletteId: paletteId, mode: mode));
  }

  Future<void> setPalette(String paletteId) async {
    emit(state.copyWith(paletteId: paletteId));
    await _prefs.setString(_paletteKey, paletteId);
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
