import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:team_pulse/core/i18n/strings.dart';
import 'package:team_pulse/core/theme/app_theme.dart';
import 'package:team_pulse/core/theme/palette.dart';
import 'package:team_pulse/features/auth/cubit/auth_cubit.dart';
import 'package:team_pulse/features/auth/presentation/auth_gate.dart';
import 'package:team_pulse/features/auth/presentation/login_screen.dart';
import 'package:team_pulse/features/splash/presentation/splash_screen.dart';

Widget _app(AuthCubit auth) => MaterialApp(
  theme: AppTheme.of(Palettes.of(Brightness.light)),
  supportedLocales: const [Locale('en'), Locale('ar')],
  localizationsDelegates: const [
    AppStringsDelegate(),
    ...GlobalMaterialLocalizations.delegates,
  ],
  home: BlocProvider<AuthCubit>.value(value: auth, child: const AuthGate()),
);

void main() {
  testWidgets('the splash is on screen while the session is checked', (
    tester,
  ) async {
    final auth = AuthCubit()..emit(AuthRestoring());
    addTearDown(auth.close);
    await tester.pumpWidget(_app(auth));
    await tester.pump();
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('a sign-in in progress is the login screen, not the splash', (
    tester,
  ) async {
    final auth = AuthCubit()..emit(AuthLoading());
    addTearDown(auth.close);
    await tester.pumpWidget(_app(auth));
    await tester.pump();
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('signing out goes to the login screen, never the splash', (
    tester,
  ) async {
    final auth = AuthCubit()..emit(AuthSignedOut());
    addTearDown(auth.close);
    await tester.pumpWidget(_app(auth));
    await tester.pump();
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
