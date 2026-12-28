import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/i18n/locale_cubit.dart';
import 'core/services/push_service.dart';
import 'core/i18n/strings.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/auth/cubit/auth_cubit.dart';
import 'features/auth/presentation/auth_gate.dart';
import 'features/members/cubit/members_cubit.dart';
import 'features/settings/cubit/app_config_cubit.dart';
import 'features/splash/presentation/splash_screen.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The first frame is the brand field, not a blank window: the app is started
  // before Firebase resolves and the splash holds until it has.
  runApp(const _Bootstrap());
}

/// Starts the app and does the slow work behind the splash.
///
/// Everything that has to be ready before a screen can be trusted - Firebase,
/// the saved theme and language - happens here, with the splash on screen. The
/// shell or the login screen is built only once, and never gives way back to
/// the splash.
class _Bootstrap extends StatefulWidget {
  const _Bootstrap();

  @override
  State<_Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<_Bootstrap> {
  ThemeCubit? _theme;
  LocaleCubit? _locale;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
    await PushService.init();
    final theme = await ThemeCubit.load();
    final locale = await LocaleCubit.load();
    if (!mounted) return;
    setState(() {
      _theme = theme;
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = _theme;
    final locale = _locale;
    if (theme == null || locale == null) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: SplashScreen(),
      );
    }
    return TeamPulseApp(themeCubit: theme, localeCubit: locale);
  }
}

class TeamPulseApp extends StatelessWidget {
  const TeamPulseApp({
    super.key,
    required this.themeCubit,
    required this.localeCubit,
  });

  final ThemeCubit themeCubit;
  final LocaleCubit localeCubit;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>.value(value: themeCubit),
        BlocProvider<LocaleCubit>.value(value: localeCubit),
        BlocProvider(create: (_) => AuthCubit()..restoreSession()),
        BlocProvider(create: (_) => AppConfigCubit()..watch()),
        BlocProvider(create: (_) => MembersCubit()..watch()),
      ],
      child: BlocBuilder<LocaleCubit, Locale?>(
        builder: (context, locale) => BlocBuilder<ThemeCubit, ThemePrefs>(
          builder: (context, prefs) {
            return MaterialApp(
              title: 'TeamPulse',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.of(prefs.paletteFor(Brightness.light)),
              darkTheme: AppTheme.of(prefs.paletteFor(Brightness.dark)),
              themeMode: prefs.mode,
              locale: locale,
              supportedLocales: const [Locale('en'), Locale('ar')],
              localizationsDelegates: const [
                AppStringsDelegate(),
                ...GlobalMaterialLocalizations.delegates,
              ],
              home: const AuthGate(),
            );
          },
        ),
      ),
    );
  }
}
