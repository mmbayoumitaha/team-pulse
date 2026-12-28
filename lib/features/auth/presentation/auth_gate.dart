import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/in_app_alert.dart';
import '../../shell/home_shell.dart';
import '../../splash/presentation/splash_screen.dart';
import '../cubit/auth_cubit.dart';
import 'login_screen.dart';

/// Decides what the app shows while it works out who is signed in.
///
/// The splash belongs to cold start: the first frame, and the moment a saved
/// session is being checked. A sign-in in progress is the login screen's
/// business - it keeps its own progress - and the shell appears the instant
/// there is a member. The splash never returns after someone signs in.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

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
        if (state is AuthInitial || state is AuthRestoring) {
          return const SplashScreen();
        }
        return const LoginScreen();
      },
    );
  }
}
