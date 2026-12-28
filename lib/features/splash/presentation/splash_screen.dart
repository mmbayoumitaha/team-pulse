import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Which splash the app opens with.
///
/// The logo's own purple field is the first option; the second puts the same
/// mark on the app's Forest Sage accent so the splash matches the palette.
/// One line switches it.
enum SplashBrand { purpleField, sageField }

const SplashBrand kSplashBrand = SplashBrand.purpleField;

class SplashBrandStyle {
  const SplashBrandStyle({
    required this.background,
    required this.lockup,
    required this.statusBarIcons,
  });

  final Color background;
  final String lockup;
  final Brightness statusBarIcons;

  static const purple = SplashBrandStyle(
    // Sampled from the artwork itself, not the rounded value in the brief.
    background: Color(0xFF4C1C94),
    lockup: 'assets/brand/splash_lockup.png',
    statusBarIcons: Brightness.light,
  );

  static const sage = SplashBrandStyle(
    background: Color(0xFF4F7A5C),
    lockup: 'assets/brand/splash_lockup_sage.png',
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
        child: Center(
          child: FractionallySizedBox(
            widthFactor: 0.62,
            child: Image.asset(
              style.lockup,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              // Drawn at its own size: no stretch, no squash.
              alignment: Alignment.center,
            ),
          ),
        ),
      ),
    );
  }
}
