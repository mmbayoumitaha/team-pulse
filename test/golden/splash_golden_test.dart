@Tags(['golden'])
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:team_pulse/features/splash/presentation/splash_screen.dart';

Future<void> _loadFonts() async {
  final loader = FontLoader('Plex');
  for (final weight in ['Regular', 'Medium', 'SemiBold']) {
    final data = await File('assets/fonts/IBMPlexSansArabic-$weight.ttf')
        .readAsBytes();
    loader.addFont(Future.value(ByteData.sublistView(data)));
  }
  await loader.load();
}

void main() {
  setUpAll(_loadFonts);

  Future<void> shot(
    WidgetTester tester,
    SplashBrand brand,
    String name, {
    double surfaceWidth = 390,
  }) async {
    await tester.binding.setSurfaceSize(Size(surfaceWidth, 844));
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: SplashScreen(brand: brand),
      ),
    );
    // The lockup is a real asset: load it the way the app would, or the
    // golden would show the field colour and nothing else.
    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage('assets/brand/lockup_white.png'),
        tester.element(find.byType(SplashScreen)),
      );
    });
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  test('the shipped splash is the sage option', () {
    expect(kSplashBrand, SplashBrand.sageField);
  });

  testWidgets('splash on the logo field', (tester) async {
    await shot(tester, SplashBrand.purpleField, 'splash_purple');
  });

  testWidgets('splash on the app accent', (tester) async {
    await shot(tester, SplashBrand.sageField, 'splash_sage');
  });

  testWidgets('splash on the app accent, narrow phone', (tester) async {
    await shot(
      tester,
      SplashBrand.sageField,
      'splash_sage_320',
      surfaceWidth: 320,
    );
  });
}
