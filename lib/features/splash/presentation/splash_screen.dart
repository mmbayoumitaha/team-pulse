import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/brand_mark.dart';

/// Which splash the app opens with.
///
/// The mark on the app's Forest Sage accent, which is what ships: the splash,
/// the launcher icon and the app all use one colour. The logo's own purple
/// field stays available as the other option, one line away.
enum SplashBrand { purpleField, sageField }

const SplashBrand kSplashBrand = SplashBrand.sageField;

class SplashBrandStyle {
  const SplashBrandStyle({
    required this.background,
    required this.statusBarIcons,
  });

  final Color background;
  final Brightness statusBarIcons;

  static const purple = SplashBrandStyle(
    // Sampled from the artwork itself, not the rounded value in the brief.
    background: Color(0xFF4C1C94),
    statusBarIcons: Brightness.light,
  );

  static const sage = SplashBrandStyle(
    background: Color(0xFF4F7A5C),
    statusBarIcons: Brightness.light,
  );

  static SplashBrandStyle of(SplashBrand brand) =>
      brand == SplashBrand.sageField ? sage : purple;
}

/// The first screen: the mark and the wordmark on the brand field.
///
/// It holds for exactly as long as the session takes to restore and no longer:
/// there is no timer here, the auth gate swaps it out the moment the answer
/// arrives.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, this.brand = kSplashBrand});

  final SplashBrand brand;

  @override
  Widget build(BuildContext context) {
    final style = SplashBrandStyle.of(brand);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: style.statusBarIcons,
        statusBarBrightness: Brightness.dark,
      ),
      child: ColoredBox(
        color: style.background,
        child: const Center(
          // The same widget the login screen uses, on the brand field. It caps
          // its own width, so the splash never fills the screen edge to edge.
          child: BrandMark(onField: true),
        ),
      ),
    );
  }
}
