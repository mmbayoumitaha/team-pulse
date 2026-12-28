import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/locale_cubit.dart';
import '../../../core/i18n/strings.dart';
import '../../../core/theme/theme_cubit.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';

/// Mode, palette and language: everything the member can change about the app
/// itself. All three persist on the device.
class AppearanceCard extends StatelessWidget {
  const AppearanceCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = context.watch<ThemeCubit>();
    final prefs = theme.state;
    final locale = context.watch<LocaleCubit>();
    // Two modes, not three: the app's first run is dark by design, so
    // "follow the device" is not one of the choices it offers.
    final modes = {ThemeMode.dark: s.darkMode, ThemeMode.light: s.lightMode};
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: s.appearance),
          _Label(text: s.modeLabel),
          Wrap(
            spacing: Space.sm,
            children: [
              for (final entry in modes.entries)
                ChoicePill(
                  label: entry.value,
                  selected: prefs.mode == entry.key,
                  onTap: () => theme.setMode(entry.key),
                ),
            ],
          ),

          const SizedBox(height: Space.lg),
          _Label(text: s.languageLabel),
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              ChoicePill(
                label: s.deviceLanguage,
                selected: locale.state == null,
                onTap: () => locale.setLocale(null),
              ),
              ChoicePill(
                label: const StringsEn().languageName,
                selected: locale.state?.languageCode == 'en',
                onTap: () => locale.setLocale(const Locale('en')),
              ),
              ChoicePill(
                label: const StringsAr().languageName,
                selected: locale.state?.languageCode == 'ar',
                onTap: () => locale.setLocale(const Locale('ar')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: Text(
        text,
        style: TypeScale.label.copyWith(color: context.colors.textMuted),
      ),
    );
  }
}
