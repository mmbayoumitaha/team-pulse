import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'core/theme/tokens.dart';
import 'features/auth/cubit/auth_cubit.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/members/cubit/members_cubit.dart';
import 'features/settings/cubit/app_config_cubit.dart';
import 'features/shell/home_shell.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  runApp(const TeamPulseApp());
}

class TeamPulseApp extends StatelessWidget {
  const TeamPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit()..restoreSession()),
        BlocProvider(create: (_) => AppConfigCubit()..watch()),
        BlocProvider(create: (_) => MembersCubit()..watch()),
      ],
      child: BlocBuilder<ThemeCubit, ThemePrefs>(
        builder: (context, prefs) {
          return MaterialApp(
            title: 'TeamPulse',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.of(prefs.paletteFor(Brightness.light)),
            darkTheme: AppTheme.of(prefs.paletteFor(Brightness.dark)),
            themeMode: prefs.mode,
            builder: (context, child) {
              AppColors.apply(prefs.paletteFor(Theme.of(context).brightness));
              return child ?? const SizedBox.shrink();
            },
            home: const _AuthGate(),
          );
        },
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
          return HomeShell(user: state.user);
        }
        return const LoginScreen();
      },
    );
  }
}
