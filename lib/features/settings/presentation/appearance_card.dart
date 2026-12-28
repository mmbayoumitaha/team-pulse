import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/locale_cubit.dart';
import '../../../core/i18n/strings.dart';
import '../../../core/theme/palette.dart';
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
    final modes = {
      ThemeMode.system: s.systemMode,
      ThemeMode.light: s.lightMode,
      ThemeMode.dark: s.darkMode,
    };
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
          _Label(text: s.paletteLabel),
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              for (final id in Palettes.ids)
                ChoicePill(
                  label: Palettes.labels[id] ?? id,
                  selected: prefs.paletteId == id,
                  onTap: () => theme.setPalette(id),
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
        style: TypeScale.label.copyWith(color: AppColors.textMuted),
      ),
    );
  }
}
