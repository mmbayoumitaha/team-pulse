import 'package:material_ui/material_ui.dart';

/// Which part of the artwork to draw: the mark on its own, or the mark with
/// the wordmark under it.
enum BrandPart { markOnly, wordmark, lockup }

/// The app's logo, in one place.
///
/// Every surface that shows the app's identity uses this widget, so the mark
/// is never drawn at two different ratios in two places. It is the same
/// artwork everywhere and only the colour changes: sage on a light surface,
/// white on a dark one, and white again when it sits on the brand field.
class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.width,
    this.part = BrandPart.lockup,
    this.onField = false,
  });

  /// Drawn width. Null means as wide as the parent allows, up to the cap.
  final double? width;

  final BrandPart part;

  /// Set when the mark sits on the brand colour rather than a screen surface.
  final bool onField;

  /// The lockup never runs edge to edge: it takes two thirds of the width it
  /// is offered at most, so the wordmark keeps real margin on a narrow phone.
  static const maxWidthFactor = 0.66;

  /// Each asset's own ratio, so nothing is ever stretched or squashed.
  static const _ratio = {
    BrandPart.lockup: 800 / 402,
    BrandPart.markOnly: 600 / 342,
    BrandPart.wordmark: 862 / 134,
  };

  @override
  Widget build(BuildContext context) {
    final white = onField || Theme.of(context).brightness == Brightness.dark;
    final asset = switch (part) {
      BrandPart.lockup =>
        white
            ? 'assets/brand/lockup_white.png'
            : 'assets/brand/lockup_sage.png',
      BrandPart.markOnly =>
        white ? 'assets/brand/mark_white.png' : 'assets/brand/mark_sage.png',
      BrandPart.wordmark =>
        white
            ? 'assets/brand/wordmark_white.png'
            : 'assets/brand/wordmark_sage.png',
    };
    return LayoutBuilder(
      builder: (context, constraints) {
        final offered =
            width ??
            (constraints.hasBoundedWidth ? constraints.maxWidth : 180.0);
        final cap = constraints.hasBoundedWidth
            ? constraints.maxWidth * maxWidthFactor
            : offered;
        final w = offered < cap ? offered : cap;
        return Image.asset(
          asset,
          width: w,
          height: w / _ratio[part]!,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
          semanticLabel: 'Team Pulse',
        );
      },
    );
  }
}
