import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../../core/ui/brand_mark.dart';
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
    final s = context.strings;
    final name = _nameController.text.trim();
    final pin = _pinController.text.trim();
    final nameError = name.isEmpty ? s.nameRequired : null;
    final pinError = pin.length < AuthCubit.minPinLength ? s.pinTooShort : null;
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
    final s = context.strings;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: Space.xl,
              vertical: Space.xxl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: Sizes.formWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: BrandMark(),
                  ),
                  const SizedBox(height: Space.lg),
                  Text(
                    s.tagline,
                    style: TypeScale.bodySmall.copyWith(
                      color: context.colors.textMuted,
                    ),
                  ),
                  const SizedBox(height: Space.xxl),
                  AppField(
                    label: s.nameLabel,
                    controller: _nameController,
                    hint: s.nameHint,
                    error: _nameError,
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: Space.lg),
                  AppField(
                    label: s.pinLabel,
                    controller: _pinController,
                    obscure: !_showPin,
                    keyboardType: TextInputType.number,
                    helper: s.pinHelper,
                    error: _pinError,
                    onSubmitted: (_) => _submit(),
                    suffix: IconButton(
                      tooltip: _showPin ? s.hidePin : s.showPin,
                      icon: Icon(
                        _showPin ? Icons.visibility_off : Icons.visibility,
                        size: Sizes.iconSm,
                        color: context.colors.textFaint,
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
                            height: Sizes.button,
                            child: busy
                                ? const Center(
                                    child: SizedBox(
                                      height: Sizes.spinner,
                                      width: Sizes.spinner,
                                      child: CircularProgressIndicator(
                                        strokeWidth: Sizes.stroke,
                                      ),
                                    ),
                                  )
                                : AppButtons.primary(
                                    context,
                                    s.signIn,
                                    _submit,
                                  ),
                          ),
                          if (state is AuthError)
                            Padding(
                              padding: const EdgeInsets.only(top: Space.lg),
                              child: Container(
                                padding: const EdgeInsets.all(Space.md),
                                decoration: BoxDecoration(
                                  color: context.colors.rejected.withValues(
                                    alpha: 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(Radii.md),
                                  border: Border.all(
                                    color: context.colors.rejected.withValues(
                                      alpha: 0.3,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  state.message(s),
                                  style: TypeScale.bodySmall.copyWith(
                                    color: context.colors.rejected,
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
                    s.firstSignInNote,
                    style: TypeScale.label.copyWith(
                      color: context.colors.textFaint,
                    ),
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
