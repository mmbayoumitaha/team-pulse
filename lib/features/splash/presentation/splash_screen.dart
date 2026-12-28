import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/palette.dart';
import '../../../core/ui/brand_mark.dart';

/// The splash is the brand field: one colour, the same one the launcher icon
/// and the app's accent use. There is no second option to choose from.
class SplashBrandStyle {
  const SplashBrandStyle._();

  static const background = kBrandSage;
  static const statusBarIcons = Brightness.light;
}

/// The first screen: the mark and the wordmark on the brand field.
///
/// It holds for exactly as long as the session takes to restore and no longer:
/// there is no timer here, the auth gate swaps it out the moment the answer
/// arrives.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: SplashBrandStyle.statusBarIcons,
        statusBarBrightness: Brightness.dark,
      ),
      // Material, not a bare ColoredBox: the name is text now, and text
      // outside a Material ancestor gets Flutter's yellow debug underline
      // instead of the app's own colour.
      child: Material(
        color: SplashBrandStyle.background,
        child: Center(
          child: const FractionallySizedBox(
            widthFactor: 0.62,
            // The same widget the login screen uses, on the brand field.
            child: BrandMark(onField: true),
          ),
        ),
      ),
    );
  }
}
