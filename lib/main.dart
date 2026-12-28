import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/i18n/locale_cubit.dart';
import 'core/services/push_service.dart';
import 'core/i18n/strings.dart';
import 'core/theme/app_theme.dart';
import 'core/ui/in_app_alert.dart';
import 'core/theme/theme_cubit.dart';
import 'features/auth/cubit/auth_cubit.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/members/cubit/members_cubit.dart';
import 'features/settings/cubit/app_config_cubit.dart';
import 'features/shell/home_shell.dart';
import 'features/splash/presentation/splash_screen.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  await PushService.init();

  final theme = await ThemeCubit.load();
  final locale = await LocaleCubit.load();
  runApp(TeamPulseApp(themeCubit: theme, localeCubit: locale));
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
              home: const _AuthGate(),
            );
          },
        ),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state is AuthAuthenticated) {
          // The popup host sits above the shell, so an alert raised while the
          // app is open appears over whatever screen the member is on.
          return InAppAlertHost(
            prefs: state.user.notificationPrefs,
            child: HomeShell(user: state.user),
          );
        }
        // The splash holds while the session is being restored and gives way
        // the moment there is an answer: no timer, no fixed delay.
        if (state is AuthInitial || state is AuthLoading) {
          return const SplashScreen();
        }
        return const LoginScreen();
      },
    );
  }
}
