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
    String name, {
    double surfaceWidth = 390,
  }) async {
    await tester.binding.setSurfaceSize(Size(surfaceWidth, 844));
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: const SplashScreen(),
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

  testWidgets('splash on the brand field', (tester) async {
    await shot(tester, 'splash_sage');
  });

  testWidgets('splash on the brand field, narrow phone', (tester) async {
    await shot(tester, 'splash_sage_320', surfaceWidth: 320);
  });
}
