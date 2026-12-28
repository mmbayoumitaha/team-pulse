import 'package:material_ui/material_ui.dart';

/// The app's logo: the mark and the wordmark, in one place.
///
/// Every surface that shows the app's identity uses this widget, so the mark
/// is never drawn at two different sizes or ratios. It is the same artwork
/// everywhere and only the colour changes: sage on a light surface, white on a
/// dark one, and white again when it sits on the brand field.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.width, this.onField = false});

  /// Drawn width. Null means fill the width offered by the parent.
  final double? width;

  /// Set when the mark sits on the brand colour rather than a screen surface.
  final bool onField;

  /// The lockup asset's own ratio, so it is never stretched or squashed.
  static const _aspect = 800 / 402;

  @override
  Widget build(BuildContext context) {
    final dark = onField || Theme.of(context).brightness == Brightness.dark;
    return LayoutBuilder(
      builder: (context, constraints) {
        final w =
            width ??
            (constraints.hasBoundedWidth ? constraints.maxWidth : 180.0);
        return Image.asset(
          dark
              ? 'assets/brand/lockup_white.png'
              : 'assets/brand/lockup_sage.png',
          width: w,
          height: w / _aspect,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
          semanticLabel: 'Team Pulse',
        );
      },
    );
  }
}
