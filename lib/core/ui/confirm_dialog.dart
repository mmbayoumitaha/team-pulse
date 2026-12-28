import 'package:material_ui/material_ui.dart';

import '../i18n/strings.dart';
import '../theme/tokens.dart';
import 'app_ui.dart';
import 'bidi_text.dart';
import 'controls.dart';

/// Asks before something is removed or changed for good.
///
/// The body has to say what else goes with it, and the confirm button names
/// the action instead of saying "OK", so nobody taps it by habit.
class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.cancelLabel,
    this.destructive = true,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String? cancelLabel;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return AlertDialog(
      backgroundColor: context.colors.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.lg),
      ),
      title: BidiText(title, style: TypeScale.title),
      content: BidiText(
        message,
        style: TypeScale.bodySmall.copyWith(color: context.colors.textMuted),
      ),
      actions: [
        AppButtons.text(
          context,
          cancelLabel ?? s.cancel,
          () => Navigator.of(context).pop(false),
        ),
        // A confirmation that removes something is the last place a
        // destructive action should look like an ordinary one.
        destructive
            ? AppButtons.danger(
                context,
                confirmLabel,
                () => Navigator.of(context).pop(true),
              )
            : AppButtons.text(
                context,
                confirmLabel,
                () => Navigator.of(context).pop(true),
              ),
      ],
    );
  }
}

/// Shows [ConfirmDialog] and returns true only when the person confirmed.
Future<bool> showConfirm({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = true,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => ConfirmDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      destructive: destructive,
    ),
  );
  return confirmed ?? false;
}
