import 'package:material_ui/material_ui.dart';

/// One complete colour set: a palette in one brightness.
class AppPalette {
  const AppPalette({
    required this.id,
    required this.label,
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.border,
    required this.borderStrong,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.text,
    required this.textMuted,
    required this.textFaint,
    required this.approved,
    required this.rejected,
    required this.pending,
    required this.inProgress,
  });

  final String id;
  final String label;
  final Brightness brightness;

  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color border;
  final Color borderStrong;
  final Color accent;
  final Color onAccent;
  final Color accentSoft;
  final Color text;
  final Color textMuted;
  final Color textFaint;
  final Color approved;
  final Color rejected;
  final Color pending;
  final Color inProgress;
}

class Palettes {
  const Palettes._();

  // 1. Warm Sand
  static const warmSandDark = AppPalette(
    id: 'warmSand',
    label: 'Warm Sand',
    brightness: Brightness.dark,
    background: Color(0xFF12100D),
    surface: Color(0xFF1A1712),
    surfaceRaised: Color(0xFF231F18),
    border: Color(0xFF322C23),
    borderStrong: Color(0xFF453D31),
    accent: Color(0xFFD99A4E),
    onAccent: Color(0xFF1C1206),
    accentSoft: Color(0x26D99A4E),
    text: Color(0xFFF3EDE2),
    textMuted: Color(0xFFB6AC9C),
    textFaint: Color(0xFF857B6B),
    approved: Color(0xFF9BAE83),
    rejected: Color(0xFFC96F58),
    pending: Color(0xFFD8C39C),
    inProgress: Color(0xFFD99A4E),
  );

  static const warmSandLight = AppPalette(
    id: 'warmSand',
    label: 'Warm Sand',
    brightness: Brightness.light,
    background: Color(0xFFF7F1E6),
    surface: Color(0xFFFFFBF3),
    surfaceRaised: Color(0xFFF1E9DA),
    border: Color(0xFFE2D7C3),
    borderStrong: Color(0xFFCBBB9F),
    accent: Color(0xFFA8562B),
    onAccent: Color(0xFFFFF8F0),
    accentSoft: Color(0x1FA8562B),
    text: Color(0xFF231C12),
    textMuted: Color(0xFF6B5E4B),
    textFaint: Color(0xFF8F8271),
    approved: Color(0xFF5E7A45),
    rejected: Color(0xFF9C3F2C),
    pending: Color(0xFF8A6A2F),
    inProgress: Color(0xFFA8562B),
  );

  // 2. Forest Sage
  static const forestSageDark = AppPalette(
    id: 'forestSage',
    label: 'Forest Sage',
    brightness: Brightness.dark,
    background: Color(0xFF0C1210),
    surface: Color(0xFF121A16),
    surfaceRaised: Color(0xFF18221C),
    border: Color(0xFF25322A),
    borderStrong: Color(0xFF35463B),
    accent: Color(0xFF9DBF9E),
    onAccent: Color(0xFF0B1A0F),
    accentSoft: Color(0x269DBF9E),
    text: Color(0xFFE9F0E8),
    textMuted: Color(0xFFA6B5A7),
    textFaint: Color(0xFF74857A),
    approved: Color(0xFF8FBF8C),
    rejected: Color(0xFFC97A6A),
    pending: Color(0xFFC9CFA6),
    inProgress: Color(0xFF9DBF9E),
  );

  static const forestSageLight = AppPalette(
    id: 'forestSage',
    label: 'Forest Sage',
    brightness: Brightness.light,
    background: Color(0xFFF4F1E9),
    surface: Color(0xFFFDFBF5),
    surfaceRaised: Color(0xFFE9E9DC),
    border: Color(0xFFD5D8C6),
    borderStrong: Color(0xFFB4BCA4),
    accent: Color(0xFF3C5A3F),
    onAccent: Color(0xFFF7FBF4),
    accentSoft: Color(0x1F3C5A3F),
    text: Color(0xFF1B241B),
    textMuted: Color(0xFF54604F),
    textFaint: Color(0xFF7A8471),
    approved: Color(0xFF3F6B45),
    rejected: Color(0xFF8E4632),
    pending: Color(0xFF6E6234),
    inProgress: Color(0xFF3C5A3F),
  );

  // 3. Plum Clay
  static const plumClayDark = AppPalette(
    id: 'plumClay',
    label: 'Plum Clay',
    brightness: Brightness.dark,
    background: Color(0xFF120E12),
    surface: Color(0xFF1A141A),
    surfaceRaised: Color(0xFF231B23),
    border: Color(0xFF332833),
    borderStrong: Color(0xFF473A47),
    accent: Color(0xFFC98A78),
    onAccent: Color(0xFF1B0E0C),
    accentSoft: Color(0x26C98A78),
    text: Color(0xFFF1E9EE),
    textMuted: Color(0xFFB4A6AF),
    textFaint: Color(0xFF85747F),
    approved: Color(0xFF93A98C),
    rejected: Color(0xFFC4705F),
    pending: Color(0xFFD3BFA6),
    inProgress: Color(0xFFC98A78),
  );

  static const plumClayLight = AppPalette(
    id: 'plumClay',
    label: 'Plum Clay',
    brightness: Brightness.light,
    background: Color(0xFFF8F2F0),
    surface: Color(0xFFFFFBF9),
    surfaceRaised: Color(0xFFF0E6E4),
    border: Color(0xFFE0D2D0),
    borderStrong: Color(0xFFC6B0AE),
    accent: Color(0xFF6E2F45),
    onAccent: Color(0xFFFFF7F8),
    accentSoft: Color(0x1F6E2F45),
    text: Color(0xFF231A1E),
    textMuted: Color(0xFF64545C),
    textFaint: Color(0xFF8B7A82),
    approved: Color(0xFF4E6B4A),
    rejected: Color(0xFF8E3A2C),
    pending: Color(0xFF7C5A2E),
    inProgress: Color(0xFF6E2F45),
  );

  /// Forest Sage is the shipping palette, so it comes first and is the
  /// fallback for both brightnesses. The other two stay available.
  static const List<AppPalette> all = [
    forestSageDark,
    forestSageLight,
    warmSandDark,
    warmSandLight,
    plumClayDark,
    plumClayLight,
  ];

  static AppPalette of(String id, Brightness brightness) {
    for (final palette in all) {
      if (palette.id == id && palette.brightness == brightness) {
        return palette;
      }
    }
    return brightness == Brightness.dark ? forestSageDark : forestSageLight;
  }

  static const List<String> ids = ['forestSage', 'warmSand', 'plumClay'];
  static const Map<String, String> labels = {
    'forestSage': 'Forest Sage',
    'warmSand': 'Warm Sand',
    'plumClay': 'Plum Clay',
  };
}
