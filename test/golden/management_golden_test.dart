@Tags(['golden'])
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:team_pulse/core/config/app_config_model.dart';
import 'package:team_pulse/core/i18n/locale_cubit.dart';
import 'package:team_pulse/core/i18n/strings.dart';
import 'package:team_pulse/core/theme/app_theme.dart';
import 'package:team_pulse/core/theme/palette.dart';
import 'package:team_pulse/core/theme/theme_cubit.dart';
import 'package:team_pulse/core/theme/tokens.dart';
import 'package:team_pulse/core/ui/brand_mark.dart';
import 'package:team_pulse/core/ui/confirm_dialog.dart';
import 'package:team_pulse/features/auth/cubit/auth_cubit.dart';
import 'package:team_pulse/features/auth/data/models/user_model.dart';
import 'package:team_pulse/core/services/worker_api.dart';
import 'package:team_pulse/features/auth/presentation/change_pin_screen.dart';
import 'package:team_pulse/features/auth/presentation/login_screen.dart';
import 'package:team_pulse/features/channels/presentation/channel_form_sheet.dart';
import 'package:team_pulse/features/members/cubit/members_cubit.dart';
import 'package:team_pulse/features/settings/cubit/app_config_cubit.dart';

Future<void> _loadFonts() async {
  final loader = FontLoader('Plex');
  for (final weight in ['Regular', 'Medium', 'SemiBold']) {
    final data = await File('assets/fonts/IBMPlexSansArabic-$weight.ttf')
        .readAsBytes();
    loader.addFont(Future.value(ByteData.sublistView(data)));
  }
  await loader.load();
  final icons = File(
    '/tmp/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (icons.existsSync()) {
    final iconLoader = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
    await iconLoader.load();
  }
}

const _members = [
  UserModel(
    id: 'ahmed.ali@teampulse.app',
    name: 'أحمد علي',
    role: UserRole.leader,
    subTeam: SubTeam.hardware,
    mustChangePin: true,
  ),
  UserModel(
    id: 'mona.saeed@teampulse.app',
    name: 'منى سعيد',
    role: UserRole.member,
    subTeam: SubTeam.software,
  ),
];

/// A Worker that answers OK without going anywhere.
WorkerApi _quietWorker() => WorkerApi(
  baseUrl: 'https://worker.example',
  idTokenProvider: () async => 'id-token',
  send: (_, _, _) async => const WorkerReply(200, '{"ok":true}'),
);

void main() {
  SharedPreferences? prefs;

  setUpAll(() async {
    await _loadFonts();
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  Future<void> shot(
    WidgetTester tester,
    Widget child,
    String name, {
    bool dark = true,
    Locale locale = const Locale('ar'),
    bool padded = true,
    List<String> assets = const [],
    double surfaceWidth = 390,
  }) async {
    final palette = Palettes.of(
      'forestSage',
      dark ? Brightness.dark : Brightness.light,
    );
    AppColors.apply(palette);
    await tester.binding.setSurfaceSize(Size(surfaceWidth, 844));
    if (assets.isNotEmpty) {
      // Warm the image cache first, or the goldens capture an empty box.
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      final context = tester.element(find.byType(SizedBox));
      for (final asset in assets) {
        await tester.runAsync(() async {
          await precacheImage(AssetImage(asset), context);
        });
      }
    }
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: AuthCubit()),
          BlocProvider<MembersCubit>.value(
            value: MembersCubit()..emit(_members),
          ),
          BlocProvider<AppConfigCubit>.value(
            value: AppConfigCubit()..emit(const AppConfigModel()),
          ),
          BlocProvider<LocaleCubit>.value(
            value: LocaleCubit(prefs!, const Locale('ar')),
          ),
          BlocProvider<ThemeCubit>.value(
            value: ThemeCubit(
              prefs!,
              ThemePrefs(
                paletteId: 'forestSage',
                mode: dark ? ThemeMode.dark : ThemeMode.light,
              ),
            ),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: locale,
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: const [
            AppStringsDelegate(),
            ...GlobalMaterialLocalizations.delegates,
          ],
          theme: AppTheme.of(palette),
          builder: (context, inner) => Directionality(
            textDirection: locale.languageCode == 'ar'
                ? TextDirection.rtl
                : TextDirection.ltr,
            child: inner!,
          ),
          home: Scaffold(
            body: SafeArea(
              child: padded
                  ? Padding(
                      padding: const EdgeInsets.all(Space.lg),
                      child: child,
                    )
                  : child,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  testWidgets('channel form in Arabic, dark', (tester) async {
    await shot(
      tester,
      const ChannelFormSheet(members: _members),
      'ar_channel_form',
    );
  });

  // The three sign-in compositions the leader is choosing between, each at a
  // normal phone width and at 320dp where the wordmark has least room.
  for (final layout in LoginLayout.values) {
    for (final width in const [390.0, 320.0]) {
      testWidgets('login ${layout.name} at ${width.toInt()}dp', (tester) async {
        await shot(
          tester,
          LoginScreen(layout: layout),
          'login_${layout.name}_${width.toInt()}',
          dark: false,
          locale: const Locale('ar'),
          padded: false,
          surfaceWidth: width,
          assets: const [
            'assets/brand/lockup_white.png',
            'assets/brand/lockup_sage.png',
            'assets/brand/mark_white.png',
            'assets/brand/mark_sage.png',
            'assets/brand/wordmark_white.png',
            'assets/brand/wordmark_sage.png',
          ],
        );
        final marks = tester
            .widgetList<BrandMark>(find.byType(BrandMark))
            .toList();
        for (final mark in marks) {
          if (mark.part != BrandPart.wordmark) continue;
          final size = tester.getSize(find.byWidget(mark));
          // ignore: avoid_print
          print(
            'MEASURE ${layout.name} ${width.toInt()}dp: '
            'requested ${mark.width} drawn ${size.width.toStringAsFixed(1)}dp = '
            '${(size.width / width * 100).toStringAsFixed(1)}% of width',
          );
        }
      });
    }
  }

  testWidgets('change PIN screen in Arabic, dark', (tester) async {
    await shot(
      tester,
      ChangePinScreen(user: _members.first, api: _quietWorker()),
      'ar_change_pin',
    );
  });

  testWidgets('change PIN screen in English, light', (tester) async {
    await shot(
      tester,
      ChangePinScreen(user: _members.first, api: _quietWorker()),
      'change_pin',
      dark: false,
      locale: const Locale('en'),
    );
  });

  testWidgets('delete channel confirmation in Arabic, light', (tester) async {
    const s = StringsAr();
    await shot(
      tester,
      Align(
        alignment: Alignment.topCenter,
        child: ConfirmDialog(
          title: s.deleteChannelTitle('الموصلات'),
          message: s.deleteChannelMessage('الموصلات', 2, 5),
          confirmLabel: s.deleteChannelConfirm,
        ),
      ),
      'ar_delete_channel',
      dark: false,
    );
  });
}
