import 'package:material_ui/material_ui.dart';

/// One complete colour set: a palette in one brightness.
class AppPalette {
  const AppPalette({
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
  // 2. Forest Sage
  static const forestSageDark = AppPalette(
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
  /// Forest Sage is the app's only palette: there is no palette choice.
  static AppPalette of(Brightness brightness) =>
      brightness == Brightness.dark ? forestSageDark : forestSageLight;
}
