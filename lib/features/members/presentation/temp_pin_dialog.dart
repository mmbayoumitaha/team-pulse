import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/ui/app_ui.dart';
import '../../auth/cubit/auth_cubit.dart';

/// One field: the temporary PIN the leader hands to the member.
class TempPinDialog extends StatefulWidget {
  const TempPinDialog({super.key});

  @override
  State<TempPinDialog> createState() => _TempPinDialogState();
}

class _TempPinDialogState extends State<TempPinDialog> {
  final _pin = TextEditingController();

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return AlertDialog(
      title: Text(s.resetPin),
      content: TextField(
        controller: _pin,
        autofocus: true,
        keyboardType: TextInputType.number,
        obscureText: true,
        decoration: InputDecoration(
          labelText: s.tempPinLabel,
          helperText: s.tempPinHelper,
          border: appFieldBorder(context),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: () {
            final pin = _pin.text.trim();
            if (pin.length < AuthCubit.minPinLength) return;
            Navigator.of(context).pop(pin);
          },
          child: Text(s.save),
        ),
      ],
    );
  }
}
