import 'package:material_ui/material_ui.dart';

import 'palette.dart';

/// The colour tokens the screens use. They resolve against the palette the
/// member picked (and the current brightness), so a screen never names a
/// colour itself.
class AppColors {
  const AppColors._();

  static AppPalette _current = Palettes.forestSageDark;

  static AppPalette get palette => _current;

  static void apply(AppPalette palette) => _current = palette;

  static Color get background => _current.background;
  static Color get surface => _current.surface;
  static Color get surfaceRaised => _current.surfaceRaised;
  static Color get border => _current.border;
  static Color get borderStrong => _current.borderStrong;
  static Color get accent => _current.accent;
  static Color get onAccent => _current.onAccent;
  static Color get accentSoft => _current.accentSoft;
  static Color get text => _current.text;
  static Color get textMuted => _current.textMuted;
  static Color get textFaint => _current.textFaint;

  // Status colours, named for their role rather than their hue.
  static Color get approved => _current.approved;
  static Color get rejected => _current.rejected;
  static Color get pending => _current.pending;
  static Color get inProgress => _current.inProgress;

  static Color status(String status) {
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

/// Fixed sizes that repeat across the screens.
class Sizes {
  const Sizes._();

  static const double iconXs = 14;
  static const double iconSm = 20;
  static const double iconMd = 22;
  static const double iconLg = 24;
  static const double avatar = 44;
  static const double badge = 48;
  static const double button = 48;
  static const double navItem = 56;
  // The pill behind the active nav icon, and the line the label occupies, so
  // the pill can be placed on the icon exactly instead of on the slot.
  static const double navIndicator = 32;
  static const double navIndicatorWidth = 56;
  static const double navLabel = 14;
  static const double dot = 6;
  static const double progress = 6;
  static const double topBar = 64;
  static const double skeletonRow = 84;
  static const double spinner = 20;
  static const double stroke = 2;
  static const double formWidth = 420;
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

  static const TextStyle button = TextStyle(
    fontFamily: family,
    fontSize: 14,
    height: 1.3,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle micro = TextStyle(
    fontFamily: family,
    fontSize: 11.5,
    height: 1.3,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle label = TextStyle(
    fontFamily: family,
    fontSize: 12,
    height: 1.3,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.3,
  );
}
