import 'package:material_ui/material_ui.dart';

/// One complete colour set: a palette in one brightness.
class AppPalette extends ThemeExtension<AppPalette> {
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
    required this.hint,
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

  /// Placeholder and hint text: readable, quieter than [textMuted].
  final Color hint;
  final Color approved;
  final Color rejected;
  final Color pending;
  final Color inProgress;

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceRaised,
    Color? border,
    Color? borderStrong,
    Color? accent,
    Color? onAccent,
    Color? accentSoft,
    Color? text,
    Color? textMuted,
    Color? textFaint,
    Color? hint,
    Color? approved,
    Color? rejected,
    Color? pending,
    Color? inProgress,
  }) {
    return AppPalette(
      brightness: brightness,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentSoft: accentSoft ?? this.accentSoft,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      textFaint: textFaint ?? this.textFaint,
      hint: hint ?? this.hint,
      approved: approved ?? this.approved,
      rejected: rejected ?? this.rejected,
      pending: pending ?? this.pending,
      inProgress: inProgress ?? this.inProgress,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      brightness: t < 0.5 ? brightness : other.brightness,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      text: Color.lerp(text, other.text, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textFaint: Color.lerp(textFaint, other.textFaint, t)!,
      hint: Color.lerp(hint, other.hint, t)!,
      approved: Color.lerp(approved, other.approved, t)!,
      rejected: Color.lerp(rejected, other.rejected, t)!,
      pending: Color.lerp(pending, other.pending, t)!,
      inProgress: Color.lerp(inProgress, other.inProgress, t)!,
    );
  }

  /// The colour that names a status, so a chip never picks its own hue.
  Color status(String status) {
    switch (status) {
      case 'approved':
        return approved;
      case 'rejected':
      case 'overdue':
        return rejected;
      case 'pendingReview':
        return pending;
      case 'inProgress':
        return inProgress;
      default:
        return textFaint;
    }
  }
}

/// The one brand colour the launcher icon, the splash field and the push
/// notification icon all use. It is a brand mark, not a theme token, so it does
/// not change with the brightness.
const Color kBrandSage = Color(0xFF4F7A5C);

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
    hint: Color(0xFF93A498),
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
    hint: Color(0xFF6B7666),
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

/// The palette of the nearest [Theme], so a widget can never read a colour
/// that belongs to a different brightness than the one it is drawn in.
extension AppPaletteContext on BuildContext {
  AppPalette get colors {
    final theme = Theme.of(this);
    return theme.extension<AppPalette>() ?? Palettes.of(theme.brightness);
  }
}
