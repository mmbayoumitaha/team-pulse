import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../../core/ui/brand_mark.dart';
import '../cubit/auth_cubit.dart';

/// Three ways of laying the sign-in screen out, for the leader to choose from.
/// Only the composition changes: the fields, the copy and the mark do not.
enum LoginLayout {
  /// A: mark and wordmark on one row, the block and the form centred.
  compactLockup,

  /// B: the mark alone, and the tagline carries the screen.
  markOnly,

  /// C: a small lockup header at the top, the form centred under it.
  appBar,
}

const LoginLayout kLoginLayout = LoginLayout.compactLockup;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.layout = kLoginLayout});

  final LoginLayout layout;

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
        // The real width, so the wordmark's share is the screen's share.
        child: LayoutBuilder(
          builder: (context, constraints) => switch (widget.layout) {
            LoginLayout.compactLockup => _compact(s, constraints.maxWidth),
            LoginLayout.markOnly => _markOnly(s),
            LoginLayout.appBar => _appBar(s, constraints.maxWidth),
          },
        ),
      ),
    );
  }

  /// A: mark and wordmark on one row, the block and the form centred together.
  Widget _compact(AppStrings s, double width) {
    return _centred(
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const BrandMark(part: BrandPart.markOnly, width: 40),
              const SizedBox(width: Space.sm),
              BrandMark(part: BrandPart.wordmark, width: width * 0.28),
            ],
          ),
          const SizedBox(height: Space.md),
          Text(s.tagline, style: TypeScale.body),
          const SizedBox(height: Space.xxl),
          ..._form(s),
        ],
      ),
    );
  }

  /// B: the mark alone, and the tagline is the largest thing on the screen.
  Widget _markOnly(AppStrings s) {
    return _centred(
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: BrandMark(part: BrandPart.markOnly, width: 64),
          ),
          const SizedBox(height: Space.lg),
          Text(s.tagline, style: TypeScale.titleLarge),
          const SizedBox(height: Space.xxl),
          ..._form(s),
        ],
      ),
    );
  }

  /// C: a small lockup header, the form centred under it, the hint at the foot.
  Widget _appBar(AppStrings s, double width) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: Space.xl,
            vertical: Space.md,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandMark(part: BrandPart.markOnly, width: 28),
                const SizedBox(width: Space.xs),
                BrandMark(part: BrandPart.wordmark, width: width * 0.24),
              ],
            ),
          ),
        ),
        Expanded(
          child: _centred(
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(s.tagline, style: TypeScale.title),
                const SizedBox(height: Space.xl),
                ..._form(s, withHint: false),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: Space.xl,
            vertical: Space.lg,
          ),
          child: Text(
            s.firstSignInNote,
            style: TypeScale.label.copyWith(color: AppColors.textFaint),
          ),
        ),
      ],
    );
  }

  Widget _centred(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: Space.xl,
          vertical: Space.xxl,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.maxHeight - Space.xxl * 2,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: Sizes.formWidth),
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _form(AppStrings s, {bool withHint = true}) {
    return [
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
                    : AppButtons.primary(s.signIn, _submit),
              ),
              if (state is AuthError)
                Padding(
                  padding: const EdgeInsets.only(top: Space.lg),
                  child: Container(
                    padding: const EdgeInsets.all(Space.md),
                    decoration: BoxDecoration(
                      color: AppColors.rejected.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(Radii.md),
                      border: Border.all(
                        color: AppColors.rejected.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      state.message(s),
                      style: TypeScale.bodySmall.copyWith(
                        color: AppColors.rejected,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      if (withHint) ...[
        const SizedBox(height: Space.xl),
        Text(
          s.firstSignInNote,
          style: TypeScale.label.copyWith(color: AppColors.textFaint),
        ),
      ],
    ];
  }
}
