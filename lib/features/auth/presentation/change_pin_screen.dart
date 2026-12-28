import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/services/worker_api.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../../core/ui/controls.dart';
import '../cubit/auth_cubit.dart';
import '../data/models/user_model.dart';

/// The screen a member cannot get past until they have set their own PIN.
///
/// The PIN they signed in with was typed by the leader and is known to them,
/// so the app asks for a new one before anything else. The Worker changes the
/// password; the app never talks to Auth for this.
class ChangePinScreen extends StatefulWidget {
  const ChangePinScreen({
    super.key,
    required this.user,
    this.api,
    this.popOnSuccess = false,
  });

  final UserModel user;
  final WorkerApi? api;

  /// Opened from the profile rather than forced at sign-in: once the PIN is
  /// saved, the screen has done its job and steps aside.
  final bool popOnSuccess;

  @override
  State<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends State<ChangePinScreen> {
  final _pin = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _pin.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final s = context.strings;
    final pin = _pin.text.trim();
    if (pin.length < AuthCubit.minPinLength) {
      setState(() => _error = s.pinTooShort);
      return;
    }
    if (pin != _confirm.text.trim()) {
      setState(() => _error = s.pinMismatch);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final api = widget.api ?? const WorkerApi();
    final failure = await api.changePin(pin: pin);
    if (!mounted) return;
    if (failure.isEmpty) {
      await context.read<AuthCubit>().reloadMember();
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(s.pinUpdated)));
      if (widget.popOnSuccess) Navigator.of(context).maybePop();
      return;
    }
    setState(() {
      _busy = false;
      _error = _message(s, failure);
    });
  }

  String _message(AppStrings s, String code) => switch (code) {
    'short_pin' => s.pinTooShort,
    'bad_pin' => s.pinNotDigits,
    'unreachable' => s.workerUnreachable,
    'not_a_member' => s.workerNotMember,
    _ => s.workerFailed,
  };

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Space.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(s.changePinTitle, style: TypeScale.titleLarge),
                const SizedBox(height: Space.sm),
                Text(
                  s.changePinMessage,
                  style: TypeScale.bodySmall.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
                const SizedBox(height: Space.xl),
                AppField(
                  label: s.newPinLabel,
                  controller: _pin,
                  obscure: true,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: Space.md),
                AppField(
                  label: s.confirmPinLabel,
                  controller: _confirm,
                  obscure: true,
                  keyboardType: TextInputType.number,
                  error: _error,
                ),
                const SizedBox(height: Space.lg),
                AppButtons.primary(context, s.savePin, _busy ? null : _save),
                const SizedBox(height: Space.md),
                AppButtons.text(
                  context,
                  s.signOut,
                  () => context.read<AuthCubit>().signOut(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
