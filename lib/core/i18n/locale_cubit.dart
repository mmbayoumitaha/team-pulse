import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds the app language and keeps it on the device. A null locale means the
/// device language; the first-run default is English, whatever the phone is
/// set to, because the app is written in English first and Arabic is a choice
/// the member makes.
class LocaleCubit extends Cubit<Locale?> {
  LocaleCubit(this._prefs, super.initial);

  final SharedPreferences _prefs;

  static const _key = 'app.locale';

  static Future<LocaleCubit> load() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_key);
    return LocaleCubit(
      prefs,
      code == null || code.isEmpty ? const Locale('en') : Locale(code),
    );
  }

  Future<void> setLocale(Locale? locale) async {
    emit(locale);
    if (locale == null) {
      await _prefs.remove(_key);
      return;
    }
    await _prefs.setString(_key, locale.languageCode);
  }
}
