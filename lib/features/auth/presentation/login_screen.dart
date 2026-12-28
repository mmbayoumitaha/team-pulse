import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../cubit/auth_cubit.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nameController = TextEditingController();
  final _pinController = TextEditingController();
  bool _showPin = false;
  String? _nameError;
  String? _pinError;

  @override
  void dispose() {
    _nameController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    final pin = _pinController.text.trim();
    final nameError = name.isEmpty ? 'Enter your name.' : null;
    final pinError = pin.length < AuthCubit.minPinLength
        ? 'The PIN must be at least ${AuthCubit.minPinLength} digits.'
        : null;
    setState(() {
      _nameError = nameError;
      _pinError = pinError;
    });
    if (nameError != null || pinError != null) return;
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().loginWithNameAndPin(name: name, pin: pin);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: Space.xl,
              vertical: Space.xxl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.accentSoft,
                        borderRadius: BorderRadius.circular(Radii.md),
                        border: Border.all(
                          color: AppColors.accent.withValues(alpha: 0.4),
                        ),
                      ),
                      child: const Icon(
                        Icons.timeline,
                        color: AppColors.accent,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(height: Space.xl),
                  const Text('TeamPulse', style: TypeScale.display),
                  const SizedBox(height: Space.sm),
                  Text(
                    'Daily reports, tasks and channels for the team.',
                    style: TypeScale.bodySmall.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: Space.xxl),
                  AppField(
                    label: 'Name',
                    controller: _nameController,
                    hint: 'Ahmed Ali',
                    error: _nameError,
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: Space.lg),
                  AppField(
                    label: 'PIN',
                    controller: _pinController,
                    obscure: !_showPin,
                    keyboardType: TextInputType.number,
                    helper: 'At least ${AuthCubit.minPinLength} digits.',
                    error: _pinError,
                    onSubmitted: (_) => _submit(),
                    suffix: IconButton(
                      tooltip: _showPin ? 'Hide PIN' : 'Show PIN',
                      icon: Icon(
                        _showPin ? Icons.visibility_off : Icons.visibility,
                        size: 20,
                        color: AppColors.textFaint,
                      ),
                      onPressed: () => setState(() => _showPin = !_showPin),
                    ),
                  ),
                  const SizedBox(height: Space.xl),
                  BlocBuilder<AuthCubit, AuthState>(
                    builder: (context, state) {
                      final busy = state is AuthLoading;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            height: 48,
                            child: busy
                                ? const Center(
                                    child: SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  )
                                : AppButtons.primary('Sign in', _submit),
                          ),
                          if (state is AuthError)
                            Padding(
                              padding: const EdgeInsets.only(top: Space.lg),
                              child: Container(
                                padding: const EdgeInsets.all(Space.md),
                                decoration: BoxDecoration(
                                  color: AppColors.clay.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(Radii.md),
                                  border: Border.all(
                                    color: AppColors.clay.withValues(
                                      alpha: 0.3,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  state.message,
                                  style: TypeScale.bodySmall.copyWith(
                                    color: AppColors.clay,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: Space.xl),
                  Text(
                    'Your first sign-in creates the account. Ask the team '
                    'leader to add you first.',
                    style: TypeScale.label.copyWith(color: AppColors.textFaint),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
