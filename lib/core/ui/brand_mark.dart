import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';

/// The app's logo: the eye mark, with the name set in type beneath it.
///
/// The original lockup artwork was a single bitmap that carried both the eye
/// and the wordmark, and that bitmap was cropped tight enough to cut the name:
/// the T's left arm and the final e were missing pixels, not just margin. The
/// eye is undamaged, so it stays as artwork, cropped clean with an even margin,
/// and the name is drawn as text so it can never be clipped at any width, in
/// either language. The proportions below are the original lockup's own, so
/// the mark sits where it always did.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.width, this.onField = false});

  /// Drawn width. Null means fill the width offered by the parent.
  final double? width;

  /// Set when the mark sits on the brand colour rather than a screen surface.
  final bool onField;

  /// The eye asset's own ratio, so it is never stretched or squashed.
  static const _markAspect = 412 / 240;

  /// Where the eye and the name sat in the original 800-wide lockup.
  static const _markOfWidth = 0.515;
  static const _wordHeightOfWidth = 0.149;
  static const _gapOfWidth = 0.0675;

  @override
  Widget build(BuildContext context) {
    final dark = onField || Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? Colors.white : kBrandSage;
    return LayoutBuilder(
      builder: (context, constraints) {
        final w =
            width ??
            (constraints.hasBoundedWidth ? constraints.maxWidth : 180.0);
        final markWidth = w * _markOfWidth;
        return Semantics(
          label: 'Team Pulse',
          image: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Image.asset(
                  dark
                      ? 'assets/brand/mark_white.png'
                      : 'assets/brand/mark_sage.png',
                  width: markWidth,
                  height: markWidth / _markAspect,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                ),
              ),
              SizedBox(height: w * _gapOfWidth),
              SizedBox(
                height: w * _wordHeightOfWidth,
                child: FittedBox(
                  fit: BoxFit.contain,
                  alignment: AlignmentDirectional.center,
                  child: Text(
                    'Team Pulse',
                    style: TextStyle(
                      fontFamily: 'Plex',
                      fontWeight: FontWeight.w600,
                      height: 1,
                      color: ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
