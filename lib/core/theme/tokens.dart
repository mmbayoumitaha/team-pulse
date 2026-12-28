import 'package:material_ui/material_ui.dart';

/// Every colour, space, radius and duration in the app comes from here.
class AppColors {
  const AppColors._();

  static const Color background = Color(0xFF0F0E0C);
  static const Color surface = Color(0xFF171512);
  static const Color surfaceRaised = Color(0xFF201D18);
  static const Color border = Color(0xFF2E2A23);
  static const Color borderStrong = Color(0xFF3D372E);

  static const Color text = Color(0xFFF4EFE6);
  static const Color textMuted = Color(0xFFB9B0A2);
  static const Color textFaint = Color(0xFF8A8175);

  static const Color accent = Color(0xFFE3A857);
  static const Color onAccent = Color(0xFF241703);
  static const Color accentSoft = Color(0x1FE3A857);

  static const Color sage = Color(0xFF93A87E);
  static const Color clay = Color(0xFFCE6A5A);
  static const Color sand = Color(0xFFD9C7A3);

  static Color status(String status) {
    switch (status) {
      case 'approved':
        return sage;
      case 'rejected':
      case 'overdue':
        return clay;
      case 'pendingReview':
        return sand;
      case 'inProgress':
        return accent;
      default:
        return textFaint;
    }
  }
}

class Space {
  const Space._();

  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double huge = 48;
}

class Radii {
  const Radii._();

  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double pill = 999;
}

class Motion {
  const Motion._();

  static const Duration fast = Duration(milliseconds: 180);
  static const Duration normal = Duration(milliseconds: 240);
  static const Curve curve = Curves.easeOutCubic;
}

class TypeScale {
  const TypeScale._();

  static const String family = 'Plex';

  static const TextStyle display = TextStyle(
    fontFamily: family,
    fontSize: 28,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.4,
  );

  static const TextStyle titleLarge = TextStyle(
    fontFamily: family,
    fontSize: 20,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
  );

  static const TextStyle title = TextStyle(
    fontFamily: family,
    fontSize: 17,
    height: 1.35,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle body = TextStyle(
    fontFamily: family,
    fontSize: 15,
    height: 1.5,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: family,
    fontSize: 13,
    height: 1.45,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle label = TextStyle(
    fontFamily: family,
    fontSize: 12,
    height: 1.3,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.3,
  );
}
