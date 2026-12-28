import 'package:material_ui/material_ui.dart';

export 'palette.dart';

/// The colour tokens the screens use. They resolve against the palette the
/// member picked (and the current brightness), so a screen never names a
/// colour itself.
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

  /// The widest the content is allowed to get. Past this the app stops
  /// stretching and centres, so a laptop does not show a phone layout pulled
  /// apart; the top bar and the nav stay full width so it still reads as an app.
  static const double contentWidth = 720;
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

/// How much a scrim dims what is behind a modal. One value, so every dialog in
/// the app sits at the same depth.
class Scrim {
  const Scrim._();

  static const double scrim = 0.62;
}
